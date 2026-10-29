#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import os, sys, sqlite3
if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")

db_path = os.path.join(os.path.dirname(__file__), "packs", "amthal.db")
conn = sqlite3.connect(db_path)
c = conn.cursor()

# Find missing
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

c.execute("SELECT surah, ayah FROM tafseer;")
existing = set(c.fetchall())

missing = []
for s, cnt in SURAH_VERSE_COUNTS.items():
    for a in range(1, cnt + 1):
        if (s, a) not in existing:
            missing.append((s, a))

# Group missing into consecutive ranges per surah
ranges = []
cur_s = None
cur_start = None
cur_end = None
for s, a in missing:
    if cur_s != s or a != cur_end + 1:
        if cur_s is not None:
            ranges.append((cur_s, cur_start, cur_end))
        cur_s = s
        cur_start = a
        cur_end = a
    else:
        cur_end = a
if cur_s is not None:
    ranges.append((cur_s, cur_start, cur_end))

print(f"Total missing ranges: {len(ranges)}")
for s, st, en in ranges:
    # Check prev verse text and next verse text
    c.execute("SELECT ayah, text FROM tafseer WHERE surah = ? AND ayah = ?;", (s, st - 1))
    prev_row = c.fetchone()
    c.execute("SELECT ayah, text FROM tafseer WHERE surah = ? AND ayah = ?;", (s, en + 1))
    next_row = c.fetchone()
    print(f"\n--- Surah {s}: Missing ayahs {st} to {en} ---")
    if prev_row:
        print(f"  Prev Ayah {prev_row[0]}: length {len(prev_row[1])}, snippet: {prev_row[1][:80]}...")
    else:
        print("  Prev Ayah: None (start of surah)")
    if next_row:
        print(f"  Next Ayah {next_row[0]}: length {len(next_row[1])}, snippet: {next_row[1][:80]}...")
    else:
        print("  Next Ayah: None (end of surah)")

conn.close()
