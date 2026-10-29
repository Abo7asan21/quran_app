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

surahs_to_test = [1, 2, 10, 20, 36, 55, 67, 78, 90, 100, 110, 114]
for s in surahs_to_test:
    url = f"http://holyquran.net/tafseer/view.php?book=tebyan&ch={s}&vr=1"
    try:
        r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
        soup = BeautifulSoup(r.content, "html.parser")
        div = soup.find("div", class_="tafseer-text--tebyan") or soup.find("div", class_="tafseer-text")
        l = len(div.get_text()) if div else 0
        title = soup.title.string.strip() if soup.title else ""
        print(f"Surah {s:<3} -> Status {r.status_code}, Length: {l:<6} | Title: {title}")
    except Exception as e:
        print(f"Surah {s:<3} -> Error: {e}")
