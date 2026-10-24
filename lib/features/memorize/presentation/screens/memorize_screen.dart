import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/utils/quran_text_cleaner.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../../reader/presentation/widgets/basmalah_banner.dart';
import '../providers/memorization_providers.dart';

class MemorizeScreen extends ConsumerWidget {
  const MemorizeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final surahListAsync = ref.watch(surahListProvider);
    final memorizedSurahsAsync = ref.watch(memorizedSurahsProvider);
    final testState = ref.watch(memorizeTestNotifierProvider);
    final testNotifier = ref.read(memorizeTestNotifierProvider.notifier);

    final selectedSurahNumber = testState.selectedSurahNumber;
    final surahAsync = ref.watch(singleSurahProvider(selectedSurahNumber));
    final versesAsync = ref.watch(surahVersesProvider(selectedSurahNumber));

    final memorizedSet = memorizedSurahsAsync.when(
      data: (s) => s,
      loading: () => <int>{},
      error: (_, __) => <int>{},
    );

    final isCurrentMemorized = memorizedSet.contains(selectedSurahNumber);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'مركز التحفيظ والتسميع',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              testState.isHideModeEnabled
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: testState.isHideModeEnabled ? theme.goldAccent : theme.textPrimary,
            ),
            tooltip: testState.isHideModeEnabled ? 'إلغاء إخفاء النص' : 'وضع التسميع الذاتي',
            onPressed: () => testNotifier.toggleHideMode(),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // 1. Memorization Progress & Status Banner
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: theme.surfaceColor,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: theme.goldAccent.withValues(alpha: 0.3),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'التقدم الإجمالي بالحفظ',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: theme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            '${memorizedSet.length} من ١١٤ سورة',
                            style: TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: isCurrentMemorized
                              ? Colors.green.withValues(alpha: 0.15)
                              : theme.goldAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isCurrentMemorized
                                  ? Icons.check_circle_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 16.0,
                              color: isCurrentMemorized ? Colors.green : theme.goldAccent,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              isCurrentMemorized ? 'تم الحفظ بنجاح' : 'قيد الحفظ والتكرار',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.bold,
                                color: isCurrentMemorized ? Colors.green : theme.goldAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.0),
                    child: LinearProgressIndicator(
                      value: memorizedSet.length / 114.0,
                      backgroundColor: theme.borderColor,
                      valueColor: AlwaysStoppedAnimation<Color>(theme.goldAccent),
                      minHeight: 6.0,
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(memorizedSurahsProvider.notifier)
                            .toggleMemorized(selectedSurahNumber);
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isCurrentMemorized ? Colors.red.withValues(alpha: 0.5) : theme.goldAccent,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                      ),
                      icon: Icon(
                        isCurrentMemorized ? Icons.remove_circle_outline_rounded : Icons.check_circle_outline_rounded,
                        color: isCurrentMemorized ? Colors.red : theme.goldAccent,
                        size: 18.0,
                      ),
                      label: Text(
                        isCurrentMemorized ? 'إزالة السورة من المحفوظات' : 'تمييز هذه السورة كمحفوظة',
                        style: TextStyle(
                          color: isCurrentMemorized ? Colors.red : theme.goldAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Surah Quick Selector Carousel
          SliverToBoxAdapter(
            child: surahListAsync.when(
              data: (surahs) => SizedBox(
                height: 54.0,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: surahs.length,
                  itemBuilder: (context, index) {
                    final surah = surahs[index];
                    final isSelected = surah.number == selectedSurahNumber;
                    final isMemorized = memorizedSet.contains(surah.number);

                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        avatar: isMemorized
                            ? const Icon(Icons.check_circle, size: 16, color: Colors.green)
                            : null,
                        label: Text('${surah.number}. ${surah.nameArabic}'),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : theme.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13.0,
                        ),
                        selectedColor: Theme.of(context).colorScheme.primary,
                        backgroundColor: theme.cardColor,
                        side: BorderSide(
                          color: isSelected ? theme.goldAccent : theme.borderColor,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        onSelected: (_) {
                          testNotifier.setSelectedSurah(surah.number);
                        },
                      ),
                    );
                  },
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12.0)),

          // 3. Self-Testing & Audio Loop Controls Bar
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: theme.borderColor),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.remove_red_eye_rounded, size: 20, color: theme.goldAccent),
                      const SizedBox(width: 8),
                      Text(
                        'وضع إخفاء النص للتسميع',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Switch.adaptive(
                        value: testState.isHideModeEnabled,
                        activeTrackColor: theme.goldAccent,
                        onChanged: (_) => testNotifier.toggleHideMode(),
                      ),
                    ],
                  ),
                  if (testState.isHideModeEnabled) ...[
                    const Divider(),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            versesAsync.whenData((verses) {
                              testNotifier.revealAll(verses.map((v) => v.ayahNumber).toList());
                            });
                          },
                          icon: const Icon(Icons.visibility_rounded, size: 16),
                          label: const Text('كشف الكل'),
                          style: TextButton.styleFrom(foregroundColor: theme.goldAccent),
                        ),
                        TextButton.icon(
                          onPressed: () => testNotifier.hideAll(),
                          icon: const Icon(Icons.visibility_off_rounded, size: 16),
                          label: const Text('إخفاء الكل'),
                          style: TextButton.styleFrom(foregroundColor: theme.textSecondary),
                        ),
                        const Spacer(),
                        PopupMenuButton<int>(
                          initialValue: testState.audioLoopCount,
                          onSelected: (val) => testNotifier.setAudioLoopCount(val),
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 1, child: Text('تكرار التلاوة: ١×')),
                            PopupMenuItem(value: 3, child: Text('تكرار التلاوة: ٣×')),
                            PopupMenuItem(value: 5, child: Text('تكرار التلاوة: ٥×')),
                            PopupMenuItem(value: 999, child: Text('تكرار مستمر 🔁')),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: theme.goldAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.repeat_rounded, size: 16, color: theme.goldAccent),
                                const SizedBox(width: 4),
                                Text(
                                  testState.audioLoopCount == 999
                                      ? 'تكرار: ♾️'
                                      : 'تكرار: ${testState.audioLoopCount}×',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: theme.goldAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16.0)),

          // 4. Verses List (Normal vs Hidden Test Mode)
          surahAsync.when(
            data: (surah) {
              if (surah == null) return const SliverToBoxAdapter(child: SizedBox.shrink());

              return versesAsync.when(
                data: (verses) {
                  return SliverPadding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == 0) {
                            return BasmalahBanner(surahNumber: surah.number);
                          }

                          final ayah = verses[index - 1];
                          final isRevealed = testState.revealedAyahs.contains(ayah.ayahNumber);
                          final isHiddenMode = testState.isHideModeEnabled;

                          if (isHiddenMode && !isRevealed) {
                            // Hidden Ayah Card Placeholder
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(14.0),
                                border: Border.all(
                                  color: theme.goldAccent.withValues(alpha: 0.4),
                                  width: 1.0,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => testNotifier.toggleAyahReveal(ayah.ayahNumber),
                                borderRadius: BorderRadius.circular(14.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 4.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: theme.goldAccent.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(8.0),
                                          ),
                                          child: Text(
                                            'آية ${ayah.ayahNumber}',
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.bold,
                                              color: theme.goldAccent,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.play_circle_fill_rounded,
                                            color: theme.goldAccent,
                                            size: 22,
                                          ),
                                          tooltip: 'استماع للآية للتأكد',
                                          onPressed: () {
                                            ref.read(audioPlayerProvider.notifier).playAyah(
                                                  surahNumber: ayah.surahNumber,
                                                  surahName: surah.nameArabic,
                                                  ayahNumber: ayah.ayahNumber,
                                                  totalAyahs: surah.ayahCount,
                                                );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12.0),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                                      decoration: BoxDecoration(
                                        color: theme.backgroundColor.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(10.0),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.visibility_off_outlined,
                                            color: theme.goldAccent.withValues(alpha: 0.7),
                                            size: 28,
                                          ),
                                          const SizedBox(height: 8.0),
                                          Text(
                                            'انقر هنا لكشف الآية والتأكد من التسميع',
                                            style: TextStyle(
                                              fontSize: 13.0,
                                              color: theme.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          // Revealed or Normal Ayah Card
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                            decoration: BoxDecoration(
                              color: isHiddenMode && isRevealed
                                  ? Colors.green.withValues(alpha: 0.08)
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(14.0),
                              border: Border.all(
                                color: isHiddenMode && isRevealed
                                    ? Colors.green
                                    : theme.borderColor,
                                width: isHiddenMode && isRevealed ? 1.5 : 1.0,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0,
                                          vertical: 4.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.goldAccent.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8.0),
                                        ),
                                        child: Text(
                                          'آية ${ayah.ayahNumber}',
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            fontWeight: FontWeight.bold,
                                            color: theme.goldAccent,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: Icon(
                                              Icons.play_circle_fill_rounded,
                                              color: theme.goldAccent,
                                              size: 22,
                                            ),
                                            tooltip: 'استماع للآية',
                                            onPressed: () {
                                              ref.read(audioPlayerProvider.notifier).playAyah(
                                                    surahNumber: ayah.surahNumber,
                                                    surahName: surah.nameArabic,
                                                    ayahNumber: ayah.ayahNumber,
                                                    totalAyahs: surah.ayahCount,
                                                  );
                                            },
                                          ),
                                          if (isHiddenMode)
                                            IconButton(
                                              icon: const Icon(
                                                Icons.visibility_off_rounded,
                                                color: Colors.grey,
                                                size: 20,
                                              ),
                                              tooltip: 'إعادة الإخفاء',
                                              onPressed: () {
                                                testNotifier.toggleAyahReveal(ayah.ayahNumber);
                                              },
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12.0),
                                  Container(
                                    width: double.infinity,
                                    alignment: Alignment.centerRight,
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: QuranTextCleaner.formatVerseText(surahNumber: ayah.surahNumber, ayahNumber: ayah.ayahNumber, text: ayah.textUthmani),
                                            style: AppTypography.uthmaniStyle(
                                              fontSize: 24.0,
                                              color: theme.textPrimary,
                                              height: 2.1,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ayah.ayahEndSymbol,
                                            style: TextStyle(
                                              fontSize: 20.0,
                                              color: theme.goldAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textDirection: TextDirection.rtl,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: verses.length + 1,
                      ),
                    ),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, __) => SliverFillRemaining(
                  child: Center(child: Text('خطأ في تحميل الآيات: $err')),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, __) => SliverFillRemaining(
              child: Center(child: Text('خطأ: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
