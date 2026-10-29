#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

url = "https://ar.lib.eshia.ir/71664/1/2"
r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
soup = BeautifulSoup(r.content, "html.parser")
for s in soup.find_all("script"):
    if s.get("src"):
        print("Src:", s["src"])
