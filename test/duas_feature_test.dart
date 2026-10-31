import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/app/theme/quran_theme_extension.dart';
import 'package:quran_app/core/utils/arabic_search_normalizer.dart';
import 'package:quran_app/features/duas/data/duas_data.dart';
import 'package:quran_app/features/duas/presentation/providers/dua_audio_notifier.dart';
import 'package:quran_app/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:quran_app/features/duas/presentation/screens/duas_screen.dart';
import 'package:quran_app/core/audio/firebase_dua_audio_service.dart';

void main() {
  group('Duas & Ziyarat Repository Tests', () {
    test('DuasRepository contains complete list of authentic duas', () {
      const all = DuasRepository.allDuas;
      expect(all.length, greaterThanOrEqualTo(19));

      final kumayl = DuasRepository.getById('kumayl');
      expect(kumayl, isNotNull);
      expect(kumayl!.title, 'دعاء كميل');
      expect(kumayl.paragraphs.length, greaterThanOrEqualTo(20));

      // Verify authentic opening
      final firstPara = kumayl.paragraphs[1]; // after bismillah
      expect(firstPara.contains('اللَّهُمَّ إِنِّي أَسْأَلُكَ بِرَحْمَتِكَ الَّتِي وَسِعَتْ كُلَّ شَيْءٍ'), isTrue);

      // Verify authentic reciter (Sheikh Morteza Shahroudi)
      final shahroudi = kumayl.reciters.firstWhere((r) => r.id == 'shahroudi');
      expect(shahroudi.name, 'الشيخ مرتضى الشاهرودي');
      expect(shahroudi.assetPath, 'assets/audio/duas/dua_kumayl_shahroudi.mp3');
      expect(shahroudi.audioUrl, 'https://ia800300.us.archive.org/2/items/DuaKumayl-SheikhMortezaShahroudi/DuaKumayl.mp3');

      // Verify other reciters have direct working Archive.org URLs
      final halawaji = kumayl.reciters.firstWhere((r) => r.id == 'halawaji');
      expect(halawaji.audioUrl, 'https://ia800301.us.archive.org/32/items/DuaKumayl-AbatherAl-halwachi/DuaKumayl-AbatherAl-halwachi.mp3');

      final tammar = kumayl.reciters.firstWhere((r) => r.id == 'tammar');
      expect(tammar.audioUrl, 'https://ia800305.us.archive.org/16/items/DuaKumayl-MaythamAl-tamar/DuaKumayl-MaythamAl-tamar.mp3');

      final karbalaei = kumayl.reciters.firstWhere((r) => r.id == 'karbalaei');
      expect(karbalaei.audioUrl, 'https://ia800208.us.archive.org/20/items/DuaKumayl_Basim/DuaKumayl.mp3');
    });

    test('DuasRepository covers other major duas and ziyarat with Archive.org URLs', () {
      final sabah = DuasRepository.getById('sabah')!;
      expect(sabah.reciters.firstWhere((r) => r.id == 'halawaji').audioUrl,
          'https://ia800300.us.archive.org/10/items/DuaSabah-Abather/DuaSabah.mp3');

      final ashura = DuasRepository.getById('ashura')!;
      expect(ashura.reciters.firstWhere((r) => r.id == 'karbalaei').audioUrl,
          'https://ia800201.us.archive.org/22/items/ZiyaratAshura_Basim/ZiyaratAshura.mp3');
      expect(ashura.reciters.firstWhere((r) => r.id == 'halawaji').audioUrl,
          'https://ia800302.us.archive.org/31/items/ZiyaratAshura-Abather/ZiyaratAshura.mp3');
      expect(ashura.reciters.firstWhere((r) => r.id == 'hammadi').audioUrl,
          'https://ia800303.us.archive.org/15/items/ZiyaratAshura-Alhammadi/ashura.mp3');

      final tawassul = DuasRepository.getById('tawassul')!;
      expect(tawassul.reciters.firstWhere((r) => r.id == 'halawaji').audioUrl,
          'https://ia800304.us.archive.org/25/items/DuaTawassul-Abather/DuaTawassul.mp3');

      final faraj = DuasRepository.getById('faraj');
      expect(faraj, isNotNull);

      final kisa = DuasRepository.getById('kisa');
      expect(kisa, isNotNull);
    });
  });

  group('In-text Dua Search Logic Tests', () {
    test('ArabicSearchNormalizer finds matching words regardless of tashkeel', () {
      final kumayl = DuasRepository.getById('kumayl')!;
      final fullText = kumayl.fullContent;

      // Search with tashkeel or without tashkeel
      const queryWithoutTashkeel = 'برحمتك';
      final normQuery = ArabicSearchNormalizer.normalize(queryWithoutTashkeel);
      final normText = ArabicSearchNormalizer.normalize(fullText);

      expect(normText.contains(normQuery), isTrue);
    });
  });

  group('Dua Audio State Model Tests', () {
    test('DuaAudioState defaults and copyWith work as expected', () {
      const state = DuaAudioState();
      expect(state.isPlaying, isFalse);
      expect(state.isLoading, isFalse);
      expect(state.position, Duration.zero);
      expect(state.isDockVisible, isFalse);

      final updated = state.copyWith(
        isPlaying: true,
        isDockVisible: true,
        position: const Duration(minutes: 14, seconds: 20),
        duration: const Duration(minutes: 38, seconds: 50),
      );

      expect(updated.isPlaying, isTrue);
      expect(updated.isDockVisible, isTrue);
      expect(updated.position.inMinutes, 14);
      expect(updated.duration.inMinutes, 38);
    });
  });

  group('Dua Widgets UI Tests', () {
    testWidgets('DuasScreen renders list of duas and category chips', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: [QuranThemeExtension.light],
          ),
          home: const DuasScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الأدعية والزيارات المأثورة'), findsOneWidget);
      expect(find.text('دعاء كميل'), findsOneWidget);
      expect(find.text('الأدعية المشهورة'), findsWidgets);
      expect(find.text('الزيارات المأثورة'), findsWidgets);

      // Tap on 'الزيارات المأثورة' category chip to filter
      await tester.tap(find.text('الزيارات المأثورة'));
      await tester.pumpAndSettle();

      // Now Ziyarat Ashura is filtered to top and visible
      expect(find.text('زيارة عاشوراء'), findsOneWidget);
    });

    testWidgets('DuaDetailScreen displays authentic text, audio banner, and search action', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData.light().copyWith(
              extensions: [QuranThemeExtension.light],
            ),
            home: const DuaDetailScreen(duaId: 'kumayl'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check AppBar title
      expect(find.text('دعاء كميل'), findsOneWidget);

      // Check prominent "استماع للدعاء" button
      expect(find.text('استماع للدعاء'), findsOneWidget);

      // Check authentic text presence
      expect(find.textContaining('بِرَحْمَتِكَ الَّتِي وَسِعَتْ كُلَّ شَيْءٍ'), findsOneWidget);

      // Tap search icon in AppBar
      final searchIcon = find.byIcon(Icons.search_rounded);
      expect(searchIcon, findsOneWidget);
      await tester.tap(searchIcon);
      await tester.pumpAndSettle();

      // Inline search bar should appear
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('ابحث داخل نص الدعاء...'), findsOneWidget);

      // Type a search query
      await tester.enterText(find.byType(TextField), 'برحمتك');
      await tester.pumpAndSettle();

      // Matches counter should appear
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);
    });

    test('FirebaseDuaAudioService reciter dictionary maps filenames to authentic Arabic names', () {
      expect(FirebaseDuaAudioService.reciterNames['shahrudi'], 'الشيخ مرتضى الشاهرودي');
      expect(FirebaseDuaAudioService.reciterNames['halwachi'], 'أباذر الحلواجي');
      expect(FirebaseDuaAudioService.reciterNames['karbalai'], 'باسم الكربلائي');
      expect(FirebaseDuaAudioService.reciterNames['maytham'], 'الشيخ ميثم التمار');
      expect(FirebaseDuaAudioService.reciterNames['alhammadi'], 'علي حمادي');
      expect(FirebaseDuaAudioService.reciterNames['almuatamad'], 'حسين المعتمد');
    });

    test('DuaReciterItem correctly converts to DuaReciter', () {
      const item = DuaReciterItem(
        id: 'halwachi',
        name: 'أباذر الحلواجي',
        audioUrl: 'https://firebasestorage.googleapis.com/.../halwachi.mp3',
      );

      final reciter = item.toDuaReciter();
      expect(reciter.id, 'halwachi');
      expect(reciter.name, 'أباذر الحلواجي');
      expect(reciter.audioUrl, 'https://firebasestorage.googleapis.com/.../halwachi.mp3');
      expect(reciter.isAvailable, isTrue);
    });

    test('resolveOfficialReciterName matches exact contextual catalogue for Duas and Ziyarat', () {
      // 1. Ahd
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'ahd', fileName: 'tammar_ahd.mp3'), 'الشيخ ميثم التمار');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'ahd', fileName: 'alhashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'ahd', fileName: 'دعاء العهد - الحاج حسين غريب .mp3'), 'الحاج حسين غريب');

      // 2. Alfaraj
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'alfaraj', fileName: 'halwachi.mp3'), 'أباذر الحلواجي');

      // 3. Kumayl
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'kumayl', fileName: 'maytham.mp3'), 'الشيخ ميثم التمار');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'kumayl', fileName: 'sayed_hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'kumayl', fileName: 'shahroudi_kumayl.mp3'), 'الشيخ مرتضى الشاهرودي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'kumayl', fileName: 'karbalai.mp3'), 'باسم الكربلائي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'kumayl', fileName: 'dua_kumayl_halwachi.mp3'), 'أباذر الحلواجي');

      // 4. Nudbah
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'nudbah', fileName: 'mehdi_samawati.mp3'), 'مهدي سماواتي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'nudbah', fileName: 'hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'nudbah', fileName: 'shubbar_maala.mp3'), 'الشيخ شبر معله');

      // 5. Sabah
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'sabah', fileName: 'karbalai.mp3'), 'باسم الكربلائي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'sabah', fileName: 'tammar.mp3'), 'الشيخ ميثم التمار');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'sabah', fileName: 'halwachi.mp3'), 'أباذر الحلواجي');

      // 6. Tawassul
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'tawassul', fileName: 'samawati.mp3'), 'مهدي سماواتي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'tawassul', fileName: 'hammadi.mp3'), 'علي حمادي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'tawassul', fileName: 'ali_fani.mp3'), 'علي فاني');

      // 7. Abihamza
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'abihamza', fileName: 'hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'abihamza', fileName: 'abdelhai_qambar.mp3'), 'الملا عبدالحي آل قمبر');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'abihamza', fileName: 'tammar.mp3'), 'الشيخ ميثم التمار');

      // 8. Adeelah (sahar and qirmazi special mappings)
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'adeelah', fileName: 'qambar.mp3'), 'الملا عبدالحي آل قمبر');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'adeelah', fileName: 'sahar.mp3'), 'علي حمادي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'adeelah', fileName: 'qirmazi.mp3'), 'الحاج حسين غريب');

      // 9. Baha (MURTADA special mapping)
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'baha', fileName: 'gharib.mp3'), 'الحاج حسين غريب');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'baha', fileName: 'hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'baha', fileName: 'baha_MURTADA.mp3'), 'مرتضى قريش');

      // 10. Alawi (farehmand)
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'alawi', fileName: 'farehmand.mp3'), 'محسن فرهمند');

      // 11. Ziyarat (Ashura, Warith, Jamiah, Alyasin, Nahiyah)
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'ashura', fileName: 'ali_fani.mp3'), 'علي فاني');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'ashura', fileName: 'alhammadi.mp3'), 'علي حمادي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'warith', fileName: 'hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'jamiah_kabirah', fileName: 'gharib.mp3'), 'الحاج حسين غريب');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'alyasin', fileName: 'abdelhai.mp3'), 'الملا عبدالحي آل قمبر');
      expect(FirebaseDuaAudioService.resolveOfficialReciterName(itemKey: 'nahiyah', fileName: 'qurish.mp3'), 'مرتضى قريش');
    });

    test('parseReciterNameFromFilename accurately extracts Arabic names and handles fallbacks', () {
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('dua_kumayl_halwachi.mp3'), 'أباذر الحلواجي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('karbalai_ashura.mp3'), 'باسم الكربلائي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('tammar_ahd.mp3'), 'الشيخ ميثم التمار');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('shahroudi_kumayl.mp3'), 'الشيخ مرتضى الشاهرودي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('sayed_hashimi.mp3'), 'السيد محمد الهاشمي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('alhammadi.mp3'), 'علي حمادي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('mehdi_samawati.mp3'), 'مهدي سماواتي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('hussein_gharib.mp3'), 'الحاج حسين غريب');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('ali_fani.mp3'), 'علي فاني');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('shubbar_maala.mp3'), 'الشيخ شبر معله');

      // Arabic delimiter extraction: 'دعاء العهد - الحاج حسين غريب .mp3' -> 'الحاج حسين غريب'
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('دعاء العهد - الحاج حسين غريب .mp3'), 'الحاج حسين غريب');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('زيارة عاشوراء - باسم الكربلائي.mp3'), 'باسم الكربلائي');
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('دعاء كميل - أباذر الحلواجي.mp3'), 'أباذر الحلواجي');

      // Fallback
      expect(FirebaseDuaAudioService.parseReciterNameFromFilename('Dua_Munajat_Shabaniyah.mp3'), 'Munajat Shabaniyah');
    });

    test('exactFolderMappings contains mappings for all 19 Duas and Ziyarat', () {
      const mappings = FirebaseDuaAudioService.exactFolderMappings;
      expect(mappings['ahd'], containsAll(['Duas/ahd', 'Duas/دعاء العهد']));
      expect(mappings['alfaraj'], containsAll(['Duas/alfaraj', 'Duas/دعاء الفرج']));
      expect(mappings['kumayl'], containsAll(['Duas/kumayl', 'Duas/دعاء كميل']));
      expect(mappings['nudbah'], containsAll(['Duas/nudbah', 'Duas/دعاء الندبة']));
      expect(mappings['sabah'], containsAll(['Duas/sabah', 'Duas/دعاء الصباح']));
      expect(mappings['tawassul'], containsAll(['Duas/tawassul', 'Duas/دعاء التوسل']));
      expect(mappings['abu_hamza'], containsAll(['Duas/دعاء أبي حمزة الثمالي', 'Duas/دعاء ابي حمزة الثمالي']));
      expect(mappings['thughoor'], containsAll(['Duas/دعاء أهل الثغور', 'Duas/دعاء اهل الثغور']));
      expect(mappings['iftitah'], contains('Duas/دعاء الافتتاح'));
      expect(mappings['bahaa'], contains('Duas/دعاء البهاء'));
      expect(mappings['tawbah'], contains('Duas/دعاء التوبة'));
      expect(mappings['jawshan_saghir'], contains('Duas/دعاء الجوشن الصغير'));
      expect(mappings['jawshan_kabir'], contains('Duas/دعاء الجوشن الكبير'));
      expect(mappings['simat'], contains('Duas/دعاء السمات'));
      expect(mappings['adeela'], contains('Duas/دعاء العديلة'));
      expect(mappings['asharat'], contains('Duas/دعاء العشرات'));
      expect(mappings['alawi'], contains('Duas/دعاء العلوي'));
      expect(mappings['mujeer'], contains('Duas/دعاء المجير'));
      expect(mappings['mashlool'], contains('Duas/دعاء المشلول'));
      expect(mappings['alqama'], contains('Duas/دعاء علقمة'));
      expect(mappings['makarem'], containsAll(['Duas/دعاء مكارم الأخلاق', 'Duas/دعاء مكارم الاخلاق']));
      expect(mappings['ashura'], containsAll(['Zyarat/ashura', 'Zyarat/زيارة عاشوراء', 'Duas/زيارة عاشوراء']));
      expect(mappings['jamiah_kabirah'], containsAll(['Zyarat/الزيارة الجامعة الكبيرة', 'Zyarat/jamiah_kabirah', 'Duas/الزيارة الجامعة الكبيرة']));
      expect(mappings['alyasin'], containsAll(['Zyarat/زيارة آل ياسين', 'Zyarat/alyasin', 'Duas/زيارة آل ياسين']));
      expect(mappings['nahiyah'], containsAll(['Zyarat/زيارة الناحية المقدسة', 'Zyarat/nahiyah', 'Duas/زيارة الناحية المقدسة']));
    });

    test('resolveCategoryAndKey maps Duas and Zyarat case-sensitive Firebase Storage paths', () {
      final (catKumayl, keyKumayl) = FirebaseDuaAudioService.resolveCategoryAndKey('kumayl');
      expect(catKumayl, 'Duas');
      expect(keyKumayl, 'kumayl');

      final (catFaraj, keyFaraj) = FirebaseDuaAudioService.resolveCategoryAndKey('faraj');
      expect(catFaraj, 'Duas');
      expect(keyFaraj, 'alfaraj');

      final (catAshura, keyAshura) = FirebaseDuaAudioService.resolveCategoryAndKey('ashura');
      expect(catAshura, 'Zyarat');
      expect(keyAshura, 'ashura');

      final (catWarith, keyWarith) = FirebaseDuaAudioService.resolveCategoryAndKey('warith');
      expect(catWarith, 'Zyarat');
      expect(keyWarith, 'warith');
    });
  });
}
