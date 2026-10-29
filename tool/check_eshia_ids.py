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
# find all tags with id
for tag in soup.find_all(True, id=True):
    print(tag.name, tag["id"])
