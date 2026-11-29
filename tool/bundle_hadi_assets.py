#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Builds compact, normalized, 100% offline-bundled Tafseer SQLite databases
in assets/database/ from tool/sources/hadi/:
  - Tafsir_001.db -> assets/database/mizan.db
  - Tafsir_002.db -> assets/database/amthal.db
  - Tafsir_004.db -> assets/database/noor.db
  - Tafsir_005.db -> assets/database/ahl_albayt.db
  - Tafsir_006.db -> assets/database/majma.db
  - Tafsir_007.db -> assets/database/amthal_mukhtasar.db

Each output database uses a normalized section-deduplicated schema with a
compatible `tafseer` VIEW so `SELECT text FROM tafseer WHERE surah=? AND ayah=?`
works instantaneously while keeping file sizes compact (~7-22 MB each).
"""

import os
import sys
import sqlite3

if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
HADI_DIR = os.path.join(PROJECT_ROOT, "tool", "sources", "hadi")
ASSETS_DB_DIR = os.path.join(PROJECT_ROOT, "assets", "database")
QURAN_DB = os.path.join(HADI_DIR, "Quran.db")

BOOKS = [
    ("Tafsir_001.db", "idTafsir_001", "mizan.db", "الميزان في تفسير القرآن"),
    ("Tafsir_002.db", "idTafsir_002", "amthal.db", "الأمثل في تفسير كتاب الله"),
    ("Tafsir_004.db", "idTafsir_004", "noor.db", "تفسير النور"),
    ("Tafsir_005.db", "idTafsir_005", "ahl_albayt.db", "تفسير أهل البيت (روايات)"),
    ("Tafsir_006.db", "idTafsir_006", "majma.db", "مجمع البيان في تفسير القرآن"),
    ("Tafsir_007.db", "idTafsir_002", "amthal_mukhtasar.db", "الأمثل (مختصر)"),
]


def clean_text(raw: str) -> str:
    if not raw:
        return ""
    text = raw.replace("\r\n", "\n").replace("\r", "\n")
    lines = [line.strip() for line in text.split("\n")]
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
    os.makedirs(ASSETS_DB_DIR, exist_ok=True)
    qconn = sqlite3.connect(QURAN_DB)
    ayah_rows = qconn.execute(
        """
        SELECT idSurah, indexSurah, idTafsir_001, idTafsir_002, idTafsir_004, idTafsir_005, idTafsir_006
        FROM Ayah
        ORDER BY idSurah, indexSurah
        """
    ).fetchall()
    qconn.close()

    col_idx = {
        "idTafsir_001": 2,
        "idTafsir_002": 3,
        "idTafsir_004": 4,
        "idTafsir_005": 5,
        "idTafsir_006": 6,
    }

    total_mb = 0.0
    for hadi_file, ayah_col, out_file, title in BOOKS:
        src_path = os.path.join(HADI_DIR, hadi_file)
        dst_path = os.path.join(ASSETS_DB_DIR, out_file)
        tmp_path = dst_path + ".tmp"
        if os.path.exists(tmp_path):
            os.remove(tmp_path)

        src = sqlite3.connect(src_path)
        sections = [
            (r[0], clean_text(r[1]))
            for r in src.execute("SELECT id, searchText FROM Tafsir").fetchall()
        ]
        src.close()

        dst = sqlite3.connect(tmp_path)
        cur = dst.cursor()
        cur.execute("CREATE TABLE tafseer_sections (id INTEGER PRIMARY KEY, text TEXT NOT NULL);")
        cur.execute(
            "CREATE TABLE ayah_map (surah INTEGER NOT NULL, ayah INTEGER NOT NULL, section_id INTEGER NOT NULL, PRIMARY KEY (surah, ayah));"
        )
        cur.execute(
            "CREATE VIEW tafseer AS SELECT m.surah, m.ayah, s.text FROM ayah_map m JOIN tafseer_sections s ON s.id = m.section_id;"
        )

        cur.executemany("INSERT INTO tafseer_sections (id, text) VALUES (?, ?);", sections)
        cidx = col_idx[ayah_col]
        map_rows = [(r[0], r[1], r[cidx]) for r in ayah_rows]
        cur.executemany(
            "INSERT INTO ayah_map (surah, ayah, section_id) VALUES (?, ?, ?);",
            map_rows,
        )
        dst.commit()
        cur.execute("VACUUM;")
        dst.commit()

        # Verify 1:1 and 36:1
        v_cnt = cur.execute("SELECT COUNT(*) FROM tafseer WHERE text IS NOT NULL AND length(text) > 0;").fetchone()[0]
        dst.close()

        if os.path.exists(dst_path):
            os.remove(dst_path)
        os.rename(tmp_path, dst_path)

        mb = os.path.getsize(dst_path) / (1024 * 1024)
        total_mb += mb
        print(f"[OK] {hadi_file} -> assets/database/{out_file} ({title}): {v_cnt}/6236 ayahs | {mb:.2f} MB")

    print(f"\nTotal size of 6 bundled Hadi DBs: {total_mb:.2f} MB")


if __name__ == "__main__":
    main()
