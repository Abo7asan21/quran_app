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

r = requests.get("https://ar.lib.eshia.ir/71664/1/1")
soup = BeautifulSoup(r.content, "html.parser")
# Find links with fehrest or toc or index
for a in soup.find_all("a", href=True):
    if any(k in a["href"].lower() for k in ["toc", "index", "fehrest", "tree", "chapter", "list"]):
        print(a["href"], a.get_text(strip=True))
