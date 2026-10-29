#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os, re
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests

url = "https://ar.lib.eshia.ir/assets/main_lib/js/eShiaLibrary.js?41"
r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
text = r.text
print("JS length:", len(text))
matches = re.findall(r"(\/[a-zA-Z0-9_\/]+\.php|\/api\/[a-zA-Z0-9_\/]+|\$\.ajax\([^)]+\)|\$\.get\([^)]+\))", text)
for m in matches[:15]:
    print("Match:", m)
