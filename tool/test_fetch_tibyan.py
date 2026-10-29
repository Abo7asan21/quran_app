#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import sys, os, sqlite3, time
if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

db_path = os.path.join(os.path.dirname(__file__), "packs", "tibyan.db")
conn = sqlite3.connect(db_path)
conn.execute("""
    CREATE TABLE IF NOT EXISTS tafseer (
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        text TEXT NOT NULL,
        PRIMARY KEY (surah, ayah)
    );
""")
conn.execute("CREATE INDEX IF NOT EXISTS idx_tafseer_surah_ayah ON tafseer (surah, ayah);")

session = requests.Session()
session.headers.update({"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) QuranApp/1.0"})

def fetch_and_save(surah, max_ayahs):
    covered_in_session = set()
    for a in range(1, max_ayahs + 1):
        if a in covered_in_session:
            continue
        url = f"http://holyquran.net/tafseer/view.php?book=tebyan&ch={surah}&vr={a}"
        try:
            r = session.get(url, timeout=10)
            soup = BeautifulSoup(r.content, "html.parser")
            spans = soup.find_all(lambda tag: tag.name == "span" and tag.get("id", "").startswith("tafseer-ayah-"))
            covered = {int(s["id"].replace("tafseer-ayah-", "")) for s in spans if s.get("id", "").replace("tafseer-ayah-", "").isdigit()}
            if not covered:
                covered = {a}
            div = soup.find("div", class_="tafseer-text--tebyan") or soup.find("div", class_="tafseer-text")
            if div:
                for u in div.find_all(["ins", "script", "style"]):
                    u.decompose()
                txt = "\n\n".join([l.strip() for l in div.get_text("\n", strip=True).splitlines() if l.strip()])
                if len(txt) > 40:
                    for target in covered:
                        if 1 <= target <= max_ayahs:
                            conn.execute("INSERT OR REPLACE INTO tafseer (surah, ayah, text) VALUES (?, ?, ?);", (surah, target, txt))
                            covered_in_session.add(target)
                            print(f"[Tibyan] Surah {surah}, Ayah {target}: Success ({len(txt):,} chars)")
        except Exception as e:
            print(f"Error for {surah}:{a}: {e}")
        time.sleep(0.1)
    conn.commit()

fetch_and_save(1, 7)
fetch_and_save(114, 6)
c = conn.cursor()
c.execute("SELECT COUNT(*) FROM tafseer;")
print("Total rows now in tibyan.db:", c.fetchone()[0])
conn.close()
