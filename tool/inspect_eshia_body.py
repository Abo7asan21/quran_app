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

url = "https://ar.lib.eshia.ir/71664/1/2"
r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
soup = BeautifulSoup(r.content, "html.parser")
body = soup.find("div", class_="booktext") or soup.find("div", id="booktext") or soup.find("div", id="mainContent") or soup.find("div", class_="mainContent")
if not body:
    # search for largest text block
    divs = soup.find_all("div")
    divs.sort(key=lambda d: len(d.get_text()), reverse=True)
    body = divs[0] if divs else None

if body:
    print("Found container with class/id:", body.get("class"), body.get("id"))
    print("Length:", len(body.get_text()))
    print("Text snippet:\n", body.get_text(strip=True)[:500])
