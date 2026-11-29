#!/usr/bin/env python3
"""Mesin simulasi toko mini — dipakai tim agent/subagent OpenCode.
Perintah: init | status | apply '<json>' | reset
"""
import json, random, sys, os

STATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "state.json")
PRODUCTS = {
    "roti":  {"cost": 5, "demand": 12, "price": 8},
    "susu":  {"cost": 7, "demand": 9,  "price": 11},
    "kopi":  {"cost": 9, "demand": 7,  "price": 14},
    "telur": {"cost": 6, "demand": 10, "price": 9},
    "snack": {"cost": 4, "demand": 14, "price": 7},
}
FIXED_COST = 12
MARKETING_COST = 15

def fresh():
    return {
        "day": 1, "cash": 200.0, "reputation": 50, "over": False,
        "inventory": {p: 10 for p in PRODUCTS},
        "prices": {p: PRODUCTS[p]["price"] for p in PRODUCTS},
        "history": [],
    }

def load():
    if not os.path.exists(STATE):
        return fresh()
    with open(STATE) as f:
        return json.load(f)

def save(s):
    with open(STATE, "w") as f:
        json.dump(s, f, indent=2)

def status(s):
    lines = [f"HARI {s['day']} | kas={s['cash']:.0f} | reputasi={s['reputation']}/100 | {'SELESAI' if s['over'] else 'buka'}"]
    lines.append("barang     stok  harga  modal")
    for p, d in PRODUCTS.items():
        lines.append(f"{p:<10} {s['inventory'][p]:>4}  {s['prices'][p]:>5}  {d['cost']:>5}")
    if s["history"]:
        lines.append("riwayat: " + " | ".join(h["ringkas"] for h in s["history"][-5:]))
    return "\n".join(lines)

def apply(s, dec):
    if s["over"]:
        return "Toko sudah bangkrut. Reset dulu."
    log = []
    # stocker: restock
    for p, q in (dec.get("restock") or {}).items():
        if p not in PRODUCTS or not isinstance(q, int) or q <= 0:
            continue
        cost = q * PRODUCTS[p]["cost"]
        s["cash"] -= cost
        s["inventory"][p] += q
        log.append(f"beli {q} {p} (-{cost})")
    # kasir: harga + promo
    for p, price in (dec.get("prices") or {}).items():
        if p in PRODUCTS and isinstance(price, (int, float)) and price > 0:
            s["prices"][p] = price
            log.append(f"harga {p}={price}")
    if dec.get("marketing"):
        s["cash"] -= MARKETING_COST
        s["reputation"] = min(100, s["reputation"] + 6)
        log.append(f"promo (-{MARKETING_COST}, reputasi+6)")

    revenue = 0
    sold_total = 0
    stockouts = 0
    random.seed(s["day"] * 7717)
    for p, d in PRODUCTS.items():
        price = s["prices"][p]
        faktor_harga = max(0.2, 1 - 0.9 * (price - d["price"]) / d["price"])
        faktor_rep = 0.5 + s["reputation"] / 100
        demand = max(0, round(d["demand"] * faktor_harga * faktor_rep * random.uniform(0.85, 1.15)))
        sold = min(s["inventory"][p], demand)
        s["inventory"][p] -= sold
        revenue += sold * price
        sold_total += sold
        if sold < demand:
            stockouts += 1
        if price > d["price"] * 1.4:
            s["reputation"] -= 2
        if price <= d["price"] and sold > 0:
            s["reputation"] += 1
    s["reputation"] = max(0, min(100, s["reputation"] - stockouts))
    s["cash"] += revenue - FIXED_COST
    s["day"] += 1
    if s["cash"] < 0:
        s["over"] = True
    ringkas = f"H{s['day']-1}: +{revenue} / -{FIXED_COST} tetap, terjual {sold_total}, kas {s['cash']:.0f}"
    s["history"].append({"ringkas": ringkas, "log": log, "revenue": revenue, "sold": sold_total})
    save(s)
    return ringkas + "\n" + status(s)

def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "status"
    if cmd == "init" or cmd == "reset":
        save(fresh()); print(status(load()))
    elif cmd == "status":
        print(status(load()))
    elif cmd == "apply":
        if len(sys.argv) < 3:
            print("pakai: sim.py apply '{\"restock\":{...},\"prices\":{...},\"marketing\":true}'")
            return
        print(apply(load(), json.loads(sys.argv[2])))
    else:
        print("perintah: init | status | apply <json> | reset")

if __name__ == "__main__":
    main()
