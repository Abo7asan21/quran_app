import 'package:flutter/material.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../screens/tafseer_detail_sheet.dart';

/// Legacy TafsirSheet forwarding to the 100% offline TafseerDetailSheet
class TafsirSheet extends StatelessWidget {
  final Ayah ayah;
  final String surahName;

  const TafsirSheet({
    super.key,
    required this.ayah,
    required this.surahName,
  });

  @override
  Widget build(BuildContext context) {
    return TafseerDetailSheet(
      initialAyah: ayah,
      surahName: surahName,
    );
  }
}
