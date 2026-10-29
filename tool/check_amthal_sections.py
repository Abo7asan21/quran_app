#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os
if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup
import re

AMTHAL_SURAH_BASE_ID = 4328

def check_surah(surah):
    surah_content_id = AMTHAL_SURAH_BASE_ID + (surah - 1)
    url = f"https://hodaalquran.com/book/content/{surah_content_id}"
    print(f"\nChecking Surah {surah} index: {url}")
    try:
        r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
        soup = BeautifulSoup(r.content, "html.parser")
        for a in soup.find_all("a", href=True):
            href = a["href"]
            if "/book/content/" not in href or href.endswith(str(surah_content_id)):
                continue
            text = a.get_text(strip=True)
            if any(w in text for w in ["الآية", "الآيات", "الآيتان"]):
                print(f"  {text} -> {href}")
    except Exception as e:
        print("Error:", e)

if __name__ == "__main__":
    for s in [10, 53, 61]:
        check_surah(s)
