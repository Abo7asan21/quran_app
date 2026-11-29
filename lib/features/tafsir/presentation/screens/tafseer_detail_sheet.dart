import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../domain/models/tafseer_book.dart';
import '../providers/tafsir_providers.dart';

/// Comprehensive 100% Offline Tafseer Reader Sheet
/// Featuring 8 classical and contemporary Shia & comprehensive tafseer works.
class TafseerDetailSheet extends ConsumerStatefulWidget {
  final Ayah initialAyah;
  final String surahName;
  final List<Ayah>? pageAyahs;
  final ValueChanged<Ayah>? onAyahChanged;

  const TafseerDetailSheet({
    super.key,
    required this.initialAyah,
    required this.surahName,
    this.pageAyahs,
    this.onAyahChanged,
  });

  /// Static helper to display the sheet modal adaptively (Sheet on Phone, Dialog on Tablet)
  static Future<void> show(
    BuildContext context, {
    required Ayah ayah,
    required String surahName,
    List<Ayah>? pageAyahs,
    ValueChanged<Ayah>? onAyahChanged,
  }) {
    return showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      maxWidth: 680,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TafseerDetailSheet(
        initialAyah: ayah,
        surahName: surahName,
        pageAyahs: pageAyahs,
        onAyahChanged: onAyahChanged,
      ),
    );
  }

  @override
  ConsumerState<TafseerDetailSheet> createState() => _TafseerDetailSheetState();
}

class _TafseerDetailSheetState extends ConsumerState<TafseerDetailSheet> {
  late Ayah _currentAyah;
  late String _currentSurahName;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSearchBar = false;
  bool _showFontSlider = false;

  @override
  void initState() {
    super.initState();
    _currentAyah = widget.initialAyah;
    _currentSurahName = widget.surahName;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onAyahSelected(Ayah newAyah) {
    setState(() {
      _currentAyah = newAyah;
    });
    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    widget.onAyahChanged?.call(newAyah);
  }

  void _copyTafseer(String bookTitle, String author, String tafseerText) {
    final buffer = StringBuffer()
      ..writeln('﴿ ${_currentAyah.textUthmani} ﴾')
      ..writeln('سورة $_currentSurahName — آية ${_currentAyah.ayahNumber}')
      ..writeln('────────────────────')
      ..writeln('المصدر: $bookTitle')
      ..writeln('المؤلف: $author')
      ..writeln('────────────────────')
      ..writeln(tafseerText)
      ..writeln()
      ..writeln('تطبيق آيات — القرآن الكريم والعترة الطاهرة');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text('تم نسخ تفسير $bookTitle بنجاح'),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareTafseer(String bookTitle, String author, String tafseerText) {
    final buffer = StringBuffer()
      ..writeln('﴿ ${_currentAyah.textUthmani} ﴾')
      ..writeln('سورة $_currentSurahName — آية ${_currentAyah.ayahNumber}')
      ..writeln()
      ..writeln('تفسير: $bookTitle ($author)')
      ..writeln()
      ..writeln(tafseerText)
      ..writeln()
      ..writeln('تطبيق آيات — القرآن الكريم والعترة الطاهرة');

    Share.share(buffer.toString(), subject: 'تفسير سورة $_currentSurahName آية ${_currentAyah.ayahNumber}');
  }

  List<TextSpan> _buildHighlightedSpans(
    String fullText,
    String query,
    TextStyle normalStyle,
    TextStyle highlightStyle,
  ) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty || cleanQuery.length < 2) {
      return [TextSpan(text: fullText, style: normalStyle)];
    }

    final spans = <TextSpan>[];
    int start = 0;
    final lowerText = fullText.toLowerCase();
    final lowerQuery = cleanQuery.toLowerCase();

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        if (start < fullText.length) {
          spans.add(TextSpan(text: fullText.substring(start), style: normalStyle));
        }
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: fullText.substring(start, index), style: normalStyle));
      }

      spans.add(TextSpan(
        text: fullText.substring(index, index + cleanQuery.length),
        style: highlightStyle,
      ));

      start = index + cleanQuery.length;
    }

    return spans;
  }

  int _countOccurrences(String fullText, String query) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty || cleanQuery.length < 2) return 0;
    int count = 0;
    int start = 0;
    final lower = fullText.toLowerCase();
    while ((start = lower.indexOf(cleanQuery, start)) != -1) {
      count++;
      start += cleanQuery.length;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final selectedBookId = ref.watch(selectedTafseerBookIdProvider);
    final selectedBook = TafseerBook.getById(selectedBookId);
    final fontSize = ref.watch(tafseerFontSizeProvider);
    final searchQuery = ref.watch(tafseerSearchQueryProvider);

    // Watch all verses in this surah for sequential next/prev navigation
    final surahVersesAsync = ref.watch(surahVersesProvider(_currentAyah.surahNumber));
    final versesList = surahVersesAsync.valueOrNull ?? widget.pageAyahs ?? [_currentAyah];

    // Find current index in surah verses
    final currentIndex = versesList.indexWhere((a) => a.ayahNumber == _currentAyah.ayahNumber);
    final hasPrev = currentIndex > 0;
    final hasNext = currentIndex != -1 && currentIndex < (versesList.length - 1);

    // Query tafseer for current book and current verse (only active if downloaded)
    final tafseerAsync = ref.watch(
      tafseerQueryProvider((
        bookId: selectedBookId,
        surah: _currentAyah.surahNumber,
        ayah: _currentAyah.ayahNumber,
      )),
    );

    final isTablet = context.isTablet;
    final borderRadius = isTablet
        ? BorderRadius.circular(24.0)
        : const BorderRadius.vertical(top: Radius.circular(26.0));
    final sheetHeight = isTablet
        ? MediaQuery.sizeOf(context).height * 0.84
        : MediaQuery.sizeOf(context).height * 0.88;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          height: sheetHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.94),
            borderRadius: borderRadius,
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              // 1. Top Drag Handle (Mobile only)
              if (!isTablet)
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 46,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                )
              else
                const SizedBox(height: 12),

              // 2. Header Bar (Surah Name, Ayah Number & Reading Controls)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                child: Row(
                  children: [
                    // Surah & Ayah title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_stories_rounded, color: theme.goldAccent, size: 17),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'سورة $_currentSurahName — آية ${_currentAyah.ayahNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.bold,
                                    color: theme.goldAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            selectedBook.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),

                    // Controls: In-text Search toggle
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(5),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      icon: Icon(
                        _showSearchBar ? Icons.search_off_rounded : Icons.search_rounded,
                        color: _showSearchBar || searchQuery.isNotEmpty ? Colors.amber : Colors.white70,
                        size: 20,
                      ),
                      tooltip: 'البحث في نص التفسير',
                      onPressed: () {
                        setState(() {
                          _showSearchBar = !_showSearchBar;
                          if (!_showSearchBar) {
                            _searchController.clear();
                            ref.read(tafseerSearchQueryProvider.notifier).state = '';
                          }
                        });
                      },
                    ),

                    // Controls: Font Size Slider toggle
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(5),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      icon: Icon(
                        Icons.format_size_rounded,
                        color: _showFontSlider ? theme.goldAccent : Colors.white70,
                        size: 20,
                      ),
                      tooltip: 'حجم الخط',
                      onPressed: () {
                        setState(() {
                          _showFontSlider = !_showFontSlider;
                        });
                      },
                    ),

                    // Controls: Copy
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(5),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: Colors.white70,
                        size: 19,
                      ),
                      tooltip: 'نسخ التفسير',
                      onPressed: () {
                        final text = tafseerAsync.valueOrNull ?? '';
                        if (text.isNotEmpty) {
                          _copyTafseer(selectedBook.title, selectedBook.author, text);
                        }
                      },
                    ),

                    // Controls: Share
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(5),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      icon: const Icon(
                        Icons.share_rounded,
                        color: Colors.white70,
                        size: 19,
                      ),
                      tooltip: 'مشاركة التفسير',
                      onPressed: () {
                        final text = tafseerAsync.valueOrNull ?? '';
                        if (text.isNotEmpty) {
                          _shareTafseer(selectedBook.title, selectedBook.author, text);
                        }
                      },
                    ),

                    // Close Button
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(5),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      icon: const Icon(Icons.close_rounded, color: Colors.white60, size: 21),
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Optional Collapsible Font Size Controller Bar
              if (_showFontSlider)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: theme.goldAccent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'حجم الخط:',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.remove_rounded, color: Colors.white70, size: 18),
                        onPressed: () {
                          if (fontSize > 14.0) {
                            ref.read(tafseerFontSizeProvider.notifier).state = fontSize - 1.0;
                          }
                        },
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: theme.goldAccent,
                            thumbColor: theme.goldAccent,
                            inactiveTrackColor: Colors.white24,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            trackHeight: 3,
                          ),
                          child: SizedBox(
                            height: 28.0,
                            child: Slider(
                              value: fontSize,
                              min: 14.0,
                              max: 28.0,
                              onChanged: (val) {
                                ref.read(tafseerFontSizeProvider.notifier).state = val;
                              },
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add_rounded, color: Colors.white70, size: 18),
                        onPressed: () {
                          if (fontSize < 28.0) {
                            ref.read(tafseerFontSizeProvider.notifier).state = fontSize + 1.0;
                          }
                        },
                      ),
                      Text(
                        '${fontSize.toInt()} نقطة',
                        style: TextStyle(color: theme.goldAccent, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

              // Optional Collapsible In-Text Search Bar
              if (_showSearchBar)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(color: Colors.white, fontSize: 13.5),
                          decoration: const InputDecoration(
                            hintText: 'ابحث عن كلمة داخل نص التفسير...',
                            hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                          onChanged: (val) {
                            ref.read(tafseerSearchQueryProvider.notifier).state = val;
                          },
                        ),
                      ),
                      if (searchQuery.isNotEmpty) ...[
                        Builder(
                          builder: (ctx) {
                            final rawText = tafseerAsync.valueOrNull ?? '';
                            final count = _countOccurrences(rawText, searchQuery);
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: count > 0 ? Colors.amber.withValues(alpha: 0.2) : Colors.white12,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                count > 0 ? '$count مطابقة' : 'لا يوجد',
                                style: TextStyle(
                                  color: count > 0 ? Colors.amberAccent : Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.clear_rounded, color: Colors.white60, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(tafseerSearchQueryProvider.notifier).state = '';
                          },
                        ),
                      ],
                    ],
                  ),
                ),

              // 3. Highlighted Arabic Ayah Text in Soft Gold Card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.goldAccent.withValues(alpha: 0.16),
                      theme.goldAccent.withValues(alpha: 0.07),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(
                    color: theme.goldAccent.withValues(alpha: 0.45),
                    width: 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  _currentAyah.textUthmani,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uthmaniStyle(
                    fontSize: 18.0,
                    color: Colors.white,
                    height: 2.0,
                  ),
                ),
              ),

              // 4. Horizontal Scrollable Books Chips (All 8 Books)
              Container(
                height: 48,
                margin: const EdgeInsets.only(top: 4.0, bottom: 4.0),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    canvasColor: Colors.transparent,
                    chipTheme: ChipThemeData(
                      backgroundColor: const Color(0xFF2A2A2A),
                      selectedColor: const Color(0xFF1B5E46),
                      surfaceTintColor: Colors.transparent,
                      disabledColor: const Color(0xFF2A2A2A),
                      elevation: 0,
                      pressElevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: TafseerBook.allBooks.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final book = TafseerBook.allBooks[index];
                      final isSelected = book.id == selectedBookId;

                      return ChoiceChip(
                        label: Text(book.shortTitle),
                        selected: isSelected,
                        showCheckmark: false,
                        backgroundColor: const Color(0xFF2A2A2A),
                        selectedColor: const Color(0xFF1B5E46),
                        surfaceTintColor: Colors.transparent,
                        color: WidgetStateProperty.resolveWith<Color>((states) {
                          if (states.contains(WidgetState.selected)) {
                            return const Color(0xFF1B5E46);
                          }
                          return const Color(0xFF2A2A2A);
                        }),
                        elevation: isSelected ? 3 : 0,
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFFC9A84C) // Gold border
                              : Colors.white24,
                          width: isSelected ? 1.4 : 1.0,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 14.0,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: Colors.white,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            ref.read(selectedTafseerBookIdProvider.notifier).state = book.id;
                          }
                        },
                      );
                    },
                  ),
                ),
              ),

              const Divider(height: 1, color: Colors.white10),

              // 5. Tafseer Body Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Book Info Header Card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.menu_book_rounded, color: theme.goldAccent, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedBook.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.0,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'المؤلف: ${selectedBook.author}',
                                    style: TextStyle(
                                      color: theme.goldAccent.withValues(alpha: 0.9),
                                      fontSize: 12.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: theme.goldAccent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: theme.goldAccent.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.offline_pin_rounded, color: theme.goldAccent, size: 13),
                                  const SizedBox(width: 4),
                                  Text(
                                    'متاح بدون إنترنت',
                                    style: TextStyle(
                                      color: theme.goldAccent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14.0),

                      tafseerAsync.when(
                        data: (content) {
                          if (content.isEmpty) {
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 24.0),
                              padding: const EdgeInsets.all(20.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: theme.goldAccent.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_stories_outlined,
                                    color: theme.goldAccent,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'لم يتم إدراج تفسير هذه السورة في «${selectedBook.title}» بعد. يمكنك الاطلاع على «التفسير الميسر» ريثما تكتمل إضافة بقية السور.',
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.rtl,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14.5,
                                      height: 1.8,
                                    ),
                                  ),
                                  if (selectedBookId != 'muyassar') ...[
                                    const SizedBox(height: 16),
                                    OutlinedButton.icon(
                                      icon: const Icon(Icons.menu_book_rounded, size: 16),
                                      label: const Text('عرض التفسير الميسر'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: theme.goldAccent,
                                        side: BorderSide(
                                          color: theme.goldAccent.withValues(alpha: 0.6),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                      ),
                                      onPressed: () {
                                        ref
                                            .read(selectedTafseerBookIdProvider.notifier)
                                            .state = 'muyassar';
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }

                          final normalStyle = AppTypography.tafsirStyle(
                            fontSize: fontSize,
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 2.1,
                          );

                          final highlightStyle = normalStyle.copyWith(
                            backgroundColor: Colors.amber.withValues(alpha: 0.38),
                            color: Colors.amberAccent,
                            fontWeight: FontWeight.bold,
                          );

                          final spans = _buildHighlightedSpans(
                            content,
                            searchQuery,
                            normalStyle,
                            highlightStyle,
                          );

                          return SelectableText.rich(
                            TextSpan(children: spans),
                            textAlign: TextAlign.justify,
                            textDirection: TextDirection.rtl,
                          );
                        },
                        loading: () => Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36.0),
                            child: CircularProgressIndicator(color: theme.goldAccent),
                          ),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Text(
                            'خطأ في جلب التفسير: $err',
                            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24.0),
                    ],
                  ),
                ),
              ),

              // 6. Sticky Bottom Navigation Bar (Previous Ayah & Next Ayah)
              Container(
                padding: EdgeInsets.fromLTRB(
                  16.0,
                  10.0,
                  16.0,
                  10.0 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  border: Border(
                    top: BorderSide(color: theme.goldAccent.withValues(alpha: 0.2)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Previous Ayah (السابقة)
                    TextButton.icon(
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                      label: const Text(
                        'الآية السابقة',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: hasPrev ? theme.goldAccent : Colors.white24,
                        backgroundColor: hasPrev ? Colors.white.withValues(alpha: 0.05) : Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: hasPrev ? theme.goldAccent.withValues(alpha: 0.3) : Colors.transparent,
                          ),
                        ),
                      ),
                      onPressed: hasPrev
                          ? () {
                              final prevAyah = versesList[currentIndex - 1];
                              _onAyahSelected(prevAyah);
                            }
                          : null,
                    ),

                    // Verse counter indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        'آية ${_currentAyah.ayahNumber} من ${versesList.length}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Next Ayah (التالية)
                    TextButton.icon(
                      iconAlignment: IconAlignment.end,
                      label: const Text(
                        'الآية التالية',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                      ),
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                      style: TextButton.styleFrom(
                        foregroundColor: hasNext ? theme.goldAccent : Colors.white24,
                        backgroundColor: hasNext ? Colors.white.withValues(alpha: 0.05) : Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: hasNext ? theme.goldAccent.withValues(alpha: 0.3) : Colors.transparent,
                          ),
                        ),
                      ),
                      onPressed: hasNext
                          ? () {
                              final nextAyah = versesList[currentIndex + 1];
                              _onAyahSelected(nextAyah);
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
