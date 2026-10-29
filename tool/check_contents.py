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

for cid in [9090, 9010]:
    url = f"https://hodaalquran.com/book/content/{cid}"
    r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
    soup = BeautifulSoup(r.content, "html.parser")
    print(f"Content {cid} title:", soup.title.string if soup.title else "")
    article = soup.find("article") or soup.find("div", class_="col pb-5 mb-lg-5")
    if article:
        print("Length:", len(article.get_text()))
        print("Sample:", article.get_text()[:200])
