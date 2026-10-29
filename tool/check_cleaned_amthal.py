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

def clean_text(url):
    r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
    soup = BeautifulSoup(r.content, "html.parser")
    col = soup.find("div", class_="col pb-5 mb-lg-5")
    container = col.find("div", class_="container") if col else None
    if not container:
        container = soup.find("article") or soup.find("div", class_="container")
    for u in container.find_all(["nav", "ol", "ul", "script", "style"]):
        u.decompose()
    return container.get_text("\n", strip=True)

print("=== 9090 (2:135-137) ===")
t9090 = clean_text("https://hodaalquran.com/book/content/9090")
print(t9090[:300])

print("\n=== 9010 (2:268-269) ===")
t9010 = clean_text("https://hodaalquran.com/book/content/9010")
print(t9010[:300])
