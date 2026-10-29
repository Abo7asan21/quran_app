#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os, re
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests

r = requests.get("https://ar.lib.eshia.ir/assets/main_lib/js/eShiaLibrary.js?41")
for line in r.text.splitlines():
    if "url:" in line or "$.get" in line or "$.post" in line or "fetch(" in line or "ajax(" in line:
        print(line.strip())
