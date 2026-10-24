import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/app/app.dart';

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
}
