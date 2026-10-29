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

for page in [1, 5, 20]:
    r = requests.get(f"https://ar.lib.eshia.ir/71664/1/{page}")
    soup = BeautifulSoup(r.content, "html.parser")
    td = soup.find("td", id="book-page-content")
    if td:
        print(f"Page {page} length: {len(td.get_text())}")
        print("Sample:", td.get_text(strip=True)[:200])
