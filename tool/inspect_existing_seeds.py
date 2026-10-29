#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import os, sys, sqlite3
if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")

packs = ["burhan.db", "mawahib.db", "bayan.db"]
for p in packs:
    fpath = os.path.join(os.path.dirname(__file__), "packs", p)
    conn = sqlite3.connect(fpath)
    c = conn.cursor()
    c.execute("SELECT surah, ayah, length(text), substr(text, 1, 80) FROM tafseer;")
    rows = c.fetchall()
    print(f"\n=== {p} ({len(rows)} verses) ===")
    for r in rows:
        print(f"  Surah {r[0]}, Ayah {r[1]}: len={r[2]} | {r[3]}...")
    conn.close()
