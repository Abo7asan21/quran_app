#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

HTTP_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0"
}

def probe(book, surah, ayah):
    url = f"http://holyquran.net/tafseer/view.php?book={book}&ch={surah}&vr={ayah}"
    try:
        r = requests.get(url, headers=HTTP_HEADERS, timeout=10)
        print(f"[{book}] Surah {surah}, Ayah {ayah} -> Status: {r.status_code}, len={len(r.content)}")
        if r.status_code == 200:
            soup = BeautifulSoup(r.content, "html.parser")
            text_div = soup.find("div", class_=f"tafseer-text--{book}") or soup.find("div", class_="tafseer-text")
            if text_div:
                sample = text_div.get_text(strip=True)[:100]
                print(f"  Found text div! Sample: {sample}...")
            else:
                print("  No tafseer-text div found.")
    except Exception as e:
        print(f"[{book}] Error: {e}")

if __name__ == "__main__":
    for b in ["tebyan", "burhan", "mawahib", "bayan", "almizan", "majma"]:
        probe(b, 1, 1)
        probe(b, 2, 1)
