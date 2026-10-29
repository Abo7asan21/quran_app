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

url = "https://hodaalquran.com/search?q=%D8%A7%D9%84%D8%A8%D8%B1%D9%87%D8%A7%D9%86"
r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
soup = BeautifulSoup(r.content, "html.parser")
print("Search results for البرهان:")
for a in soup.find_all("a", href=True):
    t = a.get_text(strip=True)
    if "البرهان" in t or "/book/" in a["href"]:
        print(f"  {t} -> {a['href']}")
