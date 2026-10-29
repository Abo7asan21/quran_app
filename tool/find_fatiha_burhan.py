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

# Check where Surah Al-Fatihah begins
for page in [80, 90, 100, 105, 110, 115, 120, 125]:
    r = requests.get(f"https://ar.lib.eshia.ir/71664/1/{page}")
    soup = BeautifulSoup(r.content, "html.parser")
    td = soup.find("td", id="book-page-content")
    if td:
        txt = td.get_text()
        if "فاتحة" in txt or "الحمد" in txt or "سورة" in txt:
            print(f"Page {page}: {txt[:150]}...")
