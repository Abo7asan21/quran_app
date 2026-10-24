import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/mushaf/domain/models/mushaf_reading_mode.dart';
import 'package:quran_app/features/mushaf/domain/models/mushaf_reading_settings.dart';
import 'package:quran_app/features/mushaf/presentation/screens/mushaf_screen.dart';
import 'package:quran_app/features/mushaf/presentation/providers/mushaf_providers.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/mushaf_page_image_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestSettingsNotifier extends StateNotifier<MushafReadingSettings>
    implements MushafSettingsNotifier {
  TestSettingsNotifier()
      : super(
          const MushafReadingSettings(
            readingMode: MushafReadingMode.madinahPages,
          ),
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Madinah Mushaf Page View Tests', () {
    testWidgets('Renders MushafScreen with Madinah Mode UI elements', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mushafSettingsProvider.overrideWith((ref) => TestSettingsNotifier()),
          ],
          child: const MaterialApp(
            home: MushafScreen(initialPage: 1),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Verify Deep Islamic Teal app bar and search icon
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.byType(MushafPageImageView), findsOneWidget);
    });

    test('Reading mode extension labels are correct', () {
      expect(MushafReadingMode.madinahPages.shortTitle, equals('صفحات المصحف'));
      expect(MushafReadingMode.madinahPages.titleArabic, contains('المدينة'));
    });
  });
}
