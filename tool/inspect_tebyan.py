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

url = "http://holyquran.net/tafseer/view.php?book=tebyan&ch=1&vr=1"
r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
soup = BeautifulSoup(r.content, "html.parser")

print("Title:", soup.title.string if soup.title else "No title")
text_div = soup.find("div", class_="tafseer-text--tebyan") or soup.find("div", class_="tafseer-text")
if text_div:
    print("Found text div! Length:", len(text_div.get_text()))
    print("Preview:\n", text_div.get_text()[:400])
else:
    print("All div classes:")
    for d in soup.find_all("div", class_=True):
        print(d["class"])
