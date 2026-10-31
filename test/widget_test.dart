import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/app/app.dart';
import 'package:quran_app/features/reader/domain/entities/surah.dart';
import 'package:quran_app/features/reader/presentation/widgets/surah_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots with MishkatApp and displays Home Dashboard title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MishkatApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // Verify app brand title is present on the Home Dashboard screen
    expect(find.text('آيات'), findsWidgets);
    expect(find.text('مواقيت الصلاة والقِبلة'), findsWidgets);
    expect(find.text('ريلز التلاوات القرآنية'), findsWidgets);

    // Scroll down to reveal Daily Ayah card
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('متابعة القراءة'), findsOneWidget);
  });

  testWidgets('SurahCard renders without overflow in tablet GridView at mainAxisExtent 115', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const testSurah = Surah(
      number: 1,
      nameArabic: 'الفَاتِحَة',
      nameEnglish: 'Al-Fatihah',
      nameTranslation: 'The Opening',
      revelationType: 'Meccan',
      ayahCount: 7,
      pageNumber: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GridView.builder(
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 115.0,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
            ),
            itemBuilder: (context, index) => const SurahCard(surah: testSurah),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Al-Fatihah'), findsWidgets);
    expect(find.text('The Opening'), findsWidgets);
    expect(find.text('الفَاتِحَة'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
