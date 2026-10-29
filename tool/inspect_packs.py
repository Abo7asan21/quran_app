#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import os
import sys
import sqlite3

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

PACKS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "packs")

BOOK_TITLES = {
    "amthal.db": "الأمثل في تفسير كتاب الله (الشيخ ناصر مكارم الشيرازي)",
    "bayan.db": "البيان في تفسير القرآن (السيد أبو القاسم الخوئي)",
    "burhan.db": "البرهان في تفسير القرآن (السيد هاشم البحراني)",
    "majma.db": "مجمع البيان في تفسير القرآن (الشيخ الطبرسي)",
    "mawahib.db": "مواهب الرحمن (السيد عبد الأعلى السبزواري)",
    "mizan.db": "الميزان في تفسير القرآن (العلامة محمد حسين الطباطبائي)",
    "muyassar.db": "التفسير الميسر (مجمع الملك فهد)",
    "tibyan.db": "التبيان في تفسير القرآن (الشيخ محمد بن الحسن الطوسي)",
}

def inspect():
    header = f"{'File Name':<14} | {'Book Title':<55} | {'Verse Count':<12} | {'File Size (MB)':<14}"
    print("\n" + "=" * len(header))
    print("📦 STANDALONE TAFSEER PACKS SUMMARY REPORT (ملخص حزم التفاسير)")
    print("=" * len(header))
    print(header)
    print("-" * len(header))

    total_verses = 0
    total_mb = 0.0

    for fname in sorted(os.listdir(PACKS_DIR)):
        if not fname.endswith(".db"):
            continue
        fpath = os.path.join(PACKS_DIR, fname)
        size_mb = os.path.getsize(fpath) / (1024 * 1024)
        total_mb += size_mb
        title = BOOK_TITLES.get(fname, fname)

        try:
            conn = sqlite3.connect(fpath)
            c = conn.cursor()
            c.execute("SELECT name FROM sqlite_master WHERE type='table';")
            tables = [r[0] for r in c.fetchall()]
            tbl = 'tafseer' if 'tafseer' in tables else ('tafseer_content' if 'tafseer_content' in tables else None)
            if tbl:
                c.execute(f"SELECT COUNT(*) FROM {tbl};")
                count = c.fetchone()[0]
                total_verses += count
            else:
                count = 0
            conn.close()
            print(f"{fname:<14} | {title:<55} | {count:>10,}   | {size_mb:>10.2f} MB")
        except Exception as e:
            print(f"{fname:<14} | {title:<55} | ERROR: {e}")

    print("-" * len(header))
    print(f"{'TOTAL':<14} | {'All Packs':<55} | {total_verses:>10,}   | {total_mb:>10.2f} MB")
    print("=" * len(header) + "\n")

if __name__ == "__main__":
    inspect()
