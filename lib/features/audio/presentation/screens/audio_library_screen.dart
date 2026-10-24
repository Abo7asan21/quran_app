import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../domain/entities/reciter.dart';
import '../providers/audio_player_notifier.dart';
import '../widgets/surah_download_button.dart';

class AudioLibraryScreen extends ConsumerStatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  ConsumerState<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends ConsumerState<AudioLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final surahListAsync = ref.watch(surahListProvider);
    final audioState = ref.watch(audioPlayerProvider);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'التلاوات القرآنية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: [
          // 0. Reels Feature Banner Shortcut
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.goldAccent.withValues(alpha: 0.2),
                      theme.cardColor,
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: theme.goldAccent.withValues(alpha: 0.4)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.goldAccent.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Text('🎥', style: TextStyle(fontSize: 20)),
                  ),
                  title: Text(
                    'ريلز التلاوات القرآنية',
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary, fontSize: 14),
                  ),
                  subtitle: Text(
                    'تلاوات مرئية خاشعة ومميزة لأشهر القراء',
                    style: TextStyle(fontSize: 11, color: theme.textSecondary),
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => context.push('/reels'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.goldAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    child: const Text('مشاهدة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
          ),
          // 1. Reciter Selector Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'اختر القارئ',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: theme.textPrimary,
                          ),
                        ),
                        Text(
                          '${Reciter.defaultReciters.length} قُرّاء',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: theme.goldAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  SizedBox(
                    height: 90.0,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      scrollDirection: Axis.horizontal,
                      itemCount: Reciter.defaultReciters.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 10.0),
                      itemBuilder: (context, index) {
                        final reciter = Reciter.defaultReciters[index];
                        final isSelected = audioState.currentReciter.id == reciter.id;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              ref.read(audioPlayerProvider.notifier).changeReciter(reciter);
                            },
                            borderRadius: BorderRadius.circular(16.0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 140.0,
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.goldAccent.withValues(alpha: 0.15)
                                    : theme.cardColor,
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: isSelected ? theme.goldAccent : theme.borderColor,
                                  width: isSelected ? 2.0 : 1.0,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: isSelected
                                            ? theme.goldAccent
                                            : theme.borderColor,
                                        child: Icon(
                                          Icons.person_rounded,
                                          size: 16,
                                          color: isSelected
                                              ? Colors.white
                                              : theme.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (isSelected)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 16,
                                          color: theme.goldAccent,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8.0),
                                  Text(
                                    reciter.nameArabic,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: theme.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Search Field
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value.trim()),
                decoration: InputDecoration(
                  hintText: 'البحث عن سورة للتلاوة...',
                  hintStyle: TextStyle(color: theme.textSecondary.withValues(alpha: 0.7)),
                  prefixIcon: Icon(Icons.search_rounded, color: theme.goldAccent),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: theme.cardColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0),
                    borderSide: BorderSide(color: theme.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0),
                    borderSide: BorderSide(color: theme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.0),
                    borderSide: BorderSide(color: theme.goldAccent, width: 1.5),
                  ),
                ),
              ),
            ),
          ),

          // 3. Surah Audio List Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'سور القرآن الكريم',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ),
          ),

          // 4. Surah List
          surahListAsync.when(
            data: (surahs) {
              final filteredSurahs = surahs.where((surah) {
                if (_searchQuery.isEmpty) return true;
                return surah.nameArabic.contains(_searchQuery) ||
                    surah.nameEnglish.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    surah.number.toString() == _searchQuery;
              }).toList();

              if (filteredSurahs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text('لم يتم العثور على سورة بهذا الاسم'),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.only(bottom: 24.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final surah = filteredSurahs[index];
                      final isCurrentSurahPlaying = audioState.hasActiveAudio &&
                          audioState.currentSurahNumber == surah.number;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: isCurrentSurahPlaying
                              ? theme.goldAccent.withValues(alpha: 0.1)
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(
                            color: isCurrentSurahPlaying
                                ? theme.goldAccent
                                : theme.borderColor,
                            width: isCurrentSurahPlaying ? 1.5 : 1.0,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
                          leading: Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: theme.goldAccent.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${surah.number}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: theme.goldAccent,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                surah.nameArabic,
                                style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                  color: theme.textPrimary,
                                ),
                              ),
                              if (isCurrentSurahPlaying) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: theme.goldAccent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'جاري التشغيل',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} • ${surah.ayahCount} آية',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: theme.textSecondary,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SurahDownloadButton(
                                surahNumber: surah.number,
                                surahName: surah.nameArabic,
                                reciter: audioState.currentReciter,
                              ),
                              IconButton(
                                icon: Icon(
                                  isCurrentSurahPlaying && audioState.isPlaying
                                      ? Icons.pause_circle_filled_rounded
                                      : Icons.play_circle_fill_rounded,
                                  size: 32.0,
                                  color: isCurrentSurahPlaying
                                      ? theme.goldAccent
                                      : theme.goldAccent.withValues(alpha: 0.8),
                                ),
                                tooltip: 'تشغيل تلاوة سورة ${surah.nameArabic}',
                                onPressed: () {
                                  if (isCurrentSurahPlaying) {
                                    ref.read(audioPlayerProvider.notifier).togglePlayPause();
                                  } else {
                                    ref.read(audioPlayerProvider.notifier).playSurah(
                                          surahNumber: surah.number,
                                          surahName: surah.nameArabic,
                                          totalAyahs: surah.ayahCount,
                                        );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: filteredSurahs.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => SliverFillRemaining(
              child: Center(child: Text('خطأ في تحميل قائمة السور: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
