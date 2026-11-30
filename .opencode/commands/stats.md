---
description: Tampilkan statistik token dan biaya sesi OpenCode dari database
---
Tampilkan statistik token sesi OpenCode dalam Bahasa Indonesia. Jalankan query read-only ini:

!`python3 -c "import os,sqlite3; db=os.environ.get('OPENCODE_DB','/root/.oc-opencode2/data/opencode/opencode.db'); c=sqlite3.connect('file:'+db+'?mode=ro', uri=True); print(c.execute('SELECT COUNT(*), ROUND(SUM(cost),4), SUM(tokens_input), SUM(tokens_output), SUM(tokens_reasoning), SUM(tokens_cache_read), SUM(tokens_cache_write) FROM session_v2').fetchone())"`

Urutkan hasilnya jadi tabel yang enak dibaca: cost, input, cache read, reasoning, output, cache write. Jangan pernah tampilkan prompt, judul sesi, credential, atau data sensitif lainnya — angka agregat saja.
