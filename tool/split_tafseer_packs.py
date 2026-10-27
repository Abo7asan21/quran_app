#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Tafseer Pack Splitter & Optimizer (أداة تفكيك وضغط حزم كتب التفسير)
===================================================================
Splits the monolithic 'assets/database/tafseer.db' into modular,
standalone SQLite databases stored in 'tool/packs/':
- muyassar.db (~2.8 MB) -> Bundled with the app as default 100% offline
- mizan.db              -> Downloadable pack
- majma.db              -> Downloadable pack
- amthal.db             -> Downloadable pack
- tibyan.db             -> Downloadable pack
- burhan.db             -> Downloadable pack
- mawahib.db            -> Downloadable pack
- bayan.db              -> Downloadable pack

Schema for each pack:
    CREATE TABLE tafseer (
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        text TEXT NOT NULL,
        PRIMARY KEY (surah, ayah)
    );
"""

import os
import sys
import shutil
import sqlite3

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
SOURCE_DB = os.path.join(PROJECT_ROOT, "assets", "database", "tafseer.db")
PACKS_DIR = os.path.join(SCRIPT_DIR, "packs")
BUNDLED_DIR = os.path.join(PROJECT_ROOT, "assets", "database")


def split_packs():
    if not os.path.exists(SOURCE_DB):
        print(f"❌ Error: Source database not found at {SOURCE_DB}")
        sys.exit(1)

    os.makedirs(PACKS_DIR, exist_ok=True)
    os.makedirs(BUNDLED_DIR, exist_ok=True)

    print("=" * 65)
    print("📦 SPLITTING TAFSEER DATABASE INTO MODULAR PACKS")
    print("=" * 65)
    print(f"📍 Source DB  : {SOURCE_DB} ({os.path.getsize(SOURCE_DB) / (1024 * 1024):.2f} MB)")
    print(f"📂 Output Dir  : {PACKS_DIR}")
    print("=" * 65 + "\n")

    src_conn = sqlite3.connect(SOURCE_DB)
    c = src_conn.cursor()

    # Get distinct books
    c.execute("SELECT DISTINCT book_id, COUNT(*) FROM tafseer_content GROUP BY book_id ORDER BY COUNT(*) DESC;")
    books = c.fetchall()
    print(f"Found {len(books)} books in source database:\n")

    exported_files = []

    for book_id, verse_count in books:
        dest_filename = f"{book_id}.db"
        dest_path = os.path.join(PACKS_DIR, dest_filename)

        # Remove existing if present
        if os.path.exists(dest_path):
            os.remove(dest_path)

        dest_conn = sqlite3.connect(dest_path)
        dest_c = dest_conn.cursor()

        # Create standardized schema
        dest_c.execute("PRAGMA journal_mode = DELETE;")
        dest_c.execute("""
            CREATE TABLE tafseer (
                surah INTEGER NOT NULL,
                ayah INTEGER NOT NULL,
                text TEXT NOT NULL,
                PRIMARY KEY (surah, ayah)
            );
        """)
        dest_c.execute("CREATE INDEX idx_tafseer_surah_ayah ON tafseer (surah, ayah);")

        # For muyassar, also include tafseer_content table for legacy compatibility
        if book_id == "muyassar":
            dest_c.execute("""
                CREATE TABLE tafseer_content (
                    book_id TEXT NOT NULL,
                    surah INTEGER NOT NULL,
                    ayah INTEGER NOT NULL,
                    text TEXT NOT NULL,
                    PRIMARY KEY (book_id, surah, ayah)
                );
            """)
            dest_c.execute("CREATE INDEX idx_tafseer_lookup ON tafseer_content (book_id, surah, ayah);")

        # Fetch all verses for this book
        c.execute("SELECT surah, ayah, text FROM tafseer_content WHERE book_id = ? ORDER BY surah, ayah;", (book_id,))
        rows = c.fetchall()

        for s, a, txt in rows:
            dest_c.execute("INSERT INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);", (s, a, txt))
            if book_id == "muyassar":
                dest_c.execute("INSERT INTO tafseer_content (book_id, surah, ayah, text) VALUES (?, ?, ?, ?);", ("muyassar", s, a, txt))

        dest_conn.commit()

        # Optimize size
        dest_c.execute("VACUUM;")
        dest_conn.close()

        size_mb = os.path.getsize(dest_path) / (1024 * 1024)
        print(f"  ✅ Exported {book_id:<12} -> {dest_filename:<15} ({verse_count:>5,} verses, {size_mb:>6.2f} MB)")
        exported_files.append((book_id, dest_filename, verse_count, size_mb))

    src_conn.close()

    # Copy lightweight muyassar.db into assets/database/
    muyassar_pack = os.path.join(PACKS_DIR, "muyassar.db")
    if os.path.exists(muyassar_pack):
        bundled_muyassar = os.path.join(BUNDLED_DIR, "muyassar.db")
        shutil.copy2(muyassar_pack, bundled_muyassar)
        print(f"\n📦 Copied bundled pack -> {bundled_muyassar} ({os.path.getsize(bundled_muyassar) / (1024 * 1024):.2f} MB)")

    print("\n" + "=" * 65)
    print("📊 PACK EXPORT SUMMARY")
    print("=" * 65)
    for b_id, fname, v_cnt, sz in exported_files:
        print(f"{fname:<16} | {v_cnt:>5,} verses | {sz:>6.2f} MB")
    print("=" * 65 + "\n")


if __name__ == "__main__":
    split_packs()
