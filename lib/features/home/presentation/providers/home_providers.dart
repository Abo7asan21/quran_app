import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/khatma_goal.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../../reader/domain/entities/ayah.dart';

class LastReadState {
  final int surahNumber;
  final int ayahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;

  const LastReadState({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
  });
}

class LastReadNotifier extends StateNotifier<LastReadState> {
  LastReadNotifier()
      : super(const LastReadState(
          surahNumber: 1,
          ayahNumber: 1,
          surahNameArabic: 'الفاتحة',
          surahNameEnglish: 'Al-Fatihah',
        ));

  void updateLastRead({
    required int surahNumber,
    required int ayahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
  }) {
    state = LastReadState(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      surahNameArabic: surahNameArabic,
      surahNameEnglish: surahNameEnglish,
    );
  }
}

final lastReadProvider = StateNotifierProvider<LastReadNotifier, LastReadState>((ref) {
  return LastReadNotifier();
});

class KhatmaNotifier extends StateNotifier<KhatmaGoal> {
  KhatmaNotifier() : super(const KhatmaGoal());

  void markTodayWirdDone() {
    final nextPages = (state.completedPages + state.dailyQuota).clamp(0, state.totalPages);
    state = state.copyWith(completedPages: nextPages);
  }

  void updateTargetDays(int days) {
    if (days > 0) {
      state = state.copyWith(targetDays: days);
    }
  }

  void resetProgress() {
    state = state.copyWith(completedPages: 0);
  }
}

final khatmaProvider = StateNotifierProvider<KhatmaNotifier, KhatmaGoal>((ref) {
  return KhatmaNotifier();
});

/// Deterministic Daily Ayah selector based on current day of year
final dailyAyahProvider = FutureProvider<({Ayah ayah, String surahName})>((ref) async {
  final now = DateTime.now();
  final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
  
  // Deterministic surah & ayah selection formula
  final surahNumber = (dayOfYear % 114) + 1;
  
  final surah = await ref.watch(singleSurahProvider(surahNumber).future);
  final verses = await ref.watch(surahVersesProvider(surahNumber).future);

  final ayahIndex = (dayOfYear % (verses.isNotEmpty ? verses.length : 1));
  final ayah = verses.isNotEmpty ? verses[ayahIndex] : const Ayah(
    id: 1001,
    surahNumber: 1,
    ayahNumber: 1,
    textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
    textSimple: 'بسم الله الرحمن الرحيم',
    textEnglish: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
    pageNumber: 1,
    juzNumber: 1,
  );

  return (
    ayah: ayah,
    surahName: surah?.nameArabic ?? 'الفاتحة',
  );
});
