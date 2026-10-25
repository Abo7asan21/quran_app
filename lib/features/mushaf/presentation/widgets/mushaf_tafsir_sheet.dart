import 'package:flutter/material.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../tafsir/presentation/screens/tafseer_detail_sheet.dart';

/// Mushaf Tafsir Sheet forwarding to the unified 100% offline TafseerDetailSheet
class MushafTafsirSheet extends StatelessWidget {
  final Ayah initialAyah;
  final String surahName;
  final List<Ayah>? pageAyahs;
  final ValueChanged<Ayah>? onAyahChanged;

  const MushafTafsirSheet({
    super.key,
    required this.initialAyah,
    required this.surahName,
    this.pageAyahs,
    this.onAyahChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TafseerDetailSheet(
      initialAyah: initialAyah,
      surahName: surahName,
      pageAyahs: pageAyahs,
      onAyahChanged: onAyahChanged,
    );
  }
}
