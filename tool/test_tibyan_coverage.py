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

def test_tibyan(surah, ayah):
    url = f"http://holyquran.net/tafseer/view.php?book=tebyan&ch={surah}&vr={ayah}"
    r = requests.get(url, headers={"User-Agent": "Mozilla/5.0"}, timeout=10)
    soup = BeautifulSoup(r.content, "html.parser")
    ayah_spans = soup.find_all(lambda tag: tag.name == "span" and tag.get("id", "").startswith("tafseer-ayah-"))
    covered = []
    for s in ayah_spans:
        try:
            covered.append(int(s["id"].replace("tafseer-ayah-", "")))
        except:
            pass
    text_div = soup.find("div", class_="tafseer-text--tebyan") or soup.find("div", class_="tafseer-text")
    txt_len = len(text_div.get_text()) if text_div else 0
    print(f"Surah {surah}, Ayah {ayah} -> Spans: {covered}, Text length: {txt_len}")

if __name__ == "__main__":
    test_tibyan(1, 1)
    test_tibyan(1, 6)
    test_tibyan(36, 1)
    test_tibyan(114, 1)
