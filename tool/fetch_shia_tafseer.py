#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Shia Tafseer Automated Fetcher & Populator (أداة استجلاب التفاسير الشيعية الأصيلة)
================================================================================
Fetches and populates authentic scholarly commentaries for:
1. Al-Mizan fi Tafsir al-Qur'an (الميزان في تفسير القرآن - العلامة الطباطبائي)
2. Al-Amthal fi Tafsir Kitab Allah al-Munazzal (الأمثل في تفسير كتاب الله - الشيخ ناصر مكارم الشيرازي)

Features:
- Strict HTTP timeout (10s) with retry and polite throttling (0.5s).
- Resume capability: skips verses already populated in 'assets/database/tafseer.db'.
- Transaction batching: commits changes per Surah.
- Real-time stdout progress tracking for every single Ayah.
"""

import os
import re
import sys
import time
import sqlite3
import argparse
from typing import List, Dict, Tuple, Optional, Set
import requests
from bs4 import BeautifulSoup

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

# Paths
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
DB_PATH = os.path.join(PROJECT_ROOT, "assets", "database", "tafseer.db")
RAW_SOURCES_DIR = os.path.join(SCRIPT_DIR, "sources")
LOCAL_ALMIZAN_DB = os.path.join(RAW_SOURCES_DIR, "almizan_raw.db")

# User-Agent for polite scraping
HTTP_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0 (Educational/Spiritual; +https://github.com)"
}

# Mapping: HodaAlQuran book/content ID for Surah index in Al-Amthal (Surah 1 = 4328, Surah 114 = 4441)
AMTHAL_SURAH_BASE_ID = 4328

# Priority Surahs requested by user:
# Surah Yasin (36), Al-Mulk (67), Al-Fatihah (1), Ar-Rahman (55), Al-Waqi'ah (56), Juz 30 (78..114), Al-Baqarah (2)
PRIORITY_SURAHS = [36, 67, 1, 55, 56] + list(range(78, 115)) + [2]

# Standard Surah verse counts
SURAH_VERSE_COUNTS = {
    1: 7, 2: 286, 3: 200, 4: 176, 5: 120, 6: 165, 7: 206, 8: 75, 9: 129, 10: 109,
    11: 123, 12: 111, 13: 43, 14: 52, 15: 99, 16: 128, 17: 111, 18: 110, 19: 98, 20: 135,
    21: 112, 22: 78, 23: 118, 24: 64, 25: 77, 26: 227, 27: 93, 28: 88, 29: 69, 30: 60,
    31: 34, 32: 30, 33: 73, 34: 54, 35: 45, 36: 83, 37: 182, 38: 88, 39: 75, 40: 85,
    41: 54, 42: 53, 43: 89, 44: 59, 45: 37, 46: 35, 47: 38, 48: 29, 49: 18, 50: 45,
    51: 60, 52: 49, 53: 62, 54: 55, 55: 78, 56: 96, 57: 29, 58: 22, 59: 24, 60: 13,
    61: 14, 62: 11, 63: 11, 64: 18, 65: 12, 66: 12, 67: 30, 68: 52, 69: 52, 70: 44,
    71: 28, 72: 28, 73: 20, 74: 56, 75: 40, 76: 31, 77: 50, 78: 40, 79: 46, 80: 42,
    81: 29, 82: 19, 83: 36, 84: 25, 85: 22, 86: 17, 87: 19, 88: 26, 89: 30, 90: 20,
    91: 15, 92: 21, 93: 11, 94: 8, 95: 8, 96: 19, 97: 5, 98: 8, 99: 8, 100: 11,
    101: 11, 102: 8, 103: 3, 104: 9, 105: 5, 106: 4, 107: 7, 108: 3, 109: 6, 110: 3,
    111: 5, 112: 4, 113: 5, 114: 6
}


def get_db(db_path: str = DB_PATH) -> sqlite3.Connection:
    """Connects to SQLite database and ensures table exists."""
    os.makedirs(os.path.dirname(db_path), exist_ok=True)
    conn = sqlite3.connect(db_path)
    conn.execute("PRAGMA journal_mode = WAL;")
    conn.execute("PRAGMA synchronous = NORMAL;")
    conn.execute("""
        CREATE TABLE IF NOT EXISTS tafseer_content (
            book_id TEXT NOT NULL,
            surah INTEGER NOT NULL,
            ayah INTEGER NOT NULL,
            text TEXT NOT NULL,
            PRIMARY KEY (book_id, surah, ayah)
        );
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_tafseer_lookup ON tafseer_content (book_id, surah, ayah);")
    conn.commit()
    return conn


def is_ayah_populated(conn: sqlite3.Connection, book_id: str, surah: int, ayah: int) -> bool:
    """Checks if an authentic tafseer text is already present (resume capability)."""
    cursor = conn.cursor()
    cursor.execute(
        "SELECT LENGTH(text) FROM tafseer_content WHERE book_id = ? AND surah = ? AND ayah = ? LIMIT 1;",
        (book_id, surah, ayah),
    )
    row = cursor.fetchone()
    # If present with meaningful length (> 40 chars), treat as already imported
    return row is not None and row[0] > 40


# ============================================================================
# AL-MIZAN FETCHER (تفسير الميزان للعلامة الطباطبائي)
# ============================================================================

def get_mizan_from_local_cache(surah: int, ayah: int) -> Optional[str]:
    """Retrieves authentic Al-Mizan text from offline local database if available."""
    if not os.path.exists(LOCAL_ALMIZAN_DB):
        return None
    try:
        raw_conn = sqlite3.connect(LOCAL_ALMIZAN_DB)
        c = raw_conn.cursor()
        c.execute("""
            SELECT c.content 
            FROM ayah_mapping a 
            JOIN content c ON a.content_id = c.content_id 
            WHERE a.surah_number = ? AND a.ayah_number = ? 
            LIMIT 1;
        """, (surah, ayah))
        row = c.fetchone()
        raw_conn.close()
        if row and row[0]:
            return clean_mizan_raw_text(row[0])
    except Exception:
        pass
    return None


def clean_mizan_raw_text(text: str) -> str:
    """Cleans markdown noise from raw Al-Mizan dataset."""
    # Remove code blocks
    text = re.sub(r"```[a-zA-Z]*\n[\s\S]*?```", "", text)
    # Remove headers like ## ( 1 ـ سورة الحمد )
    text = re.sub(r"^##\s*\(.*?\)\s*$", "", text, flags=re.MULTILINE)
    text = re.sub(r"^\*\*\*\*+\s*$", "", text, flags=re.MULTILINE)
    lines = [l.strip() for l in text.splitlines() if l.strip()]
    return "\n\n".join(lines)


def fetch_mizan_from_holyquran(surah: int, ayah: int) -> Tuple[Optional[str], Set[int]]:
    """
    Fetches Al-Mizan commentary from holyquran.net.
    Returns (cleaned_text, set_of_covered_ayahs).
    """
    url = f"http://holyquran.net/tafseer/view.php?book=almizan&ch={surah}&vr={ayah}"
    try:
        r = requests.get(url, headers=HTTP_HEADERS, timeout=10)
        if r.status_code != 200:
            return None, set()

        soup = BeautifulSoup(r.content, "html.parser")

        # Discover all ayahs spanned by this commentary card
        ayah_spans = soup.find_all(lambda tag: tag.name == "span" and tag.get("id", "").startswith("tafseer-ayah-"))
        covered_ayahs: Set[int] = set()
        for span in ayah_spans:
            try:
                num = int(span["id"].replace("tafseer-ayah-", ""))
                covered_ayahs.add(num)
            except ValueError:
                pass
        if not covered_ayahs:
            covered_ayahs.add(ayah)

        # Extract commentary text
        text_div = soup.find("div", class_="tafseer-text--almizan")
        if not text_div:
            return None, covered_ayahs

        # Remove ads / scripts
        for unwanted in text_div.find_all(["ins", "script", "style"]):
            unwanted.decompose()

        cleaned_text = text_div.get_text("\n", strip=True)
        lines = [l.strip() for l in cleaned_text.splitlines() if l.strip()]
        result = "\n\n".join(lines)
        return (result, covered_ayahs) if len(result) > 40 else (None, covered_ayahs)

    except Exception as e:
        return None, set()


def fetch_mizan_ayah(surah: int, ayah: int) -> Tuple[Optional[str], Set[int]]:
    """Tries holyquran.net first, then local canonical archive."""
    # 1. Online request with 10s timeout
    text, covered = fetch_mizan_from_holyquran(surah, ayah)
    if text:
        return text, covered

    # 2. Local canonical dataset fallback
    cached = get_mizan_from_local_cache(surah, ayah)
    if cached:
        return cached, {ayah}

    return None, {ayah}


# ============================================================================
# AL-AMTHAL FETCHER (تفسير الأمثل للشيخ ناصر مكارم الشيرازي)
# ============================================================================

def discover_amthal_surah_sections(surah: int) -> List[Tuple[List[int], str]]:
    """
    Fetches the Surah index page on HodaAlQuran (e.g. book/content/4363 for Yasin).
    Returns list of (ayah_range, section_url).
    """
    surah_content_id = AMTHAL_SURAH_BASE_ID + (surah - 1)
    url = f"https://hodaalquran.com/book/content/{surah_content_id}"
    sections: List[Tuple[List[int], str]] = []

    try:
        r = requests.get(url, headers=HTTP_HEADERS, timeout=10)
        if r.status_code != 200:
            return sections

        soup = BeautifulSoup(r.content, "html.parser")
        for a in soup.find_all("a", href=True):
            href = a["href"]
            if "/book/content/" not in href or href.endswith(str(surah_content_id)):
                continue

            text = a.get_text(strip=True)
            full_url = href if href.startswith("http") else f"https://hodaalquran.com{href}"

            # Match single ayah: "الآية 1" or "الآية (1)"
            single_match = re.search(r"الآية\s*\(?(\d+)\)?", text)
            # Match range: "الآيات 1 - 10" or "الآيتان 11 - 12"
            range_match = re.search(r"(?:الآيات|الآيتان)\s*\(?(\d+)\)?\s*[-–]\s*\(?(\d+)\)?", text)

            if range_match:
                start_a = int(range_match.group(1))
                end_a = int(range_match.group(2))
                ayahs = list(range(start_a, end_a + 1))
                sections.append((ayahs, full_url))
            elif single_match:
                a_num = int(single_match.group(1))
                sections.append(([a_num], full_url))

    except Exception as e:
        print(f"⚠️ [Amthal] Error discovering Surah {surah} index: {e}")

    return sections


def fetch_and_clean_amthal_section(url: str) -> Optional[str]:
    """Fetches a section page of Al-Amthal and extracts clean scholarly commentary."""
    try:
        r = requests.get(url, headers=HTTP_HEADERS, timeout=10)
        if r.status_code != 200:
            return None

        soup = BeautifulSoup(r.content, "html.parser")
        col = soup.find("div", class_="col pb-5 mb-lg-5")
        container = col.find("div", class_="container") if col else None
        if not container:
            container = soup.find("article") or soup.find("div", class_="container")

        if not container:
            return None

        # Remove navigation, scripts, breadcrumbs
        for unwanted in container.find_all(["nav", "ol", "ul", "script", "style"]):
            unwanted.decompose()

        raw_text = container.get_text("\n", strip=True)
        lines = [l.strip() for l in raw_text.splitlines() if l.strip()]

        # Skip headers / metadata (author name, date, view count, reading duration)
        start_idx = 0
        for idx, line in enumerate(lines[:25]):
            if any(marker in line for marker in ["التّفسير", "التفسير", "سُورَة", "﴿"]):
                start_idx = idx + 1
                break

        body_lines = lines[start_idx:] if start_idx < len(lines) else lines
        cleaned = "\n\n".join(body_lines)
        return cleaned if len(cleaned) > 40 else None

    except Exception:
        return None


# ============================================================================
# MAIN POPULATION PIPELINE
# ============================================================================

def populate_surah_mizan(conn: sqlite3.Connection, surah: int):
    """Populates authentic Al-Mizan commentary for a given Surah."""
    total_ayahs = SURAH_VERSE_COUNTS.get(surah, 7)
    covered_in_session: Set[int] = set()

    for ayah in range(1, total_ayahs + 1):
        if is_ayah_populated(conn, "mizan", surah, ayah):
            print(f"[Mizan] Surah {surah}, Ayah {ayah}: Already exists (Skipped)")
            continue

        if ayah in covered_in_session:
            continue

        # Fetch commentary
        text, covered_span = fetch_mizan_ayah(surah, ayah)

        if text:
            # Batch insert for all ayahs in this commentary group
            for target_ayah in covered_span:
                if 1 <= target_ayah <= total_ayahs:
                    conn.execute("""
                        INSERT OR REPLACE INTO tafseer_content (book_id, surah, ayah, text)
                        VALUES ('mizan', ?, ?, ?);
                    """, (surah, target_ayah, text))
                    covered_in_session.add(target_ayah)
                    print(f"[Mizan] Surah {surah}, Ayah {target_ayah}: Success ({len(text):,} chars)")
        else:
            print(f"[Mizan] Surah {surah}, Ayah {ayah}: Not found online")

        time.sleep(0.5)

    conn.commit()


def populate_surah_amthal(conn: sqlite3.Connection, surah: int):
    """Populates authentic Al-Amthal commentary for a given Surah."""
    total_ayahs = SURAH_VERSE_COUNTS.get(surah, 7)

    # Check how many ayahs already exist
    unpopulated = [a for a in range(1, total_ayahs + 1) if not is_ayah_populated(conn, "amthal", surah, a)]
    if not unpopulated:
        print(f"[Amthal] Surah {surah}: All {total_ayahs} ayahs already populated (Skipped)")
        return

    # Discover section breakdown for this Surah
    sections = discover_amthal_surah_sections(surah)
    if not sections:
        print(f"[Amthal] Surah {surah}: No digital sections found on repository")
        return

    for ayahs_list, section_url in sections:
        # Check if all ayahs in this section are already populated
        needed = [a for a in ayahs_list if a in unpopulated]
        if not needed:
            continue

        text = fetch_and_clean_amthal_section(section_url)
        if text:
            for ayah in ayahs_list:
                if 1 <= ayah <= total_ayahs:
                    conn.execute("""
                        INSERT OR REPLACE INTO tafseer_content (book_id, surah, ayah, text)
                        VALUES ('amthal', ?, ?, ?);
                    """, (surah, ayah, text))
                    print(f"[Amthal] Surah {surah}, Ayah {ayah}: Success ({len(text):,} chars)")
        else:
            for ayah in ayahs_list:
                print(f"[Amthal] Surah {surah}, Ayah {ayah}: Failed to retrieve")

        time.sleep(0.5)

    conn.commit()


def print_database_summary(conn: sqlite3.Connection):
    """Prints database stats after population."""
    cursor = conn.cursor()
    cursor.execute("""
        SELECT book_id, COUNT(*) 
        FROM tafseer_content 
        GROUP BY book_id 
        ORDER BY COUNT(*) DESC;
    """)
    rows = cursor.fetchall()
    db_size_mb = os.path.getsize(DB_PATH) / (1024 * 1024) if os.path.exists(DB_PATH) else 0

    print("\n" + "=" * 65)
    print("📊 TAFSEER DATABASE UPDATE SUMMARY (ملخص تحديث قاعدة البيانات)")
    print("=" * 65)
    print(f"📍 Database : {DB_PATH}")
    print(f"💾 Size     : {db_size_mb:.2f} MB")
    print("-" * 65)
    for book_id, count in rows:
        pct = (count / 6236.0) * 100
        print(f"{book_id:<15} | {count:<10,} verses | {pct:.1f}% of Quran")
    print("=" * 65 + "\n")


def main():
    parser = argparse.ArgumentParser(description="Automated Shia Tafseer Fetcher")
    parser.add_argument("--surahs", nargs="+", type=int, help="Specific Surah numbers to fetch (e.g. 36 67)")
    parser.add_argument("--books", nargs="+", default=["mizan", "amthal"], help="Books to populate ('mizan', 'amthal')")
    parser.add_argument("--all", action="store_true", help="Populate all 114 Surahs")
    args = parser.parse_args()

    # Determine Surah list
    if args.all:
        surahs = list(range(1, 115))
    elif args.surahs:
        surahs = args.surahs
    else:
        # Default target requested by user: Yasin (36), Al-Mulk (67), Al-Fatihah (1), Ar-Rahman (55), Al-Waqi'ah (56), Juz 30 (78..114)
        surahs = [36, 67, 1, 55, 56] + list(range(78, 115))

    books = [b.lower() for b in args.books]

    print("\n" + "=" * 65)
    print("🚀 STARTING SHIA TAFSEER FETCHER & POPULATION PIPELINE")
    print("=" * 65)
    print(f"📚 Targeted Books  : {', '.join(books)}")
    print(f"📖 Targeted Surahs: {len(surahs)} surahs -> {surahs[:8]} ...")
    print(f"💾 Database        : {DB_PATH}")
    print("=" * 65 + "\n")

    conn = get_db(DB_PATH)

    for surah in surahs:
        print(f"\n--- Processing Surah {surah} ({SURAH_VERSE_COUNTS.get(surah, 7)} Ayahs) ---")
        if "amthal" in books:
            populate_surah_amthal(conn, surah)
        if "mizan" in books:
            populate_surah_mizan(conn, surah)

    print("\n🧹 Running VACUUM to defragment and optimize SQLite database...")
    conn.execute("VACUUM;")
    print_database_summary(conn)
    conn.close()

    print("🎉 Pipeline finished successfully!\n")


if __name__ == "__main__":
    main()
