#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Migrates the 4 authentic Shia Tafseer books from Al-Quran Al-Hadi (tool/sources/hadi/)
into clean standalone SQLite packs in tool/packs/:
  - Tafsir_001.db -> tool/packs/mizan.db  (الميزان)
  - Tafsir_002.db -> tool/packs/amthal.db (الأمثل)
  - Tafsir_005.db -> tool/packs/burhan.db (أهل البيت / البرهان)
  - Tafsir_006.db -> tool/packs/majma.db  (مجمع البيان)

Preserves existing packs: muyassar.db, tibyan.db, bayan.db, mawahib.db.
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
HADI_DIR = os.path.join(PROJECT_ROOT, "tool", "sources", "hadi")
PACKS_DIR = os.path.join(PROJECT_ROOT, "tool", "packs")
QURAN_DB = os.path.join(HADI_DIR, "Quran.db")

MIGRATIONS = [
    ("Tafsir_001.db", "idTafsir_001", "mizan.db", "تفسير الميزان"),
    ("Tafsir_002.db", "idTafsir_002", "amthal.db", "التفسير الأمثل"),
    ("Tafsir_005.db", "idTafsir_005", "burhan.db", "تفسير البرهان / أهل البيت (روايات)"),
    ("Tafsir_006.db", "idTafsir_006", "majma.db", "مجمع البيان في تفسير القرآن"),
]


def clean_text(raw: str) -> str:
    if not raw:
        return ""
    text = raw.replace("\r\n", "\n").replace("\r", "\n")
    lines = [line.strip() for line in text.split("\n")]
    # Collapse >2 consecutive blank lines
    out = []
    blank_run = 0
    for line in lines:
        if line == "":
            blank_run += 1
            if blank_run <= 1:
                out.append("")
        else:
            blank_run = 0
            out.append(line)
    return "\n".join(out).strip()


def main():
    if not os.path.exists(QURAN_DB):
        raise FileNotFoundError(f"Missing Hadi Quran.db at {QURAN_DB}")

    qconn = sqlite3.connect(QURAN_DB)
    ayah_rows = qconn.execute(
        """
        SELECT idSurah, indexSurah, idTafsir_001, idTafsir_002, idTafsir_005, idTafsir_006
        FROM Ayah
        ORDER BY idSurah, indexSurah
        """
    ).fetchall()
    qconn.close()

    col_index_map = {
        "idTafsir_001": 2,
        "idTafsir_002": 3,
        "idTafsir_005": 4,
        "idTafsir_006": 5,
    }

    print("=" * 72)
    print("HADI -> STANDALONE TAFSEER PACKS MIGRATION")
    print("=" * 72)

    for hadi_file, ayah_col, pack_file, arabic_name in MIGRATIONS:
        src_path = os.path.join(HADI_DIR, hadi_file)
        dst_path = os.path.join(PACKS_DIR, pack_file)
        tmp_path = dst_path + ".tmp"

        if os.path.exists(tmp_path):
            os.remove(tmp_path)

        src_conn = sqlite3.connect(src_path)
        tafsir_map = {
            row[0]: clean_text(row[1])
            for row in src_conn.execute("SELECT id, searchText FROM Tafsir").fetchall()
        }
        src_conn.close()

        dst_conn = sqlite3.connect(tmp_path)
        dst_cur = dst_conn.cursor()
        dst_cur.execute(
            "CREATE TABLE tafseer (surah INTEGER, ayah INTEGER, text TEXT, PRIMARY KEY (surah, ayah));"
        )

        cidx = col_index_map[ayah_col]
        batch = []
        for arow in ayah_rows:
            surah = arow[0]
            ayah = arow[1]
            tid = arow[cidx]
            text = tafsir_map.get(tid, "")
            batch.append((surah, ayah, text))

        dst_cur.executemany(
            "INSERT INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);",
            batch,
        )
        dst_conn.commit()
        dst_cur.execute("VACUUM;")
        dst_conn.commit()

        count = dst_cur.execute("SELECT COUNT(*) FROM tafseer;").fetchone()[0]
        non_empty = dst_cur.execute(
            "SELECT COUNT(*) FROM tafseer WHERE text IS NOT NULL AND length(text) > 0;"
        ).fetchone()[0]
        dst_conn.close()

        if os.path.exists(dst_path):
            os.remove(dst_path)
        os.rename(tmp_path, dst_path)

        size_mb = os.path.getsize(dst_path) / (1024 * 1024)
        print(
            f"[OK] {hadi_file:13s} -> {pack_file:10s} ({arabic_name}): "
            f"{non_empty}/{count} ayahs | {size_mb:.2f} MB"
        )

    print("\n" + "=" * 72)
    print("SAMPLE: Surah Yasin (36:1) from updated packs")
    print("=" * 72)
    for pack_file, label in [("amthal.db", "الأمثل"), ("mizan.db", "الميزان")]:
        conn = sqlite3.connect(os.path.join(PACKS_DIR, pack_file))
        txt = conn.execute(
            "SELECT text FROM tafseer WHERE surah = 36 AND ayah = 1;"
        ).fetchone()[0]
        conn.close()
        print(f"\n--- {label} ({pack_file}) [36:1] | total length: {len(txt)} chars ---")
        print(txt[:700] + ("..." if len(txt) > 700 else ""))


if __name__ == "__main__":
    main()
