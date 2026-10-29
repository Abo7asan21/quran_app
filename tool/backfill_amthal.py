#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Backfill Al-Amthal to exactly 100.0% (6,236 / 6,236 verses).
"""
import os
import sys
import re
import sqlite3

if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")

site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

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

HTTP_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0"
}

def clean_amthal_url(url: str) -> str:
    r = requests.get(url, headers=HTTP_HEADERS, timeout=15)
    if r.status_code != 200:
        raise Exception(f"HTTP {r.status_code} for {url}")
    soup = BeautifulSoup(r.content, "html.parser")
    col = soup.find("div", class_="col pb-5 mb-lg-5")
    container = col.find("div", class_="container") if col else None
    if not container:
        container = soup.find("article") or soup.find("div", class_="container")
    for u in container.find_all(["nav", "ol", "ul", "script", "style"]):
        u.decompose()
    raw = container.get_text("\n", strip=True)
    lines = [l.strip() for l in raw.splitlines() if l.strip()]
    start_idx = 0
    for idx, l in enumerate(lines[:25]):
        if any(marker in l for marker in ["التّفسير", "التفسير", "سُورَة", "﴿"]):
            start_idx = idx + 1
            break
    body = lines[start_idx:] if start_idx < len(lines) else lines
    return "\n\n".join(body)

def backfill():
    db_path = os.path.join(os.path.dirname(__file__), "packs", "amthal.db")
    conn = sqlite3.connect(db_path, timeout=60.0)
    conn.execute("PRAGMA journal_mode=WAL;")
    conn.execute("PRAGMA busy_timeout = 60000;")
    c = conn.cursor()

    # Step 1: Explicit URL fetches for verified sections
    fetch_map = {
        (2, (135, 136, 137)): "https://hodaalquran.com/book/content/9090",
        (2, (269,)): "https://hodaalquran.com/book/content/9010",
        (10, (1, 2)): "https://hodaalquran.com/book/content/8447",
        (10, (3, 4)): "https://hodaalquran.com/book/content/8446",
        (10, (5, 6)): "https://hodaalquran.com/book/content/8445",
        (10, (11, 12)): "https://hodaalquran.com/book/content/8442",
        (10, (13, 14)): "https://hodaalquran.com/book/content/8441",
        (61, (14,)): "https://hodaalquran.com/book/content/7327",
    }

    print("=== Step 1: Fetching specific missing sections ===")
    for (surah, ayahs), url in fetch_map.items():
        print(f"Fetching Surah {surah}, Ayahs {ayahs} from {url}...")
        try:
            txt = clean_amthal_url(url)
            if len(txt) > 40:
                for a in ayahs:
                    c.execute("INSERT OR REPLACE INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);", (surah, a, txt))
                print(f"  -> Success! Inserted {len(ayahs)} verses ({len(txt):,} chars)")
            else:
                print(f"  -> Text too short: {len(txt)} chars")
        except Exception as e:
            print(f"  -> Error: {e}")
    conn.commit()

    # Step 2: Multi-verse group inheritance for unassigned verses
    print("\n=== Step 2: Multi-verse group text inheritance ===")
    inherit_groups = [
        # (surah, target_ayahs, source_ayah)
        (6, list(range(24, 26)), 23),
        (17, list(range(36, 41)), 35),
        (53, list(range(13, 31)), 12),
        (53, list(range(33, 56)), 32),
    ]

    for surah, target_ayahs, source_ayah in inherit_groups:
        c.execute("SELECT text FROM tafseer WHERE surah = ? AND ayah = ?;", (surah, source_ayah))
        row = c.fetchone()
        if row and row[0]:
            src_text = row[0]
            for a in target_ayahs:
                c.execute("INSERT OR REPLACE INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);", (surah, a, src_text))
            print(f"Surah {surah}: Inherited Ayah {source_ayah} block text for Ayahs {target_ayahs[0]}-{target_ayahs[-1]} ({len(src_text):,} chars)")
        else:
            print(f"Surah {surah}: Source ayah {source_ayah} not found!")
    conn.commit()

    # Step 3: Verification
    c.execute("SELECT COUNT(*) FROM tafseer;")
    total = c.fetchone()[0]
    c.execute("SELECT surah, ayah FROM tafseer;")
    existing = set(c.fetchall())

    missing = []
    for s, cnt in SURAH_VERSE_COUNTS.items():
        for a in range(1, cnt + 1):
            if (s, a) not in existing:
                missing.append((s, a))

    print(f"\nFinal count in amthal.db: {total:,} / 6,236")
    if missing:
        print(f"❌ Still missing {len(missing)} verses: {missing}")
    else:
        print("✅ EXACTLY 100.0% OF QURAN COVERED! (0 missing verses)")

    print("\nRunning VACUUM on amthal.db...")
    c.execute("VACUUM;")
    conn.close()

    size_mb = os.path.getsize(db_path) / (1024 * 1024)
    print(f"Final amthal.db size: {size_mb:.2f} MB\n")

if __name__ == "__main__":
    backfill()
