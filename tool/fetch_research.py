#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Dynamic Scholarly Research Scraper & Importer (محرك استيراد وتوثيق الأبحاث القرآنية)
==================================================================================
Modular scholarly source engine to fetch, parse, and import articles from multiple
Islamic scholars and scholarly portals (e.g. Hoda Al-Huda, Hawzah portals, academic sites)
into the app's local SQLite database ('assets/database/research.db') with FTS5 search index.

Usage:
    python tool/fetch_research.py --author "سماحة الشيخ محمد صنقور" --url "https://al-hodaonline.com/article/123"
    python tool/fetch_research.py --author "مركز الأبحاث العقائدية" --url "sample.html" --category "علوم القرآن"
"""

import os
import re
import sys
import html
import hashlib
import sqlite3
import argparse
import urllib.request
import urllib.parse
from typing import List, Dict, Optional, Tuple

# Fix Windows console UTF-8 output
if sys.platform.startswith("win"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass


def clean_html(raw_html: str) -> str:
    """Strips HTML tags and normalizes whitespace while preserving paragraphs."""
    if not raw_html:
        return ""
    # Remove script, style, head, noscript elements
    cleaned = re.sub(r'<(script|style|head|noscript)[^>]*>.*?</\1>', '', raw_html, flags=re.DOTALL | re.IGNORECASE)
    # Convert <br>, <p>, <div>, <h1>-<h6> to linebreaks
    cleaned = re.sub(r'<(?:br|p|div|h[1-6]|li)[^>]*>', '\n', cleaned, flags=re.IGNORECASE)
    # Remove all remaining HTML tags
    cleaned = re.sub(r'<[^>]+>', '', cleaned)
    # Unescape HTML entities
    cleaned = html.unescape(cleaned)
    # Clean excessive whitespace and blank lines
    lines = [line.strip() for line in cleaned.splitlines()]
    result = []
    prev_blank = False
    for line in lines:
        if line:
            result.append(line)
            prev_blank = False
        elif not prev_blank:
            result.append("")
            prev_blank = True
    return "\n".join(result).strip()


SURAH_NAME_TO_INDEX = {
    "الفاتحة": 1, "البقرة": 2, "آل عمران": 3, "النساء": 4, "المائدة": 5, "الأنعام": 6,
    "الأعراف": 7, "الأنفال": 8, "التوبة": 9, "يونس": 10, "هود": 11, "يوسف": 12,
    "الرعد": 13, "إبراهيم": 14, "الحجر": 15, "النحل": 16, "الإسراء": 17, "الكهف": 18,
    "مريم": 19, "طه": 20, "الأنبياء": 21, "الحج": 22, "المؤمنون": 23, "النور": 24,
    "الفرقان": 25, "الشعراء": 26, "النمل": 27, "القصص": 28, "العنكبوت": 29, "الروم": 30,
    "لقمان": 31, "السجدة": 32, "الأحزاب": 33, "سبأ": 34, "فاطر": 35, "يس": 36,
    "الصافات": 37, "ص": 38, "الزمر": 39, "غافر": 40, "فصلت": 41, "الشورى": 42,
    "الزخرف": 43, "الدخان": 44, "الجاثية": 45, "الأحقاف": 46, "محمد": 47, "الفتح": 48,
    "الحجرات": 49, "ق": 50, "الذاريات": 51, "الطور": 52, "النجم": 53, "القمر": 54,
    "الرحمن": 55, "الواقعة": 56, "الحديد": 57, "المجادلة": 58, "الحشر": 59, "الممتحنة": 60,
    "الصف": 61, "الجمعة": 62, "المنافقون": 63, "التغابن": 64, "الطلاق": 65, "التحريم": 66,
    "الملك": 67, "القلم": 68, "الحاقة": 69, "المعارج": 70, "نوح": 71, "الجن": 72,
    "المزمل": 73, "المدثر": 74, "القيامة": 75, "الإنسان": 76, "المرسلات": 77, "النبأ": 78,
    "النازعات": 79, "عبس": 80, "التكوير": 81, "الانفطار": 82, "المطففين": 83, "الانشقاق": 84,
    "البروج": 85, "الطارق": 86, "الأعلى": 87, "الغاشية": 88, "الفجر": 89, "البلد": 90,
    "الشمس": 91, "الليل": 92, "الضحى": 93, "الشرح": 94, "التين": 95, "العلق": 96,
    "القدر": 97, "البينة": 98, "الزلزلة": 99, "العاديات": 100, "القارعة": 101, "التكاثر": 102,
    "العصر": 103, "الهمزة": 104, "الفيل": 105, "قريش": 106, "الماعون": 107, "الكوثر": 108,
    "الكافرون": 109, "النصر": 110, "المسد": 111, "الإخلاص": 112, "الفلق": 113, "الناس": 114
}


def extract_linked_verses(text: str) -> List[str]:
    """
    Scans text for Quranic citations and formats them as standard 'Surah:Ayah' references.
    Examples:
        - "سورة الطلاق / 12" -> "65:12"
        - "سورة البقرة آية 255" -> "2:255"
        - "65:12" -> "65:12"
    """
    found: List[str] = []
    seen = set()

    # Pattern 1: Direct digits "65:12"
    direct_matches = re.findall(r'\b([1-9][0-9]?|10[0-9]|11[0-4]):([1-9][0-9]{0,2})\b', text)
    for surah_str, ayah_str in direct_matches:
        ref = f"{int(surah_str)}:{int(ayah_str)}"
        if ref not in seen:
            seen.add(ref)
            found.append(ref)

    # Pattern 2: Arabic notation: "سورة [الاسم] / [رقم]" or "سورة [الاسم] آية [رقم]"
    surah_pattern = r'سورة\s+([\u0621-\u064A\s]+?)\s*(?:/|آية|الآية|\:)\s*([0-9\u0660-\u0669]+)'
    for match in re.finditer(surah_pattern, text):
        raw_name = match.group(1).strip()
        raw_num = match.group(2).strip()

        # Convert Arabic-Indic digits if any
        num_str = raw_num.translate(str.maketrans('٠١٢٣٤٥٦٧٨٩', '0123456789'))

        # Match known surah
        matched_idx = None
        for name, idx in SURAH_NAME_TO_INDEX.items():
            if name == raw_name or name in raw_name or raw_name in name:
                matched_idx = idx
                break

        if matched_idx and num_str.isdigit():
            ref = f"{matched_idx}:{num_str}"
            if ref not in seen:
                seen.add(ref)
                found.append(ref)

    return found


def ensure_tables(conn: sqlite3.Connection):
    """Ensures articles table, fts5 virtual table, and sync triggers exist."""
    cur = conn.cursor()
    cur.execute('''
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
    ''')

    cur.execute('''
    CREATE VIRTUAL TABLE IF NOT EXISTS articles_fts USING fts5(
        title,
        content,
        author,
        content='articles',
        content_rowid='rowid'
    );
    ''')

    cur.execute('''
    CREATE TRIGGER IF NOT EXISTS articles_ai AFTER INSERT ON articles BEGIN
      INSERT INTO articles_fts(rowid, title, content, author) 
      VALUES (new.rowid, new.title, new.content, new.author);
    END;
    ''')
    cur.execute('''
    CREATE TRIGGER IF NOT EXISTS articles_ad AFTER DELETE ON articles BEGIN
      INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
      VALUES('delete', old.rowid, old.title, old.content, old.author);
    END;
    ''')
    cur.execute('''
    CREATE TRIGGER IF NOT EXISTS articles_au AFTER UPDATE ON articles BEGIN
      INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
      VALUES('delete', old.rowid, old.title, old.content, old.author);
      INSERT INTO articles_fts(rowid, title, content, author) 
      VALUES (new.rowid, new.title, new.content, new.author);
    END;
    ''')
    conn.commit()


def fetch_url_content(source_url: str) -> str:
    """Fetches HTML content from URL or reads from local file."""
    if os.path.exists(source_url):
        with open(source_url, "r", encoding="utf-8", errors="replace") as f:
            return f.read()

    req = urllib.request.Request(
        source_url,
        headers={
            "User-Agent": (
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                "AppleWebKit/537.36 (KHTML, like Gecko) "
                "Chrome/115.0.0.0 Safari/537.36"
            )
        }
    )
    with urllib.request.urlopen(req, timeout=15) as response:
        charset = response.headers.get_content_charset() or "utf-8"
        return response.read().decode(charset, errors="replace")


def parse_article(html_text: str, author_name: str, source_url: str, default_category: str = "علوم القرآن") -> Dict[str, str]:
    """Parses raw HTML into a structured research article dictionary."""
    # 1. Extract Title
    title = ""
    # Look for <h1> or <h2> article titles
    h1_match = re.search(r'<h1[^>]*>(.*?)</h1>', html_text, re.DOTALL | re.IGNORECASE)
    if h1_match:
        title = clean_html(h1_match.group(1))
    if not title:
        title_match = re.search(r'<title[^>]*>(.*?)</title>', html_text, re.DOTALL | re.IGNORECASE)
        if title_match:
            title = clean_html(title_match.group(1))

    # Fallback title if none found
    if not title:
        title = "بحث قرآني"

    # Clean title artifacts (e.g. site suffixes like " - حوزة الهدى")
    title = re.sub(r'\s*[-|–]\s*(?:حوزة الهدى|موقع|شبكة|مركز).*$', '', title).strip()

    # 2. Extract Content / Body
    body_text = ""
    # Try common article content containers
    content_match = re.search(r'<(?:article|div)[^>]*(?:class|id)=["\'][^"\']*(?:article-content|entry-content|post-content|main-content|subject_text|content)[^"\']*["\'][^>]*>(.*?)</(?:article|div)>', html_text, re.DOTALL | re.IGNORECASE)
    if content_match:
        body_text = clean_html(content_match.group(1))
    else:
        # Fallback: clean the whole body
        body_match = re.search(r'<body[^>]*>(.*?)</body>', html_text, re.DOTALL | re.IGNORECASE)
        if body_match:
            body_text = clean_html(body_match.group(1))
        else:
            body_text = clean_html(html_text)

    # 3. Extract Category
    category = default_category
    cat_match = re.search(r'<(?:span|a|div)[^>]*(?:class|id)=["\'][^"\']*(?:category|tag|section)[^"\']*["\'][^>]*>(.*?)</(?:span|a|div)>', html_text, re.DOTALL | re.IGNORECASE)
    if cat_match:
        extracted_cat = clean_html(cat_match.group(1))
        if len(extracted_cat) < 30 and extracted_cat:
            category = extracted_cat

    # 4. Extract Date
    date_str = None
    date_match = re.search(r'<(?:time|span)[^>]*(?:class|datetime|id)=["\'][^"\']*(?:date|time|published)[^"\']*["\'][^>]*>(.*?)</(?:time|span)>', html_text, re.DOTALL | re.IGNORECASE)
    if date_match:
        date_str = clean_html(date_match.group(1))

    # 5. Extract Linked Verses
    linked_verses = extract_linked_verses(body_text)

    # 6. Generate deterministic ID
    hasher = hashlib.md5()
    hasher.update((source_url + title).encode("utf-8"))
    article_id = "art_" + hasher.hexdigest()[:12]

    # Source display string
    parsed_source = source_url
    if source_url.startswith("http"):
        domain = urllib.parse.urlparse(source_url).netloc
        parsed_source = f"{domain} - {source_url}"

    return {
        "id": article_id,
        "title": title,
        "category": category,
        "author": author_name,
        "date": date_str,
        "source": parsed_source,
        "content": body_text,
        "image_url": None,
        "linked_verses": ",".join(linked_verses),
    }


def import_articles(author_name: str, source_url: str, db_path: Optional[str] = None, category: str = "علوم القرآن") -> int:
    """
    Main entrypoint to import scholarly articles from source_url under author_name.
    
    Args:
        author_name: The scholarly author name (e.g. 'سماحة الشيخ محمد صنقور')
        source_url: Web URL or local HTML file path of the article or publication
        db_path: Path to research.db (defaults to 'assets/database/research.db')
        category: Quranic category (e.g. 'علوم القرآن')
        
    Returns:
        Number of articles successfully parsed and inserted.
    """
    if db_path is None:
        db_path = os.path.join(os.path.dirname(__file__), "..", "assets", "database", "research.db")
    
    db_path = os.path.abspath(db_path)
    os.makedirs(os.path.dirname(db_path), exist_ok=True)

    print(f"[*] Importing research for author: '{author_name}'")
    print(f"[*] Source target: {source_url}")
    print(f"[*] Target database: {db_path}")

    html_content = fetch_url_content(source_url)
    article = parse_article(html_content, author_name=author_name, source_url=source_url, default_category=category)

    conn = sqlite3.connect(db_path)
    try:
        ensure_tables(conn)
        cur = conn.cursor()
        cur.execute('''
        INSERT OR REPLACE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', (
            article["id"],
            article["title"],
            article["category"],
            article["author"],
            article["date"],
            article["source"],
            article["content"],
            article["image_url"],
            article["linked_verses"],
        ))
        conn.commit()
        print(f"[+] Successfully imported article: '{article['title']}' (ID: {article['id']})")
        print(f"    Category: {article['category']} | Author: {article['author']}")
        print(f"    Linked Verses: {article['linked_verses'] if article['linked_verses'] else 'None'}")
        return 1
    finally:
        conn.close()


def main():
    parser = argparse.ArgumentParser(description="Scholarly Quranic Research Dynamic Importer")
    parser.add_argument("--author", "-a", type=str, required=True, help="Author/Scholar name")
    parser.add_argument("--url", "-u", type=str, required=True, help="Source URL or HTML file path")
    parser.add_argument("--category", "-c", type=str, default="علوم القرآن", help="Research category")
    parser.add_argument("--db", "-d", type=str, default=None, help="Target research.db path")
    args = parser.parse_args()

    count = import_articles(
        author_name=args.author,
        source_url=args.url,
        db_path=args.db,
        category=args.category
    )
    print(f"[✔] Done. Total articles processed: {count}")


if __name__ == "__main__":
    main()
