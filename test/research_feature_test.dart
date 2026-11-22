import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/research/data/authors.dart';
import 'package:quran_app/features/research/data/datasources/research_database_helper.dart';
import 'package:quran_app/features/research/data/repositories/research_repository.dart';
import 'package:quran_app/features/research/domain/models/research_article.dart';
import 'package:quran_app/features/research/presentation/providers/research_providers.dart';
import 'package:quran_app/features/research/presentation/widgets/verse_reference_chip.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database db;
  late ResearchDatabaseHelper helper;
  late ResearchRepository repo;

  setUp(() {
    db = sqlite3.openInMemory();
    db.execute('''
      CREATE TABLE articles (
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
    ''');
    db.execute('''
      CREATE VIRTUAL TABLE articles_fts USING fts5(
          title,
          content,
          author,
          content='articles',
          content_rowid='rowid'
      );
    ''');
    db.execute('''
      CREATE TRIGGER articles_ai AFTER INSERT ON articles BEGIN
        INSERT INTO articles_fts(rowid, title, content, author) 
        VALUES (new.rowid, new.title, new.content, new.author);
      END;
    ''');

    // Seed test article matching user screenshot
    db.execute('''
      INSERT INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
      VALUES (
        'earth_seven',
        'الأرضون سبعٌ كما هي السماوات',
        'علوم القرآن',
        'سماحة الشيخ محمد صنقور',
        'نوفمبر 2009',
        'حوزة الهدى للدراسات الإسلامية - كتاب: شؤون قرآنية',
        'المسألة: تتكلم آيات القرآن عن خلق سبع سماوات، ولا نجد آية عبرت عن سبع أرضين، فهل هناك أرضون سبع؟ الجواب: إن مما لا ريب فيه أن الأرضين سبع كما هي السماوات...',
        'assets/images/research/sheikh_sanqoor.jpg',
        '65:12,17:85,16:8,56:61'
      );
    ''');

    db.execute('''
      INSERT INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
      VALUES (
        'thaqalayn_hadith',
        'حديث الثقلين: سنده ودلالته على اقتران العترة بالكتاب',
        'القرآن وأهل البيت',
        'سماحة الشيخ محمد صنقور',
        'يناير 2011',
        'حوزة الهدى للدراسات الإسلامية',
        'المسألة: ما هي أبعاد دلالة حديث الثقلين المتواتر إني تارك فيكم الثقلين كتاب الله وعترتي أهل بيتي...',
        'assets/images/research/sheikh_sanqoor.jpg',
        '33:33,42:23,4:59'
      );
    ''');

    helper = ResearchDatabaseHelper(db: db);
    repo = ResearchRepository(dbHelper: helper);
  });

  tearDown(() {
    helper.close();
  });

  group('ScholarAuthor Registry & Resolution Tests', () {
    test('findByName resolves known authorized scholar', () {
      final scholar = ScholarAuthor.findByName('سماحة الشيخ محمد صنقور');
      expect(scholar.id, equals('sheikh_sanqoor'));
      expect(scholar.avatarUrl, isNotNull);
      expect(scholar.avatarUrl, contains('sheikh_sanqoor'));
      expect(scholar.bio, isNotNull);
    });

    test('findByName creates dynamic fallback for other scholars', () {
      final scholar = ScholarAuthor.findByName('الشيخ ناصر مكارم الشيرازي');
      expect(scholar.name, equals('الشيخ ناصر مكارم الشيرازي'));
      expect(scholar.avatarUrl, isNull);
      expect(scholar.title, equals('باحث إسلامي'));
    });

    test('findByName handles null and empty gracefully', () {
      final scholarNull = ScholarAuthor.findByName(null);
      expect(scholarNull.id, equals('generic'));
      expect(scholarNull.name, equals('باحث إسلامي'));

      final scholarEmpty = ScholarAuthor.findByName('   ');
      expect(scholarEmpty.id, equals('generic'));
    });
  });

  group('ResearchArticle Model Tests', () {
    test('parses linked verses and calculates reading time properly', () {
      const article = ResearchArticle(
        id: 'test_1',
        title: 'عنوان البحث',
        category: 'علوم القرآن',
        author: 'الشيخ محمد صنقور',
        content: 'كلمة واحدة كلمة ثانية كلمة ثالثة كلمة رابعة كلمة خامسة',
        linkedVerses: ['65:12', '17:85'],
      );

      expect(article.linkedVerses.length, equals(2));
      expect(article.readingTimeMinutes, equals(1));
    });

    test('toMap and fromMap consistency', () {
      const original = ResearchArticle(
        id: 'earth_seven',
        title: 'الأرضون سبعٌ كما هي السماوات',
        category: 'علوم القرآن',
        author: 'سماحة الشيخ محمد صنقور',
        date: 'نوفمبر 2009',
        source: 'حوزة الهدى للدراسات الإسلامية',
        content: 'المسألة...',
        imageUrl: 'assets/images/research/sheikh_sanqoor.jpg',
        linkedVerses: ['65:12', '17:85'],
      );

      final map = original.toMap();
      final restored = ResearchArticle.fromMap(map);

      expect(restored.id, equals(original.id));
      expect(restored.title, equals(original.title));
      expect(restored.category, equals(original.category));
      expect(restored.linkedVerses, equals(original.linkedVerses));
    });
  });

  group('ResearchRepository & FTS5 Tests', () {
    test('getArticles retrieves all articles and filters by category', () async {
      final all = await repo.getArticles();
      expect(all.length, equals(2));

      final quranSciences = await repo.getArticles(category: 'علوم القرآن');
      expect(quranSciences.length, equals(1));
      expect(quranSciences.first.id, equals('earth_seven'));
    });

    test('searchArticles returns matching article via FTS5', () async {
      final results = await repo.searchArticles('الأرضين');
      expect(results.length, equals(1));
      expect(results.first.id, equals('earth_seven'));
      expect(results.first.title, contains('الأرضون سبعٌ'));
    });

    test('searchArticles matches author in FTS5', () async {
      final results = await repo.searchArticles('صنقور');
      expect(results.length, equals(2));
    });

    test('getArticleById returns full authentic article with linked verses', () async {
      final article = await repo.getArticleById('earth_seven');
      expect(article, isNotNull);
      expect(article!.title, equals('الأرضون سبعٌ كما هي السماوات'));
      expect(article.linkedVerses, equals(['65:12', '17:85', '16:8', '56:61']));
      expect(article.author, equals('سماحة الشيخ محمد صنقور'));
      expect(article.date, equals('نوفمبر 2009'));
    });

    test('getCategoryCounts calculates counts accurately', () async {
      final counts = await repo.getCategoryCounts();
      expect(counts['الكل'], equals(2));
      expect(counts['علوم القرآن'], equals(1));
      expect(counts['القرآن وأهل البيت'], equals(1));
    });
  });

  group('VerseReferenceChip Tests', () {
    test('resolves surah name for At-Talaq (65)', () {
      expect(VerseReferenceChip.surahNames[65], equals('الطلاق'));
      expect(VerseReferenceChip.surahNames[17], equals('الإسراء'));
      expect(VerseReferenceChip.surahNames[16], equals('النحل'));
      expect(VerseReferenceChip.surahNames[56], equals('الواقعة'));
    });
  });

  group('PaginatedArticlesNotifier Infinite Scroll Tests', () {
    test('initializes and loads first batch', () async {
      final notifier = PaginatedArticlesNotifier(repo);
      await notifier.loadFirstBatch();

      expect(notifier.state.articles.length, equals(2));
      expect(notifier.state.offset, equals(2));
      expect(notifier.state.isLoading, isFalse);
    });

    test('switching category resets offset and filters properly', () async {
      final notifier = PaginatedArticlesNotifier(repo);
      await notifier.loadFirstBatch(category: 'علوم القرآن');

      expect(notifier.state.articles.length, equals(1));
      expect(notifier.state.articles.first.id, equals('earth_seven'));
      expect(notifier.state.category, equals('علوم القرآن'));
      expect(notifier.state.offset, equals(1));
    });

    test('searching query clears offset and displays FTS5 matches', () async {
      final notifier = PaginatedArticlesNotifier(repo);
      await notifier.loadFirstBatch(query: 'الأرضين');

      expect(notifier.state.articles.length, equals(1));
      expect(notifier.state.articles.first.id, equals('earth_seven'));
      expect(notifier.state.hasMore, isFalse);
    });
  });
}
