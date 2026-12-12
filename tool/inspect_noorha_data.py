#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Inspection script for org.noorha.quran SQLite databases in tool/sources/noorha_db/
"""

import os
import sys
import sqlite3

if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
NOORHA_DIR = os.path.join(PROJECT_ROOT, "tool", "sources", "noorha_db")


def inspect_db_schema(db_name: str):
    path = os.path.join(NOORHA_DIR, db_name)
    print("\n" + "=" * 72)
    print(f"DATABASE: {db_name} (exists={os.path.exists(path)}, size={os.path.getsize(path)/(1024*1024):.2f} MB)" if os.path.exists(path) else f"MISSING: {db_name}")
    print("=" * 72)
    if not os.path.exists(path):
        return None

    conn = sqlite3.connect(path)
    cur = conn.cursor()
    tables = [r[0] for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;").fetchall()]
    print("Tables:", tables)
    for t in tables:
        cols = cur.execute(f"PRAGMA table_info({t});").fetchall()
        col_desc = [(c[1], c[2]) for c in cols]
        cnt = cur.execute(f"SELECT COUNT(*) FROM {t};").fetchone()[0]
        print(f"  - Table `{t}` ({cnt} rows): columns={col_desc}")
    return conn


def main():
    if not os.path.exists(NOORHA_DIR):
        print(f"[!] Directory not found: {NOORHA_DIR}")
        return

    print("Files in noorha_db/:", sorted(os.listdir(NOORHA_DIR)))

    # 1. Inspect quran_words7.db
    wconn = inspect_db_schema("quran_words7.db")
    if wconn:
        cur = wconn.cursor()
        tables = [r[0] for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table';").fetchall()]
        for t in tables:
            print(f"\n  [Sample from {t} (first 5 rows)]:")
            for row in cur.execute(f"SELECT * FROM {t} LIMIT 5;").fetchall():
                print("   ", row)
            # Also try Surah 2 sample if surah column exists
            cols = [c[1].lower() for c in cur.execute(f"PRAGMA table_info({t});").fetchall()]
            surah_col = next((c for c in cols if "surah" in c or "sura" in c), None)
            if surah_col:
                print(f"\n  [Sample from {t} where {surah_col}=2 (first 3 rows)]:")
                for row in cur.execute(f"SELECT * FROM {t} WHERE {surah_col}=2 LIMIT 3;").fetchall():
                    print("   ", row)
        wconn.close()

    # 2. Inspect resource_info31.db
    riconn = inspect_db_schema("resource_info31.db")
    if riconn:
        cur = riconn.cursor()
        tables = [r[0] for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table';").fetchall()]
        for t in tables:
            print(f"\n  [All rows from {t} (up to 40)]:")
            for row in cur.execute(f"SELECT * FROM {t} LIMIT 40;").fetchall():
                print("   ", row)
        riconn.close()

    # 3. Inspect resource.db
    rconn = inspect_db_schema("resource.db")
    if rconn:
        cur = rconn.cursor()
        tables = [r[0] for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table';").fetchall()]
        for t in tables:
            print(f"\n  [Sample from {t} (first 5 rows)]:")
            for row in cur.execute(f"SELECT * FROM {t} LIMIT 5;").fetchall():
                print("   ", [str(x)[:200].replace("\n", " ") for x in row])

        # Try to find I'rab resources & sample for Surah 1 Ayah 1 or 2
        if os.path.exists(os.path.join(NOORHA_DIR, "resource_info31.db")):
            riconn2 = sqlite3.connect(os.path.join(NOORHA_DIR, "resource_info31.db"))
            rtables = [r[0] for r in riconn2.execute("SELECT name FROM sqlite_master WHERE type='table';").fetchall()]
            if rtables:
                info_rows = riconn2.execute(f"SELECT * FROM {rtables[0]};").fetchall()
                irab_candidates = [
                    r for r in info_rows
                    if any(kw in str(r) for kw in ["إعراب", "اعراب", "المفردات", "معاني", "نحو", "صرف", "كلمات"])
                ]
                print("\n  [I'rab / Vocabulary resource candidates from resource_info31.db]:")
                for c in irab_candidates:
                    print("   ", c)
            riconn2.close()
        rconn.close()

    # 4. Inspect commentary_audio_2.db
    aconn = inspect_db_schema("commentary_audio_2.db")
    if aconn:
        cur = aconn.cursor()
        tables = [r[0] for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table';").fetchall()]
        for t in tables:
            print(f"\n  [Sample from {t} (first 3 rows)]:")
            for row in cur.execute(f"SELECT * FROM {t} LIMIT 3;").fetchall():
                print("   ", row)
        aconn.close()


if __name__ == "__main__":
    main()
