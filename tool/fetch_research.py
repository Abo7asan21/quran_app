#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Targeted Quranic Research Scraper & Citation Parser for Sheikh Muhammad Sanqoor
==============================================================================
Scrapes authentic Quranic research and studies by سماحة الشيخ محمد صنقور from:
https://hodaalquran.com/book/237 (كتاب: شؤون قرآنية)

Features:
1. Targeted Scraping:
   - Fetches the table of contents index for book 237.
   - Parses each article: Title, Content body, Date, Category, and Author.
2. Robust Quranic Citation Parser:
   - Identifies citations across text & footnotes:
     * "سورة [Name] آية رقم [Num]"
     * "سورة [Name] / [Num]"
     * "[Surah Number]:[Ayah Number]"
   - Normalizes Arabic surah names into standard 'surah:ayah' comma-separated list.
3. Batch Processing & Safety:
   - Uses INSERT OR REPLACE (preserving canonical IDs for existing 13 articles).
   - Commits every 5 articles.
   - Executes VACUUM on finish.
4. Summary Report:
   - Outputs: "Successfully populated [X] articles by Sheikh Sanqour."
"""

import os
import re
import sys
import time
import html
import sqlite3
import argparse
from typing import List, Dict, Optional, Tuple, Set
from concurrent.futures import ThreadPoolExecutor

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
    # Strip tashkeel and tatweel
    s = re.sub(r"[\u064B-\u065F\u0670\u0640]", "", text)
    # Normalize alef variants
    s = s.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("ٱ", "ا")
    # Normalize teh marbuta and alef maksura
    s = s.replace("ة", "ه").replace("ى", "ي")
    # Remove extra spaces and punctuation
    s = re.sub(r"[\(\)\[\]\{\}«»\"'،,\.\-_/:\\]", " ", s)
    return " ".join(s.split()).strip()


# Build Surah lookup dictionary
SURAH_LOOKUP: Dict[str, int] = {}
for surah_num, canonical_name, aliases in SURAH_DEFINITIONS:
    all_names = [canonical_name] + aliases
    for n in all_names:
        norm = normalize_arabic(n)
        SURAH_LOOKUP[norm] = surah_num
        # Also map without 'ال' if it starts with it
        if norm.startswith("ال") and len(norm) > 2:
            SURAH_LOOKUP[norm[2:]] = surah_num


def resolve_surah_name(raw_name: str) -> Optional[int]:
    """Matches raw Arabic surah name to its 1..114 index."""
    norm = normalize_arabic(raw_name)
    if not norm:
        return None

    # 1. Exact match
    if norm in SURAH_LOOKUP:
        return SURAH_LOOKUP[norm]

    # 2. Match with first word or two words (e.g. "ال عمران", "بني اسرائيل")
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
    # Handles Arabic and Eastern Arabic digits
    arabic_pattern = (
        r"سورة\s+([\u0621-\u064A\s]{2,30}?)\s*"
        r"(?:/|:|\bآية\s*رقم\b|\bالآية\s*رقم\b|\bآية\b|\bالآية\b)\s*"
        r"([0-9\u0660-\u0669]{1,3})"
    )
    for m in re.finditer(arabic_pattern, text):
        raw_name = m.group(1).strip()
        raw_num = m.group(2).strip()

        # Convert Eastern-Arabic numerals to standard digits
        num_str = raw_num.translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))
        if not num_str.isdigit():
            continue

        ayah_num = int(num_str)
        surah_idx = resolve_surah_name(raw_name)
        if surah_idx:
            add_ref(surah_idx, ayah_num)

    return found


# Mapping of book chapters to app categories
CHAPTER_CATEGORY_MAP = {
    "الفصل الأول": "علوم القرآن",
    "الفصل الثاني": "قصص القرآن",
    "الفصل الثالث": "القرآن وأهل البيت",
    "الفصل الرابع": "علوم القرآن",
    "الفصل الخامس": "علوم القرآن",
    "الفصل السادس": "تاريخ القرآن",
    "الفصل السابع": "مفردات القرآن",
    "الفصل الثامن": "أسباب النزول",
}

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
    """Preserves canonical article ID and category for the 13 foundational articles."""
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


def fetch_sanqoor_toc(session: requests.Session) -> List[Dict]:
    """Fetches the table of contents from book 237 and builds an ordered list of articles with chapters."""
    print(f"[*] Fetching book index: {SANQOOR_BOOK_URL}")
    res = session.get(SANQOOR_BOOK_URL, timeout=15)
    res.raise_for_status()
    soup = BeautifulSoup(res.text, "html.parser")

    items = []
    current_chapter = "الفصل الأول"
    current_category = CHAPTER_CATEGORY_MAP.get(current_chapter, "علوم القرآن")

    for a in soup.find_all("a", href=True):
        href = a["href"]
        if "/book/content/" not in href:
            continue

        raw_text = a.get_text(strip=True).lstrip("-").strip()
        cid_match = re.search(r"/book/content/(\d+)", href)
        if not cid_match:
            continue
        content_id = cid_match.group(1)

        # Check if this item is a chapter header
        if "الفصل" in raw_text:
            current_chapter = raw_text
            current_category = CHAPTER_CATEGORY_MAP.get(current_chapter, "علوم القرآن")
            continue

        full_url = href if href.startswith("http") else f"{BASE_URL}{href}"
        items.append({
            "content_id": content_id,
            "url": full_url,
            "title_hint": raw_text,
            "chapter": current_chapter,
            "category": current_category,
        })

    print(f"[*] Found {len(items)} research articles across chapters in Book 237.")
    return items


def clean_article_body(raw_html: str, title: str) -> str:
    """Cleans article HTML, preserves linebreaks and paragraphs, and strips leading repeated title."""
    soup = BeautifulSoup(raw_html, "html.parser")
    # Remove unwanted elements
    for el in soup.find_all(["script", "style", "nav", "aside", "form"]):
        el.decompose()

    # Convert line breaks
    for br in soup.find_all(["br", "p", "div", "h1", "h2", "h3", "h4", "h5", "h6", "li"]):
        br.insert_before("\n")

    text = soup.get_text()
    text = html.unescape(text)

    # Clean whitespace lines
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


def parse_article_page(html_text: str, meta_info: Dict) -> Optional[Dict]:
    """Extracts article title, author, date, body content, and citations."""
    soup = BeautifulSoup(html_text, "html.parser")

    # 1. Content container
    body_div = soup.find("div", class_="article")
    if not body_div:
        return None

    # 2. Extract Title from metadata or breadcrumb
    title = meta_info.get("title_hint", "")
    meta_div = soup.find("div", class_="article-meta")
    if meta_div:
        cat_list = meta_div.find("ul", class_="article_cat_list")
        if cat_list:
            lis = cat_list.find_all("li")
            if lis:
                last_li = lis[-1].get_text(strip=True).lstrip("-").strip()
                if last_li:
                    title = last_li

    if not title:
        title = meta_info.get("title_hint", "بحث قرآني")

    # 3. Extract Date
    date_str = "فبراير 2011"
    if meta_div:
        cal_span = meta_div.find("span", class_="oi-calendar")
        if cal_span and cal_span.parent:
            cal_text = cal_span.parent.get_text(strip=True)
            if cal_text:
                # Format: "07 فبراير 2011م"
                date_str = cal_text.replace("مشاهدة", "").strip()

    # 4. Clean body text
    body_text = clean_article_body(str(body_div), title)
    if not body_text or len(body_text) < 50:
        return None

    # 5. Extract citations
    citations = extract_quranic_citations(body_text)
    linked_verses_str = ",".join(citations)

    # 6. Resolve ID and Category
    cid = meta_info["content_id"]
    default_cat = meta_info.get("category", "علوم القرآن")
    article_id, final_cat = resolve_canonical_id(title, cid, default_cat)

    return {
        "id": article_id,
        "title": title,
        "category": final_cat,
        "author": SANQOOR_AUTHOR_NAME,
        "date": date_str,
        "source": SANQOOR_SOURCE,
        "content": body_text,
        "image_url": SANQOOR_IMAGE_PATH,
        "linked_verses": linked_verses_str,
    }


def scrape_and_populate_sanqoor(db_path: str = DB_PATH, max_articles: Optional[int] = None) -> int:
    """Scrapes Sheikh Sanqour's articles and batch ingests into research.db."""
    print("=" * 70)
    print("Starting Targeted Scraping for Sheikh Muhammad Sanqoor")
    print(f"Target Database: {db_path}")
    print("=" * 70)

    os.makedirs(os.path.dirname(os.path.abspath(db_path)), exist_ok=True)
    conn = sqlite3.connect(db_path)
    ensure_db_schema(conn)

    session = requests.Session()
    session.headers.update({
        "User-Agent": (
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/120.0.0.0 Safari/537.36"
        )
    })

    toc_items = fetch_sanqoor_toc(session)
    if max_articles:
        toc_items = toc_items[:max_articles]

    total_target = len(toc_items)
    print(f"[*] Processing {total_target} articles with concurrency (5 workers)...")

    # Fetch articles concurrently
    def fetch_single(item):
        try:
            r = session.get(item["url"], timeout=12)
            if r.status_code == 200:
                parsed = parse_article_page(r.text, item)
                return parsed
        except Exception as e:
            print(f"[!] Error fetching {item['url']}: {e}")
        return None

    populated_count = 0
    cur = conn.cursor()

    # Process in batches of 5
    batch_size = 5
    for i in range(0, total_target, batch_size):
        batch_items = toc_items[i:i + batch_size]
        with ThreadPoolExecutor(max_workers=5) as executor:
            results = list(executor.map(fetch_single, batch_items))

        valid_articles = [art for art in results if art is not None]

        for art in valid_articles:
            cur.execute("""
            INSERT OR REPLACE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, (
                art["id"],
                art["title"],
                art["category"],
                art["author"],
                art["date"],
                art["source"],
                art["content"],
                art["image_url"],
                art["linked_verses"],
            ))
            populated_count += 1
            print(f"  [+] [{populated_count}/{total_target}] Ingested: {art['title'][:40]}... (ID: {art['id']}, Citations: {art['linked_verses'] or 'None'})")

        conn.commit()

    # Final VACUUM to optimize database file size
    print("[*] Running final SQLite VACUUM optimization...")
    cur.execute("VACUUM;")
    conn.commit()
    conn.close()

    print("=" * 70)
    print(f"Successfully populated {populated_count} articles by Sheikh Sanqour.")
    print("=" * 70)
    return populated_count


def main():
    parser = argparse.ArgumentParser(description="Targeted Quranic Research Scraper for Sheikh Sanqoor")
    parser.add_argument("--db", "-d", type=str, default=DB_PATH, help="Path to research.db")
    parser.add_argument("--limit", "-l", type=int, default=None, help="Limit number of articles to scrape")
    args = parser.parse_args()

    count = scrape_and_populate_sanqoor(db_path=args.db, max_articles=args.limit)
    print(f"\n[DONE] Finished with {count} articles.")


if __name__ == "__main__":
    main()
