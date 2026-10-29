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

urls = [
    "https://ar.lib.eshia.ir/71664/1/1",
    "https://lib.eshia.ir/13510/1/1",
]

for url in urls:
    try:
        r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
        print(f"URL: {url} -> Status: {r.status_code}")
        soup = BeautifulSoup(r.content, "html.parser")
        print("  Title:", soup.title.string if soup.title else "")
        # Find main content div
        content = soup.find("div", id="content") or soup.find("div", class_="booktext") or soup.find("article")
        if content:
            print("  Content len:", len(content.get_text()))
            print("  Sample:", content.get_text()[:200])
        else:
            print("  Divs:", [d.get("id") or d.get("class") for d in soup.find_all("div")[:5]])
    except Exception as e:
        print("Error:", e)
