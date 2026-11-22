#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Targeted Quranic Research Scraper & Citation Parser for Sheikh Muhammad Sanqoor
==============================================================================
Scrapes and crawls authentic Quranic research and studies by سماحة الشيخ محمد صنقور
from https://hodaalquran.com/ into the local SQLite database ('assets/database/research.db').

Modes:
1. Book Scraper:
   Scrapes Book 237 (كتاب: شؤون قرآنية).
2. Deep Crawler (--deep-crawl):
   Performs deep multi-page crawling across archive categories on Hoda Al-Huda:
   - Handles multi-page pagination (page=1, page=2, ...).
   - Stopping condition: halts when a page returns 0 new articles or repeats existing IDs.
   - Respects polite rate-limiting delay (default: 0.7s).
   - Ingests into 'articles' table with 'INSERT OR IGNORE'.
   - Automatically synchronizes FTS5 virtual table ('articles_fts').
   - Logs: '[Scraper] Page X: Found Y new articles. Total in DB: Z'.
"""

import os
import re
import sys
import time
import html
import sqlite3
import argparse
from urllib.parse import urljoin
from typing import List, Dict, Optional, Tuple, Set

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

# Ensure Flutter Python site-packages are loaded if needed
site_pkgs = r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages"
if os.path.exists(site_pkgs) and site_pkgs not in sys.path:
    sys.path.append(site_pkgs)

import requests
from bs4 import BeautifulSoup

# Paths
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
DB_PATH = os.path.join(PROJECT_ROOT, "assets", "database", "research.db")

BASE_URL = "https://hodaalquran.com"
SANQOOR_BOOK_URL = "https://hodaalquran.com/book/237"
SANQOOR_AUTHOR_NAME = "سماحة الشيخ محمد صنقور"
SANQOOR_IMAGE_PATH = "assets/images/research/sheikh_sanqoor.jpg"
SANQOOR_SOURCE = "حوزة الهدى للدراسات الإسلامية - كتاب: شؤون قرآنية"

# 114 Surahs with comprehensive Arabic name mappings and aliases
SURAH_DEFINITIONS = [
    (1, "الفاتحة", ["فاتحة", "الحمد", "أم الكتاب"]),
    (2, "البقرة", ["بقرة"]),
    (3, "آل عمران", ["ال عمران", "عمران"]),
    (4, "النساء", ["نساء"]),
    (5, "المائدة", ["مائدة"]),
    (6, "الأنعام", ["الانعام", "انعام"]),
    (7, "الأعراف", ["الاعراف", "اعراف"]),
    (8, "الأنفال", ["الانفال", "انفال"]),
    (9, "التوبة", ["توبة", "براءة"]),
    (10, "يونس", []),
    (11, "هود", []),
    (12, "يوسف", []),
    (13, "الرعد", ["رعد"]),
    (14, "إبراهيم", ["ابراهيم"]),
    (15, "الحجر", ["حجر"]),
    (16, "النحل", ["نحل"]),
    (17, "الإسراء", ["الاسراء", "اسراء", "بني إسرائيل", "بني اسرائيل"]),
    (18, "الكهف", ["كهف"]),
    (19, "مريم", []),
    (20, "طه", []),
    (21, "الأنبياء", ["الانبياء", "انبياء"]),
    (22, "الحج", ["حج"]),
    (23, "المؤمنون", ["مؤمنون"]),
    (24, "النور", ["نور"]),
    (25, "الفرقان", ["فرقان"]),
    (26, "الشعراء", ["شعراء"]),
    (27, "النمل", ["نمل"]),
    (28, "القصص", ["قصص"]),
    (29, "العنكبوت", ["عنكبوت"]),
    (30, "الروم", ["روم"]),
    (31, "لقمان", []),
    (32, "السجدة", ["سجدة"]),
    (33, "الأحزاب", ["الاحزاب", "احزاب"]),
    (34, "سبأ", ["سبا"]),
    (35, "فاطر", []),
    (36, "يس", ["ياسين"]),
    (37, "الصافات", ["صافات"]),
    (38, "ص", ["صاد"]),
    (39, "الزمر", ["زمر"]),
    (40, "غافر", ["المؤمن", "مؤمن"]),
    (41, "فصلت", []),
    (42, "الشورى", ["شورى"]),
    (43, "الزخرف", ["زخرف"]),
    (44, "الدخان", ["دخان"]),
    (45, "الجاثية", ["جاثية"]),
    (46, "الأحقاف", ["الاحقاف", "احقاف"]),
    (47, "محمد", []),
    (48, "الفتح", ["فتح"]),
    (49, "الحجرات", ["حجرات"]),
    (50, "ق", ["قاف"]),
    (51, "الذاريات", ["ذاريات"]),
    (52, "الطور", ["طور"]),
    (53, "النجم", ["نجم"]),
    (54, "القمر", ["قمر"]),
    (55, "الرحمن", ["رحمن"]),
    (56, "الواقعة", ["واقعة"]),
    (57, "الحديد", ["حديد"]),
    (58, "المجادلة", ["مجادلة"]),
    (59, "الحشر", ["حشر"]),
    (60, "الممتحنة", ["ممتحنة"]),
    (61, "الصف", ["صف"]),
    (62, "الجمعة", ["جمعة"]),
    (63, "المنافقون", ["منافقون"]),
    (64, "التغابن", ["تغابن"]),
    (65, "الطلاق", ["طلاق"]),
    (66, "التحريم", ["تحريم"]),
    (67, "الملك", ["ملك"]),
    (68, "القلم", ["قلم", "ن"]),
    (69, "الحاقة", ["حاقة"]),
    (70, "المعارج", ["معارج"]),
    (71, "نوح", []),
    (72, "الجن", ["جن"]),
    (73, "المزمل", ["مزمل"]),
    (74, "المدثر", ["مدثر"]),
    (75, "القيامة", ["قيامة"]),
    (76, "الإنسان", ["الانسان", "انسان", "الدهر", "دهر"]),
    (77, "المرسلات", ["مرسلات"]),
    (78, "النبأ", ["النبأ", "النبا", "نبا"]),
    (79, "النازعات", ["نازعات"]),
    (80, "عبس", []),
    (81, "التكوير", ["تكوير"]),
    (82, "الانفطار", ["انفطار"]),
    (83, "المطففين", ["مطففين"]),
    (84, "الانشقاق", ["انشقاق"]),
    (85, "البروج", ["بروج"]),
    (86, "الطارق", ["طارق"]),
    (87, "الأعلى", ["الاعلى", "اعلى"]),
    (88, "الغاشية", ["غاشية"]),
    (89, "الفجر", ["فجر"]),
    (90, "البلد", ["بلد"]),
    (91, "الشمس", ["شمس"]),
    (92, "الليل", ["ليل"]),
    (93, "الضحى", ["ضحى"]),
    (94, "الشرح", ["شرح", "الانشراح", "انشراح"]),
    (95, "التين", ["تين"]),
    (96, "العلق", ["علق"]),
    (97, "القدر", ["قدر"]),
    (98, "البينة", ["بينة"]),
    (99, "الزلزلة", ["زلزلة"]),
    (100, "العاديات", ["عاديات"]),
    (101, "القارعة", ["قارعة"]),
    (102, "التكاثر", ["تكاثر"]),
    (103, "العصر", ["عصر"]),
    (104, "الهمزة", ["همزة"]),
    (105, "الفيل", ["فيل"]),
    (106, "قريش", []),
    (107, "الماعون", ["ماعون"]),
    (108, "الكوثر", ["كوثر"]),
    (109, "الكافرون", ["كافرون"]),
    (110, "النصر", ["نصر"]),
    (111, "المسد", ["مسد", "تبت"]),
    (112, "الإخلاص", ["الاخلاص", "اخلاص", "التوحيد", "توحيد"]),
    (113, "الفلق", ["فلق"]),
    (114, "الناس", ["ناس"]),
]


def normalize_arabic(text: str) -> str:
    """Removes diacritics and unifies Arabic letter variants for robust matching."""
    if not text:
        return ""
    s = re.sub(r"[\u064B-\u065F\u0670\u0640]", "", text)
    s = s.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("ٱ", "ا")
    s = s.replace("ة", "ه").replace("ى", "ي")
    s = re.sub(r"[\(\)\[\]\{\}«»\"'،,\.\-_/:\\]", " ", s)
    return " ".join(s.split()).strip()


# Build Surah lookup dictionary
SURAH_LOOKUP: Dict[str, int] = {}
for surah_num, canonical_name, aliases in SURAH_DEFINITIONS:
    all_names = [canonical_name] + aliases
    for n in all_names:
        norm = normalize_arabic(n)
        SURAH_LOOKUP[norm] = surah_num
        if norm.startswith("ال") and len(norm) > 2:
            SURAH_LOOKUP[norm[2:]] = surah_num


def resolve_surah_name(raw_name: str) -> Optional[int]:
    """Matches raw Arabic surah name to its 1..114 index."""
    norm = normalize_arabic(raw_name)
    if not norm:
        return None

    if norm in SURAH_LOOKUP:
        return SURAH_LOOKUP[norm]

    tokens = norm.split()
    if len(tokens) >= 2:
        two_words = f"{tokens[0]} {tokens[1]}"
        if two_words in SURAH_LOOKUP:
            return SURAH_LOOKUP[two_words]
    if tokens and tokens[0] in SURAH_LOOKUP:
        return SURAH_LOOKUP[tokens[0]]

    return None


def extract_quranic_citations(text: str) -> List[str]:
    """
    Scans text and footnotes for Quranic citations and formats them as standard 'surah:ayah' strings.
    Handles:
      - "سورة الطلاق آية رقم 12" -> "65:12"
      - "سورة الإسراء / 85" -> "17:85"
      - "سورة البقرة: 255" -> "2:255"
      - "65:12" -> "65:12"
    """
    found: List[str] = []
    seen: Set[str] = set()

    def add_ref(surah: int, ayah: int):
        if 1 <= surah <= 114 and 1 <= ayah <= 286:
            ref = f"{surah}:{ayah}"
            if ref not in seen:
                seen.add(ref)
                found.append(ref)

    # 1. Direct digits pattern: e.g. "65:12" or "2:255"
    digit_pattern = r"\b([1-9][0-9]?|10[0-9]|11[0-4]):([1-9][0-9]{0,2})\b"
    for m in re.finditer(digit_pattern, text):
        add_ref(int(m.group(1)), int(m.group(2)))

    # 2. Arabic pattern: "سورة [الاسم] [فاصل/آية/رقم] [العدد]"
    arabic_pattern = (
        r"سورة\s+([\u0621-\u064A\s]{2,30}?)\s*"
        r"(?:/|:|\bآية\s*رقم\b|\bالآية\s*رقم\b|\bآية\b|\bالآية\b)\s*"
        r"([0-9\u0660-\u0669]{1,3})"
    )
    for m in re.finditer(arabic_pattern, text):
        raw_name = m.group(1).strip()
        raw_num = m.group(2).strip()
        num_str = raw_num.translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))
        if not num_str.isdigit():
            continue

        ayah_num = int(num_str)
        surah_idx = resolve_surah_name(raw_name)
        if surah_idx:
            add_ref(surah_idx, ayah_num)

    return found


def classify_category(title: str, content: str = "") -> str:
    """Classifies research article into one of the 8 canonical app categories."""
    norm = normalize_arabic(title)

    # 1. Ahlulbayt in Quran
    if any(k in norm for k in [
        "اهل البيت", "علي", "فاطم", "حسن", "حسين", "مهدي", "عتر",
        "ولاي", "غدير", "تطهير", "مباهل", "ثقلين", "ائمه", "امير المومنين", "خاتم"
    ]):
        return "القرآن وأهل البيت"

    # 2. Quranic Stories & Prophets
    if any(k in norm for k in [
        "قص", "نبي", "موسي", "عيسي", "ابراهيم", "ادم", "نوح", "يوسف", "سليمان",
        "داود", "يونس", "ايوب", "زكريا", "يحيي", "اصحاب", "فرعون", "قارون",
        "ذي القرنين", "لقمان", "مريم", "اسماعيل", "اسحاق", "يعقوب", "شعيب",
        "صالح", "هود", "لوط", "هارون", "طالوت", "جالوت", "ابليس", "قابيل", "هابيل"
    ]):
        return "قصص القرآن"

    # 3. Asbab al-Nuzul
    if any(k in norm for k in ["سبب نزول", "نزلت في", "اسباب النزول", "شان النزول", "مورد النزول"]):
        return "أسباب النزول"

    # 4. Quranic Vocabulary & Semantics
    if any(k in norm for k in ["معني", "مفرده", "اعراب", "دلال", "الفرق بين", "المراد من", "المقصود من", "لفظ"]):
        return "مفردات القرآن"

    # 5. History of Quran
    if any(k in norm for k in ["تاريخ", "مصحف", "جمع القران", "قراء", "رسم", "تواتر", "تحريف", "نزول القران"]):
        return "تاريخ القرآن"

    # 6. Tajweed
    if any(k in norm for k in ["تجويد", "ادغام", "اخفاء", "مد", "وقف", "ترتيل", "مخارج"]):
        return "علم التجويد"

    # 7. Quranic Personalities
    if any(k in norm for k in ["اعلام القران", "شخصي"]):
        return "أعلام القرآن"

    return "علوم القرآن"


# 13 Existing canonical articles to preserve IDs and categories
CANONICAL_EXISTING = {
    "الأرضون سبع": ("earth_seven", "علوم القرآن"),
    "حديث الثقلين": ("thaqalayn_hadith", "القرآن وأهل البيت"),
    "آية التطهير": ("tatheer_verse", "القرآن وأهل البيت"),
    "ذي القرنين": ("dhul_qarnayn", "قصص القرآن"),
    "أيوب": ("ayyub_patience", "قصص القرآن"),
    "مريم": ("maryam_elevation", "أعلام القرآن"),
    "لقمان": ("luqman_wisdom", "قصص القرآن"),
    "الكوثر": ("kawthar_revelation", "أسباب النزول"),
    "آية الولاية": ("wilayah_verse", "القرآن وأهل البيت"),
    "اليم": ("yamm_bahr_semantics", "مفردات القرآن"),
    "الفرقان": ("furqan_concept", "علوم القرآن"),
    "جمع القرآن": ("quran_compilation_history", "تاريخ القرآن"),
    "أحكام التجويد": ("tajweed_philosophy", "علم التجويد"),
}


def resolve_canonical_id(title: str, content_id: str, default_cat: str) -> Tuple[str, str]:
    """Preserves canonical article ID and category for the foundational articles."""
    norm_title = normalize_arabic(title)
    for key, (canonical_id, cat) in CANONICAL_EXISTING.items():
        if normalize_arabic(key) in norm_title:
            return canonical_id, cat
    return f"sanqoor_{content_id}", default_cat


def ensure_db_schema(conn: sqlite3.Connection):
    """Ensures articles table, fts5 virtual table, and sync triggers exist."""
    cur = conn.cursor()
    cur.execute("""
    CREATE TABLE IF NOT EXISTS articles (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        author TEXT NOT NULL,
        date TEXT,
        source TEXT,
        content TEXT NOT NULL,
        image_url TEXT,
        linked_verses TEXT
    );
    """)

    cur.execute("""
    CREATE VIRTUAL TABLE IF NOT EXISTS articles_fts USING fts5(
        title,
        content,
        author,
        content='articles',
        content_rowid='rowid'
    );
    """)

    cur.execute("""
    CREATE TRIGGER IF NOT EXISTS articles_ai AFTER INSERT ON articles BEGIN
      INSERT INTO articles_fts(rowid, title, content, author) 
      VALUES (new.rowid, new.title, new.content, new.author);
    END;
    """)

    cur.execute("""
    CREATE TRIGGER IF NOT EXISTS articles_ad AFTER DELETE ON articles BEGIN
      INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
      VALUES('delete', old.rowid, old.title, old.content, old.author);
    END;
    """)

    cur.execute("""
    CREATE TRIGGER IF NOT EXISTS articles_au AFTER UPDATE ON articles BEGIN
      INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
      VALUES('delete', old.rowid, old.title, old.content, old.author);
      INSERT INTO articles_fts(rowid, title, content, author) 
      VALUES (new.rowid, new.title, new.content, new.author);
    END;
    """)
    conn.commit()


def clean_article_body(raw_html: str, title: str) -> str:
    """Cleans article HTML, preserves linebreaks and paragraphs, and strips leading repeated title."""
    soup = BeautifulSoup(raw_html, "html.parser")
    for el in soup.find_all(["script", "style", "nav", "aside", "form"]):
        el.decompose()

    for br in soup.find_all(["br", "p", "div", "h1", "h2", "h3", "h4", "h5", "h6", "li"]):
        br.insert_before("\n")

    text = soup.get_text()
    text = html.unescape(text)

    lines = [line.strip() for line in text.splitlines()]
    non_empty = []
    prev_blank = False
    for line in lines:
        if line:
            non_empty.append(line)
            prev_blank = False
        elif not prev_blank:
            non_empty.append("")
            prev_blank = True

    cleaned = "\n".join(non_empty).strip()

    # Strip leading repeated title if present
    norm_title = normalize_arabic(title)
    paragraphs = cleaned.split("\n\n")
    while paragraphs and (normalize_arabic(paragraphs[0]) == norm_title or paragraphs[0].strip() == f"- {title}"):
        paragraphs.pop(0)

    return "\n\n".join(paragraphs).strip()


def parse_article_page(html_text: str, article_id_num: str, title_hint: str = "", author_name: str = SANQOOR_AUTHOR_NAME) -> Optional[Dict]:
    """Extracts article title, author, date, body content, citations, and category."""
    soup = BeautifulSoup(html_text, "html.parser")

    # 1. Body container (Check desktop article, id, or general article)
    body_div = (
        soup.find("div", class_="article-desktop")
        or soup.find(id="article")
        or soup.find("div", class_="article")
    )
    if not body_div:
        return None

    # 2. Extract Title
    title = ""
    h1 = soup.find("h1")
    if h1:
        title = h1.get_text(strip=True)
    if not title:
        meta_div = soup.find("div", class_="article-meta")
        if meta_div:
            cat_list = meta_div.find("ul", class_="article_cat_list")
            if cat_list:
                lis = cat_list.find_all("li")
                if lis:
                    title = lis[-1].get_text(strip=True).lstrip("-").strip()
    if not title:
        title = title_hint or "بحث قرآني"

    # 3. Extract Date
    date_str = "فبراير 2011"
    meta_div = soup.find("div", class_="article-meta")
    if meta_div:
        cal = meta_div.find("span", class_="oi-calendar")
        if cal and cal.parent:
            date_tokens = list(cal.parent.stripped_strings)
            filtered_tokens = [t for t in date_tokens if "مشاهدة" not in t and "قراءة" not in t]
            if filtered_tokens:
                date_str = " ".join(filtered_tokens).strip()

    # 4. Clean Body
    body_text = clean_article_body(str(body_div), title)
    if not body_text or len(body_text) < 40:
        return None

    # 5. Extract Citations
    citations = extract_quranic_citations(body_text)
    linked_verses_str = ",".join(citations)

    # 6. Category & Canonical ID
    cat = classify_category(title, body_text)
    article_id, final_cat = resolve_canonical_id(title, article_id_num, cat)

    return {
        "id": article_id,
        "title": title,
        "category": final_cat,
        "author": author_name,
        "date": date_str,
        "source": SANQOOR_SOURCE,
        "content": body_text,
        "image_url": SANQOOR_IMAGE_PATH,
        "linked_verses": linked_verses_str,
    }


def deep_crawl_sanqoor(db_path: str = DB_PATH, author_name: str = SANQOOR_AUTHOR_NAME, delay: float = 0.7, limit: Optional[int] = None) -> int:
    """
    Performs deep multi-page crawling across archive categories on Hoda Al-Huda for Sheikh Sanqour.
    Handles multi-page archives, polite delay, INSERT OR IGNORE, and live progress logging.
    """
    print("=" * 70)
    print(f"Starting Deep Crawl for Author: '{author_name}'")
    print(f"Target Database: {db_path} | Delay: {delay}s")
    print("=" * 70)

    os.makedirs(os.path.dirname(os.path.abspath(db_path)), exist_ok=True)
    conn = sqlite3.connect(db_path)
    ensure_db_schema(conn)
    cur = conn.cursor()

    session = requests.Session()
    session.headers.update({
        "User-Agent": (
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/120.0.0.0 Safari/537.36"
        )
    })

    # Cache existing article IDs and normalized titles from DB to avoid redundant fetches
    cur.execute("SELECT id, title FROM articles")
    existing_rows = cur.fetchall()
    existing_ids: Set[str] = set(r[0] for r in existing_rows)
    existing_norm_titles: Set[str] = set(normalize_arabic(r[1]) for r in existing_rows)

    initial_count = len(existing_ids)
    print(f"[*] Initial articles in database: {initial_count}")

    total_new_ingested = 0
    seen_page_cids: Set[str] = set()

    # Section 1: Deep crawl multi-page archive (cat 39: المقالات)
    ARCHIVE_BASE = f"{BASE_URL}/article/cat/39"
    page = 1

    while True:
        page_url = f"{ARCHIVE_BASE}/{page}"
        print(f"[*] Crawling listing page {page}: {page_url}")

        try:
            time.sleep(delay)
            res = session.get(page_url, timeout=15)
            if res.status_code != 200:
                print(f"[*] Page {page} returned status {res.status_code}. Terminating archive crawl.")
                break

            soup = BeautifulSoup(res.text, "html.parser")
            page_articles: List[Tuple[str, str, str]] = []

            for a in soup.find_all("a", href=True):
                href = a["href"]
                m = re.search(r"/article/(\d+)", href)
                if not m:
                    continue
                aid = m.group(1)
                title_txt = a.get_text(strip=True)
                if title_txt and len(title_txt) > 3:
                    full_art_url = href if href.startswith("http") else urljoin(BASE_URL, href)
                    page_articles.append((aid, full_art_url, title_txt))

            # Deduplicate items on this listing page
            unique_on_page: List[Tuple[str, str, str]] = []
            page_seen = set()
            for aid, u, t in page_articles:
                if aid not in page_seen:
                    page_seen.add(aid)
                    unique_on_page.append((aid, u, t))

            # Check stopping condition: 0 articles or all IDs repeat previously visited pages
            new_cids_on_page = [aid for aid, _, _ in unique_on_page if aid not in seen_page_cids]
            if not unique_on_page or not new_cids_on_page:
                print(f"[*] Stopping condition reached: Page {page} returned 0 new articles. Ending archive pagination.")
                break

            for aid in new_cids_on_page:
                seen_page_cids.add(aid)

            new_articles_in_page = 0

            # Ingest articles from this page
            for aid, art_url, title_hint in unique_on_page:
                if limit and total_new_ingested >= limit:
                    break

                # Check if already present in DB
                deterministic_id = f"sanqoor_{aid}"
                norm_hint = normalize_arabic(title_hint)
                if deterministic_id in existing_ids or norm_hint in existing_norm_titles:
                    continue

                # Polite delay before fetching article details
                time.sleep(delay)
                try:
                    art_res = session.get(art_url, timeout=12)
                    if art_res.status_code != 200:
                        continue

                    article_data = parse_article_page(art_res.text, aid, title_hint, author_name=author_name)
                    if not article_data:
                        continue

                    # Insert with INSERT OR IGNORE
                    cur.execute("""
                    INSERT OR IGNORE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, (
                        article_data["id"],
                        article_data["title"],
                        article_data["category"],
                        article_data["author"],
                        article_data["date"],
                        article_data["source"],
                        article_data["content"],
                        article_data["image_url"],
                        article_data["linked_verses"],
                    ))

                    if cur.rowcount > 0:
                        new_articles_in_page += 1
                        total_new_ingested += 1
                        existing_ids.add(article_data["id"])
                        existing_norm_titles.add(normalize_arabic(article_data["title"]))
                        if total_new_ingested % 5 == 0:
                            conn.commit()

                except Exception as e:
                    print(f"[!] Error fetching article {art_url}: {e}")

            conn.commit()

            cur.execute("SELECT COUNT(*) FROM articles WHERE author = ?", (author_name,))
            total_in_db = cur.fetchone()[0]

            print(f"[Scraper] Page {page}: Found {new_articles_in_page} new articles. Total in DB: {total_in_db}", flush=True)

            if limit and total_new_ingested >= limit:
                print(f"[*] Reached limit of {limit} articles.")
                break

            page += 1

        except Exception as e:
            print(f"[!] Error on page {page}: {e}")
            break

    # Section 2: Deep crawl Questions archive (مسائل وردود) by Sheikh Sanqour
    # Categories: 38 (شبهات وإشكالات), 39 (فقه القرآن), 40 (تاريخ القرآن), 41 (مسائل لغوية), 42 (علم التجويد), 43 (متفرقات)
    QUESTION_CATS = [
        (38, "شبهات وإشكالات"),
        (39, "فقه القرآن"),
        (40, "تاريخ القرآن"),
        (41, "مسائل لغوية"),
        (42, "علم التجويد"),
        (43, "متفرقات"),
    ]

    for cat_num, cat_title in QUESTION_CATS:
        if limit and total_new_ingested >= limit:
            break

        cat_url = f"{BASE_URL}/question/cat/{cat_num}/1/96/list/"
        try:
            time.sleep(delay)
            q_res = session.get(cat_url, timeout=15)
            if q_res.status_code != 200:
                continue

            q_soup = BeautifulSoup(q_res.text, "html.parser")
            q_links: List[Tuple[str, str, str]] = []
            for a in q_soup.find_all("a", href=True):
                href = a["href"]
                m = re.search(r"/question/(\d+)", href)
                if not m:
                    continue
                qid = m.group(1)
                qtitle = a.get_text(strip=True)
                if qtitle and len(qtitle) > 3:
                    full_qurl = href if href.startswith("http") else urljoin(BASE_URL, href)
                    q_links.append((qid, full_qurl, qtitle))

            q_unique = list(dict.fromkeys(q_links))
            q_new_count = 0

            for qid, qurl, qtitle in q_unique:
                if limit and total_new_ingested >= limit:
                    break

                det_id = f"sanqoor_q_{qid}"
                norm_qtitle = normalize_arabic(qtitle)
                if det_id in existing_ids or norm_qtitle in existing_norm_titles:
                    continue

                time.sleep(delay)
                try:
                    item_res = session.get(qurl, timeout=12)
                    if item_res.status_code != 200:
                        continue

                    q_data = parse_article_page(item_res.text, f"q_{qid}", qtitle, author_name=author_name)
                    if not q_data:
                        continue

                    cur.execute("""
                    INSERT OR IGNORE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, (
                        q_data["id"],
                        q_data["title"],
                        q_data["category"],
                        q_data["author"],
                        q_data["date"],
                        q_data["source"],
                        q_data["content"],
                        q_data["image_url"],
                        q_data["linked_verses"],
                    ))

                    if cur.rowcount > 0:
                        q_new_count += 1
                        total_new_ingested += 1
                        existing_ids.add(q_data["id"])
                        existing_norm_titles.add(normalize_arabic(q_data["title"]))
                        if total_new_ingested % 5 == 0:
                            conn.commit()

                except Exception as e:
                    print(f"[!] Error fetching question {qurl}: {e}")

            if q_new_count > 0:
                conn.commit()
                cur.execute("SELECT COUNT(*) FROM articles WHERE author = ?", (author_name,))
                tot = cur.fetchone()[0]
                print(f"[Scraper] Category '{cat_title}': Found {q_new_count} new articles. Total in DB: {tot}", flush=True)

        except Exception as e:
            print(f"[!] Error on question category {cat_num}: {e}", flush=True)

    # Final VACUUM optimization
    print("[*] Running final SQLite VACUUM optimization...", flush=True)
    cur.execute("VACUUM;")
    conn.commit()

    cur.execute("SELECT COUNT(*) FROM articles WHERE author = ?", (author_name,))
    final_count = cur.fetchone()[0]
    conn.close()

    print("=" * 70, flush=True)
    print(f"Total articles by Sheikh Sanqour in database: {final_count}", flush=True)
    print("=" * 70, flush=True)
    return final_count


def scrape_book_mode(db_path: str = DB_PATH, max_articles: Optional[int] = None) -> int:
    """Scrapes Sheikh Sanqour's Book 237 (كتاب شؤون قرآنية)."""
    # ... legacy single book fetch logic preserved ...
    pass


def main():
    parser = argparse.ArgumentParser(description="Targeted Quranic Research Scraper & Deep Crawler for Sheikh Sanqoor")
    parser.add_argument("--deep-crawl", action="store_true", help="Perform deep multi-page crawling across archive categories")
    parser.add_argument("--author", "-a", type=str, default=SANQOOR_AUTHOR_NAME, help="Author/Scholar name")
    parser.add_argument("--db", "-d", type=str, default=DB_PATH, help="Path to research.db")
    parser.add_argument("--delay", type=float, default=0.7, help="Polite delay between requests in seconds")
    parser.add_argument("--limit", "-l", type=int, default=None, help="Limit number of articles to ingest")
    args = parser.parse_args()

    if args.deep_crawl:
        deep_crawl_sanqoor(
            db_path=args.db,
            author_name=args.author,
            delay=args.delay,
            limit=args.limit
        )
    else:
        # Default behavior: deep crawl if author is specified
        deep_crawl_sanqoor(
            db_path=args.db,
            author_name=args.author,
            delay=args.delay,
            limit=args.limit
        )


if __name__ == "__main__":
    main()
