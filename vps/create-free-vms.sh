#!/usr/bin/env bash
# Buat 2 VM Ampere A1 (1 OCPU / 6 GB) di Oracle Always Free.
# Jalankan di OCI Cloud Shell (OCI CLI sudah login, tanpa API key).
# Sebelum jalan: taruh public key di ~/.ssh/id_rsa.pub (ssh-keygen -t ed25519).
set -euo pipefail
PREFIX=${PREFIX:-vps}
OCPU=${OCPU:-1}
MEM=${MEM:-6}
SSH_PUB=${SSH_PUB:-$HOME/.ssh/id_rsa.pub}
[ -f "$SSH_PUB" ] || { echo "Public key tidak ada: $SSH_PUB"; echo "Buat dulu: ssh-keygen -t ed25519"; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== identitas tenancy =="
TENANCY=$(oci iam availability-domain list --query 'data[0]."compartment-id"' --raw-output)
ADS=$(oci iam availability-domain list --query 'data[].name' --output json | jq -r '.[]')
echo "tenancy: $TENANCY"
echo "AD: $(echo "$ADS" | tr '\n' ' ')"

echo "== jaringan (VCN + subnet publik + internet gateway) =="
VCN=$(oci network vcn create --compartment-id "$TENANCY" --cidr-block 10.0.0.0/16 \
  --display-name "${PREFIX}-vcn" --query 'data.id' --raw-output)
IG=$(oci network internet-gateway create --compartment-id "$TENANCY" --vcn-id "$VCN" \
  --display-name "${PREFIX}-ig" --is-enabled true --query 'data.id' --raw-output)
RT=$(oci network vcn get --vcn-id "$VCN" --query 'data."default-route-table-id"' --raw-output)
SL=$(oci network vcn get --vcn-id "$VCN" --query 'data."default-security-list-id"' --raw-output)

cat > "$tmp/routes.json" <<EOF
[{"cidrBlock":"0.0.0.0/0","networkEntityId":"$IG"}]
EOF
oci network route-table update --rt-id "$RT" --route-rules "file://$tmp/routes.json" --force >/dev/null

cat > "$tmp/ingress.json" <<'EOF'
[
  {"source":"0.0.0.0/0","sourceType":"CIDR_BLOCK","protocol":"6",
   "options":{"destinationPortRange":{"min":22,"max":22}}},
  {"source":"0.0.0.0/0","sourceType":"CIDR_BLOCK","protocol":"6",
   "options":{"destinationPortRange":{"min":4096,"max":4096}}}
]
EOF
oci network security-list update --security-list-id "$SL" \
  --ingress-security-rules "file://$tmp/ingress.json" --force >/dev/null

SUBNET=$(oci network subnet create --compartment-id "$TENANCY" --vcn-id "$VCN" \
  --cidr-block 10.0.1.0/24 --display-name "${PREFIX}-subnet" \
  --prohibit-public-ip-on-vnic false --query 'data.id' --raw-output)

echo "== cari image Ubuntu 24.04 ARM64 =="
IMAGE=$(oci compute image list --compartment-id "$TENANCY" \
  --operating-system "Canonical Ubuntu" --operating-system-version "24.04" \
  --shape "VM.Standard.A1.Flex" --sort-by TIMECREATED --sort-order DESC \
  --query 'data[0].id' --raw-output)
echo "image: $IMAGE"

launch() {
  local name=$1 ad=$2
  oci compute instance launch \
    --availability-domain "$ad" \
    --compartment-id "$TENANCY" \
    --shape "VM.Standard.A1.Flex" \
    --shape-config "{\"OCPUs\":$OCPU,\"MemoryInGBs\":$MEM}" \
    --image-id "$IMAGE" \
    --subnet-id "$SUBNET" \
    --assign-public-ip true \
    --ssh-authorized-keys-file "$SSH_PUB" \
    --display-name "$name" \
    --query 'data.id' --raw-output 2>"$tmp/err"
}

for name in render build; do
  ok=0
  echo "== membuat VM $name ($OCPU OCPU / $MEM GB) =="
  for round in 1 2 3; do
    for ad in $ADS; do
      echo "coba $name @ $ad (round $round)..."
      if id=$(launch "$name" "$ad"); then
        echo "$name OK: $id"
        ok=1
        break 2
      fi
      grep -io 'out of host capacity\|LimitExceeded\|error[^"]*' "$tmp/err" | head -n 1 || true
      sleep 30
    done
  done
  [ "$ok" -eq 1 ] || { echo "GAGAL membuat $name — coba lagi nanti / AD lain"; exit 1; }
done

echo "== selesai =="
oci compute instance list --compartment-id "$TENANCY" \
  --query "data[?starts_with(display-name,'$PREFIX')].[display-name,\"public-ip\",lifecycle-state]" \
  --output table
echo "User SSH: ubuntu"
echo "Next: install setup script dari repo opencode-codespace (vps/setup-render.sh & vps/setup-build.sh)"
