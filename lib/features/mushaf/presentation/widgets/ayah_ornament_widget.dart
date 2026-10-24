import 'package:flutter/material.dart';

class AyahOrnamentWidget extends StatelessWidget {
  final int ayahNumber;
  final double size;
  final Color? numberColor;

  const AyahOrnamentWidget({
    super.key,
    required this.ayahNumber,
    this.size = 34.0,
    this.numberColor,
  });

  static String toArabicIndic(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String s = number.toString();
    for (int i = 0; i < 10; i++) {
      s = s.replaceAll(english[i], arabic[i]);
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final arabicText = toArabicIndic(ayahNumber);
    final digitCount = arabicText.length;

    // Proportional font sizing for 1, 2, and 3-digit ayah numbers
    final double fontSizeFactor;
    if (digitCount == 1) {
      fontSizeFactor = 0.40;
    } else if (digitCount == 2) {
      fontSizeFactor = 0.33;
    } else {
      fontSizeFactor = 0.26; // 3 digits like 286 in Al-Baqarah
    }

    final effectiveColor = numberColor ?? const Color(0xFFD4AF37); // Royal Gold

    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. The exact supplied ayah-number ornament asset
          Image.asset(
            'assets/images/mushaf/ayah_ornament.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),

          // 2. Centered Arabic-Indic numeral inside the ornament's circle
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 1.0),
              child: Text(
                arabicText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: size * fontSizeFactor,
                  fontWeight: FontWeight.bold,
                  color: effectiveColor,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
