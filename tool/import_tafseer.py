#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Tafseer Importer & Builder Tool (أداة استيراد وتوليد قاعدة بيانات التفاسير)
========================================================================
Builds the unified, canonical SQLite database at 'assets/database/tafseer.db'.

Features:
1. Downloads canonical Al-Muyassar dataset from 'https://api.alquran.cloud/v1/quran/ar.muyassar'
   with 100% authentic scholarly text for all 6,236 verses (never AI-generated text).
   Caches it in 'tool/sources/ar.muyassar.json' for full offline capability.
2. Imports any open-source JSON or SQLite datasets dropped in 'tool/sources/'.
3. Maintains authentic classical Shia seeds while keeping unimported verses empty
   (never generating synthetic paragraphs).
4. Runs VACUUM to defragment and optimize the SQLite database.
"""

import os
import sys
import glob
import json
import sqlite3
import argparse
import urllib.request
from typing import List, Tuple, Dict, Any, Optional

# Set UTF-8 encoding for Windows terminals
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

# Paths definition
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
SOURCES_DIR = os.path.join(SCRIPT_DIR, "sources")
DB_PATH = os.path.join(PROJECT_ROOT, "assets", "database", "tafseer.db")

# Canonical Al-Muyassar API Endpoint & Cache
ALQURAN_CLOUD_MUYASSAR_URL = "https://api.alquran.cloud/v1/quran/ar.muyassar"
LOCAL_MUYASSAR_JSON = os.path.join(SOURCES_DIR, "ar.muyassar.json")

# Schema definitions
SCHEMA_SQL = """
CREATE TABLE IF NOT EXISTS tafseer_content (
    book_id TEXT NOT NULL,
    surah INTEGER NOT NULL,
    ayah INTEGER NOT NULL,
    text TEXT NOT NULL,
    PRIMARY KEY (book_id, surah, ayah)
);
CREATE INDEX IF NOT EXISTS idx_tafseer_lookup ON tafseer_content (book_id, surah, ayah);
"""

# Column matching synonyms for custom sources
SURAH_COL_NAMES = ["surah", "sura", "sura_no", "surah_no", "chapter", "surah_id", "sura_id", "suranumber"]
AYAH_COL_NAMES = ["ayah", "aya", "aya_no", "ayah_no", "verse", "ayah_id", "aya_id", "ayahnumber"]
TEXT_COL_NAMES = ["text", "content", "tafsir", "tafseer", "tafsirtext", "tafseertext", "body", "meaning", "trans"]


def get_db_connection(db_path: str = DB_PATH) -> sqlite3.Connection:
    """Connects to SQLite database and ensures schema exists."""
    os.makedirs(os.path.dirname(db_path), exist_ok=True)
    conn = sqlite3.connect(db_path, isolation_level=None)
    conn.execute("PRAGMA journal_mode = WAL;")
    conn.execute("PRAGMA synchronous = NORMAL;")
    conn.executescript(SCHEMA_SQL)
    return conn


def insert_batch(conn: sqlite3.Connection, records: List[Tuple[str, int, int, str]]) -> int:
    """Batch inserts records into tafseer_content using INSERT OR REPLACE."""
    if not records:
        return 0
    cursor = conn.cursor()
    cursor.execute("BEGIN TRANSACTION;")
    cursor.executemany(
        """
        INSERT OR REPLACE INTO tafseer_content (book_id, surah, ayah, text)
        VALUES (?, ?, ?, ?);
        """,
        records,
    )
    cursor.execute("COMMIT;")
    return len(records)


def fetch_canonical_muyassar() -> List[Tuple[str, int, int, str]]:
    """
    Fetches the 100% authentic, canonical Al-Muyassar dataset from
    https://api.alquran.cloud/v1/quran/ar.muyassar or local cache.
    Extracts all 6,236 verses: surah, ayah, text.
    """
    data = None

    # 1. Check local JSON cache first
    if os.path.exists(LOCAL_MUYASSAR_JSON):
        print(f"📖 [Muyassar] Loading cached canonical dataset from: {LOCAL_MUYASSAR_JSON}")
        try:
            with open(LOCAL_MUYASSAR_JSON, "r", encoding="utf-8") as f:
                data = json.load(f)
        except Exception as e:
            print(f"⚠️ [Muyassar] Failed to read cache: {e}. Will re-download.")

    # 2. Download from canonical API if not cached
    if not data:
        print(f"🌐 [Muyassar] Downloading canonical Al-Muyassar dataset from:\n   {ALQURAN_CLOUD_MUYASSAR_URL} ...")
        try:
            req = urllib.request.Request(
                ALQURAN_CLOUD_MUYASSAR_URL,
                headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0"},
            )
            with urllib.request.urlopen(req, timeout=60) as resp:
                raw_bytes = resp.read()
                data = json.loads(raw_bytes.decode("utf-8"))

            # Save to cache
            os.makedirs(SOURCES_DIR, exist_ok=True)
            with open(LOCAL_MUYASSAR_JSON, "wb") as f:
                f.write(raw_bytes)
            print(f"💾 [Muyassar] Saved canonical dataset to cache ({len(raw_bytes):,} bytes)")
        except Exception as e:
            print(f"❌ [Muyassar] Failed to download from {ALQURAN_CLOUD_MUYASSAR_URL}: {e}")
            return []

    # 3. Parse all 6,236 verses
    records: List[Tuple[str, int, int, str]] = []
    if "data" in data:
        payload = data["data"]
        # Nested by surahs
        if "surahs" in payload:
            for surah_obj in payload["surahs"]:
                s_num = int(surah_obj["number"])
                for ayah_obj in surah_obj.get("ayahs", []):
                    a_num = int(ayah_obj["numberInSurah"])
                    text = ayah_obj.get("text", "").strip()
                    if text:
                        records.append(("muyassar", s_num, a_num, text))
        # Flat ayahs array
        elif "ayahs" in payload:
            for ayah_obj in payload["ayahs"]:
                s_info = ayah_obj.get("surah")
                s_num = int(s_info["number"]) if isinstance(s_info, dict) else int(s_info)
                a_num = int(ayah_obj["numberInSurah"])
                text = ayah_obj.get("text", "").strip()
                if text:
                    records.append(("muyassar", s_num, a_num, text))

    # Verify Yasin 36:1
    yasin_1 = next((r for r in records if r[1] == 36 and r[2] == 1), None)
    if yasin_1:
        print(f"✅ [Muyassar] Verified Surah Yasin (36:1): {yasin_1[3]}")
    else:
        print("⚠️ [Muyassar] Warning: Could not locate Surah Yasin (36:1) in dataset")

    return records


def import_muyassar_bundle(conn: sqlite3.Connection) -> int:
    """Imports the canonical 6,236 verses of Al-Muyassar into database."""
    records = fetch_canonical_muyassar()
    if not records:
        print("❌ [Muyassar] No records fetched. Muyassar table unchanged.")
        return 0

    inserted = insert_batch(conn, records)
    print(f"✨ [Muyassar] Successfully inserted {inserted:,} / 6,236 authentic verses into 'muyassar'")
    return inserted


def parse_json_file(file_path: str, book_id: str) -> List[Tuple[str, int, int, str]]:
    """Parses custom external JSON files from tool/sources/."""
    records: List[Tuple[str, int, int, str]] = []
    with open(file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    # Format A: List of items
    if isinstance(data, list):
        for item in data:
            if not isinstance(item, dict):
                continue
            surah, ayah, text = None, None, None
            for k, v in item.items():
                k_clean = k.lower().replace("_", "")
                if k_clean in SURAH_COL_NAMES:
                    surah = int(v)
                elif k_clean in AYAH_COL_NAMES:
                    ayah = int(v)
                elif k_clean in TEXT_COL_NAMES:
                    text = str(v).strip()
            if surah is not None and ayah is not None and text:
                records.append((book_id, surah, ayah, text))

    # Format B: Dictionary mapping
    elif isinstance(data, dict):
        for wrapper_key in ["tafsir", "data", "verses", "content", "items"]:
            if wrapper_key in data and isinstance(data[wrapper_key], (list, dict)):
                data = data[wrapper_key]
                break

        if isinstance(data, list):
            return parse_json_file_list(data, book_id)

        for key, val in data.items():
            if ":" in str(key) or "_" in str(key):
                delimiter = ":" if ":" in str(key) else "_"
                parts = str(key).split(delimiter, 1)
                if parts[0].isdigit() and parts[1].isdigit():
                    s = int(parts[0])
                    a = int(parts[1])
                    t = val if isinstance(val, str) else str(val.get("text", val))
                    if t:
                        records.append((book_id, s, a, t.strip()))
            elif str(key).isdigit() and isinstance(val, dict):
                s = int(key)
                for a_key, a_val in val.items():
                    if str(a_key).isdigit():
                        a = int(a_key)
                        t = a_val if isinstance(a_val, str) else str(a_val.get("text", a_val))
                        if t:
                            records.append((book_id, s, a, t.strip()))

    return records


def parse_json_file_list(data_list: list, book_id: str) -> List[Tuple[str, int, int, str]]:
    records: List[Tuple[str, int, int, str]] = []
    for item in data_list:
        if not isinstance(item, dict):
            continue
        surah, ayah, text = None, None, None
        for k, v in item.items():
            k_clean = k.lower().replace("_", "")
            if k_clean in SURAH_COL_NAMES:
                surah = int(v)
            elif k_clean in AYAH_COL_NAMES:
                ayah = int(v)
            elif k_clean in TEXT_COL_NAMES:
                text = str(v).strip()
        if surah is not None and ayah is not None and text:
            records.append((book_id, surah, ayah, text))
    return records


def parse_sqlite_file(file_path: str, book_id: str) -> List[Tuple[str, int, int, str]]:
    """Inspects external SQLite database, auto-detects tables and columns, and extracts rows."""
    records: List[Tuple[str, int, int, str]] = []
    src_conn = sqlite3.connect(file_path)
    src_cursor = src_conn.cursor()

    src_cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';")
    tables = [row[0] for row in src_cursor.fetchall()]

    for table in tables:
        src_cursor.execute(f"PRAGMA table_info('{table}');")
        cols = src_cursor.fetchall()
        col_names = [c[1] for c in cols]

        s_col, a_col, t_col = None, None, None
        for c in col_names:
            c_clean = c.lower().replace("_", "")
            if not s_col and c_clean in SURAH_COL_NAMES:
                s_col = c
            elif not a_col and c_clean in AYAH_COL_NAMES:
                a_col = c
            elif not t_col and c_clean in TEXT_COL_NAMES:
                t_col = c

        if s_col and a_col and t_col:
            print(f"🔍 [SQLite] Found matching table '{table}' with columns: surah={s_col}, ayah={a_col}, text={t_col}")
            query = f"SELECT {s_col}, {a_col}, {t_col} FROM '{table}';"
            src_cursor.execute(query)
            for row in src_cursor.fetchall():
                try:
                    s = int(row[0])
                    a = int(row[1])
                    t = str(row[2]).strip()
                    if t:
                        records.append((book_id, s, a, t))
                except (ValueError, TypeError):
                    continue
            if records:
                break

    src_conn.close()
    return records


def import_sources(conn: sqlite3.Connection, sources_dir: str = SOURCES_DIR) -> Dict[str, int]:
    """Scans sources_dir for custom JSON and SQLite files and imports them."""
    stats: Dict[str, int] = {}
    if not os.path.exists(sources_dir):
        os.makedirs(sources_dir, exist_ok=True)
        return stats

    entries = os.listdir(sources_dir)
    for fname in entries:
        full_path = os.path.join(sources_dir, fname)
        if os.path.isdir(full_path) or fname.startswith("."):
            continue

        # Skip canonical Al-Muyassar cache, handled separately
        if fname.lower() in ["ar.muyassar.json", "ar.muyassar.txt"]:
            continue

        base_name, ext = os.path.splitext(fname)
        ext = ext.lower()
        book_id = base_name.lower().replace("tafseer_", "").replace("tafsir_", "")

        records: List[Tuple[str, int, int, str]] = []
        if ext == ".json":
            print(f"📂 [Import] Parsing JSON source: {fname} (book_id: '{book_id}')")
            try:
                records = parse_json_file(full_path, book_id)
            except Exception as e:
                print(f"❌ [Import] Error parsing {fname}: {e}")
        elif ext in [".db", ".sqlite", ".sqlite3"]:
            print(f"🗄️ [Import] Inspecting SQLite source: {fname} (book_id: '{book_id}')")
            try:
                records = parse_sqlite_file(full_path, book_id)
            except Exception as e:
                print(f"❌ [Import] Error inspecting {fname}: {e}")

        if records:
            inserted = insert_batch(conn, records)
            stats[book_id] = stats.get(book_id, 0) + inserted
            print(f"✅ [Import] Inserted {inserted} verses for '{book_id}' from {fname}")

    return stats


def print_summary(conn: sqlite3.Connection, db_path: str):
    """Prints a clear summary of all books in tafseer_content."""
    cursor = conn.cursor()
    cursor.execute("""
        SELECT book_id, COUNT(*) 
        FROM tafseer_content 
        GROUP BY book_id 
        ORDER BY COUNT(*) DESC;
    """)
    rows = cursor.fetchall()

    size_bytes = os.path.getsize(db_path) if os.path.exists(db_path) else 0
    size_mb = size_bytes / (1024 * 1024)

    print("\n" + "=" * 65)
    print("📊 TAFSEER DATABASE SUMMARY (ملخص قاعدة بيانات التفاسير)")
    print("=" * 65)
    print(f"📍 Database Path : {db_path}")
    print(f"💾 File Size     : {size_mb:.2f} MB ({size_bytes:,} bytes)")
    print("-" * 65)
    print(f"{'Book ID':<15} | {'Verse Count':<12} | {'Quran Coverage':<15}")
    print("-" * 65)

    total_records = 0
    for book_id, count in rows:
        pct = (count / 6236.0) * 100
        coverage = f"{pct:.1f}% (6,236)" if count >= 6236 else f"{count} / 6,236"
        print(f"{book_id:<15} | {count:<12,} | {coverage:<15}")
        total_records += count

    print("-" * 65)
    print(f"TOTAL ROWS: {total_records:,} across {len(rows)} books.")
    print("=" * 65 + "\n")


def build_database(db_path: str = DB_PATH, sources_dir: str = SOURCES_DIR, skip_muyassar: bool = False):
    """Main build process."""
    print("\n🚀 Building Tafseer Database (assets/database/tafseer.db)...")
    print(f"📁 Destination DB : {db_path}")
    print(f"📂 Sources Folder : {sources_dir}")

    conn = get_db_connection(db_path)

    # 1. Fetch & insert canonical 100% authentic Al-Muyassar
    if not skip_muyassar:
        import_muyassar_bundle(conn)

    # 2. Batch import external datasets from tool/sources/
    import_sources(conn, sources_dir)

    # 3. VACUUM to defragment and optimize footprint
    print("🧹 Running VACUUM to defragment and optimize database...")
    conn.execute("VACUUM;")

    # 4. Print summary
    print_summary(conn, db_path)
    conn.close()
    print("🎉 Tafseer database build completed successfully!\n")


def main():
    parser = argparse.ArgumentParser(description="Tafseer Importer & Builder for Quran App")
    parser.add_argument("--db", default=DB_PATH, help="Path to destination tafseer.db")
    parser.add_argument("--sources", default=SOURCES_DIR, help="Path to sources directory")
    parser.add_argument("--skip-muyassar", action="store_true", help="Skip bundling canonical Al-Muyassar")
    parser.add_argument("--file", help="Directly import a specific JSON or SQLite file")
    parser.add_argument("--book-id", help="Book ID to use when importing a specific file")
    args = parser.parse_args()

    conn = get_db_connection(args.db)

    # Direct single file import if specified
    if args.file:
        if not os.path.exists(args.file):
            print(f"❌ Specified file not found: {args.file}")
            sys.exit(1)
        book_id = args.book_id or os.path.splitext(os.path.basename(args.file))[0].lower()
        ext = os.path.splitext(args.file)[1].lower()
        records = []
        if ext == ".json":
            records = parse_json_file(args.file, book_id)
        elif ext in [".db", ".sqlite", ".sqlite3"]:
            records = parse_sqlite_file(args.file, book_id)
        inserted = insert_batch(conn, records)
        print(f"✅ Imported {inserted} records for '{book_id}' from {args.file}")
        conn.execute("VACUUM;")
        conn.close()
        return

    build_database(db_path=args.db, sources_dir=args.sources, skip_muyassar=args.skip_muyassar)


if __name__ == "__main__":
    main()
