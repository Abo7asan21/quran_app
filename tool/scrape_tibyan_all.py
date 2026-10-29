#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Al-Tibyan Full Quran Scraper & Pack Generator (تفسير التبيان للشيخ الطوسي)
========================================================================
Scrapes authentic commentary for all 114 Surahs from holyquran.net
and generates the standalone, optimized pack at 'tool/packs/tibyan.db'.
"""

import sys
import os
import time
import sqlite3

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

# Ensure Flutter Python site-packages are available
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

DB_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "packs", "tibyan.db")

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

def clean_commentary_text(div):
    """Strips ads, scripts, and normalizes paragraphs."""
    for unwanted in div.find_all(["ins", "script", "style"]):
        unwanted.decompose()
    lines = [l.strip() for l in div.get_text("\n", strip=True).splitlines() if l.strip()]
    return "\n\n".join(lines)

def run_tibyan_scraper():
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    conn = sqlite3.connect(DB_PATH, timeout=60.0)
    conn.execute("PRAGMA journal_mode=WAL;")
    conn.execute("PRAGMA busy_timeout = 60000;")
    conn.execute("""
        CREATE TABLE IF NOT EXISTS tafseer (
            surah INTEGER NOT NULL,
            ayah INTEGER NOT NULL,
            text TEXT NOT NULL,
            PRIMARY KEY (surah, ayah)
        );
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_tafseer_surah_ayah ON tafseer (surah, ayah);")
    conn.commit()

    session = requests.Session()
    session.headers.update({
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0 (Educational/Spiritual; +https://github.com)"
    })

    print("=" * 65)
    print("📖 AL-TIBYAN (الشيخ الطوسي) FULL QURAN SCRAPER & PACK GENERATOR")
    print("=" * 65)

    total_all_verses = sum(SURAH_VERSE_COUNTS.values())
    cur = conn.cursor()
    cur.execute("SELECT COUNT(*) FROM tafseer;")
    initial_count = cur.fetchone()[0]
    cur.close()
    print(f"📊 Initial state: {initial_count:,} / {total_all_verses:,} verses populated in tibyan.db\n")

    t_start = time.time()

    for surah in range(1, 115):
        max_ayahs = SURAH_VERSE_COUNTS[surah]
        
        # Check how many are already saved for this surah
        c = conn.cursor()
        c.execute("SELECT ayah FROM tafseer WHERE surah = ?;", (surah,))
        existing_ayahs = {r[0] for r in c.fetchall()}
        c.close()

        if len(existing_ayahs) == max_ayahs:
            print(f"  [Tibyan] Surah {surah:>3} ({max_ayahs:>3} ayahs): Already 100% complete (Skipped)")
            continue

        a = 1
        surah_t0 = time.time()
        new_inserted = 0

        while a <= max_ayahs:
            if a in existing_ayahs:
                a += 1
                continue

            url = f"http://holyquran.net/tafseer/view.php?book=tebyan&ch={surah}&vr={a}"
            retries = 3
            success = False

            while retries > 0 and not success:
                try:
                    r = session.get(url, timeout=12)
                    if r.status_code != 200:
                        retries -= 1
                        time.sleep(0.5)
                        continue

                    soup = BeautifulSoup(r.content, "html.parser")
                    spans = soup.find_all(lambda tag: tag.name == "span" and tag.get("id", "").startswith("tafseer-ayah-"))
                    covered = {int(s["id"].replace("tafseer-ayah-", "")) for s in spans if s.get("id", "").replace("tafseer-ayah-", "").isdigit()}
                    if not covered:
                        covered = {a}

                    div = soup.find("div", class_="tafseer-text--tebyan") or soup.find("div", class_="tafseer-text")
                    if div:
                        txt = clean_commentary_text(div)
                        if len(txt) > 20:
                            for target in covered:
                                if 1 <= target <= max_ayahs:
                                    conn.execute(
                                        "INSERT OR REPLACE INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);",
                                        (surah, target, txt)
                                    )
                                    existing_ayahs.add(target)
                                    new_inserted += 1
                            a = max(covered) + 1
                            success = True
                            break

                    # If no div found
                    a += 1
                    success = True
                    break

                except Exception as e:
                    retries -= 1
                    time.sleep(1.0)

            if not success:
                a += 1

            time.sleep(0.04)

        conn.commit()
        c = conn.cursor()
        c.execute("SELECT COUNT(*) FROM tafseer WHERE surah = ?;", (surah,))
        current_surah_cnt = c.fetchone()[0]
        c.close()
        print(f"  [Tibyan] Surah {surah:>3} ({max_ayahs:>3} ayahs): {current_surah_cnt:>3}/{max_ayahs:>3} populated (+{new_inserted} new, took {time.time()-surah_t0:.1f}s)")

    # Vacuum and close
    print("\n🧹 Vacuuming tibyan.db...")
    conn.execute("VACUUM;")
    c = conn.cursor()
    c.execute("SELECT COUNT(*) FROM tafseer;")
    final_count = c.fetchone()[0]
    c.close()
    conn.close()

    size_mb = os.path.getsize(DB_PATH) / (1024 * 1024)
    print("=" * 65)
    print(f"🎉 AL-TIBYAN SCRAPING COMPLETE: {final_count:,} / {total_all_verses:,} verses ({size_mb:.2f} MB)")
    print(f"⏱️ Total duration: {time.time()-t_start:.1f}s")
    print("=" * 65)

if __name__ == "__main__":
    run_tibyan_scraper()
