import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/utils/arabic_search_normalizer.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../data/duas_data.dart';
import '../../domain/entities/dua_model.dart';
import '../providers/dua_audio_notifier.dart';
import '../../../../core/audio/firebase_dua_audio_service.dart';

class _SearchMatch {
  final int paragraphIndex;
  final int matchIndexInParagraph;

  const _SearchMatch({
    required this.paragraphIndex,
    required this.matchIndexInParagraph,
  });
}

class DuaDetailScreen extends ConsumerStatefulWidget {
  final String duaId;

  const DuaDetailScreen({
    super.key,
    required this.duaId,
  });

  @override
  ConsumerState<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends ConsumerState<DuaDetailScreen> {
  late DuaItem _dua;
  double _fontSize = 22.0;

  // Dynamic reciters state from Firebase Storage
  List<DuaReciter>? _dynamicReciters;
  bool _isLoadingReciters = true;

  // Search state
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<_SearchMatch> _matches = [];
  int _currentMatchIndex = 0;

  // Paragraph keys for scrolling directly to matches
  final List<GlobalKey> _paragraphKeys = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadDua();
  }

  void _loadDua() {
    final item = DuasRepository.getById(widget.duaId);
    if (item != null) {
      _dua = item;
    } else {
      // Fallback to first available or Kumayl
      _dua = DuasRepository.allDuas.first;
    }

    _paragraphKeys.clear();
    for (int i = 0; i < _dua.paragraphs.length; i++) {
      _paragraphKeys.add(GlobalKey());
    }

    _loadCompleteText();

    // Invalidate cached empty state and force-fetch fresh files from Firebase Storage
    _fetchFreshReciters();
  }

  Future<String> loadDuaText(String duaId) async {
    try {
      return await rootBundle.loadString('assets/texts/duas/$duaId.txt');
    } catch (e) {
      // Try underscore alternative if any, or fallback
      try {
        final altId = duaId.replaceAll('-', '_');
        return await rootBundle.loadString('assets/texts/duas/$altId.txt');
      } catch (_) {
        return fallbackDefaultText(duaId);
      }
    }
  }

  String fallbackDefaultText(String duaId) {
    final item = DuasRepository.getById(duaId);
    if (item != null) {
      return item.fullContent;
    }
    return _dua.fullContent;
  }

  Future<void> _loadCompleteText() async {
    final text = await loadDuaText(widget.duaId);
    if (text.trim().isNotEmpty && mounted) {
      final rawParagraphs = text.contains('\n\n')
          ? text.split(RegExp(r'\r?\n\r?\n+'))
          : text.split(RegExp(r'\r?\n+'));
      final cleaned = rawParagraphs
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();

      if (cleaned.isNotEmpty) {
        setState(() {
          _dua = _dua.copyWith(paragraphs: cleaned);
          _paragraphKeys.clear();
          for (int i = 0; i < _dua.paragraphs.length; i++) {
            _paragraphKeys.add(GlobalKey());
          }
        });
      }
    }
  }

  Future<void> _fetchFreshReciters() async {
    if (mounted) {
      setState(() {
        _isLoadingReciters = true;
        _dynamicReciters = null;
      });
    }

    try {
      final (category, itemKey) = FirebaseDuaAudioService.resolveCategoryAndKey(
        _dua.id,
        category: _dua.category,
      );
      final firebaseItems = await FirebaseDuaAudioService().fetchDynamicReciters(
        category: category,
        itemKey: itemKey,
      );

      if (firebaseItems.isNotEmpty) {
        final freshReciters = firebaseItems.map((item) {
          final localMatch = _dua.reciters.cast<DuaReciter?>().firstWhere(
            (r) => r?.id == item.id || (r?.id == 'shahroudi' && item.id.contains('shahr')),
            orElse: () => null,
          );
          return DuaReciter(
            id: item.id,
            name: item.name,
            audioUrl: item.audioUrl,
            assetPath: item.assetPath ?? localMatch?.assetPath,
            isAvailable: true,
          );
        }).toList();

        if (mounted) {
          setState(() {
            _dynamicReciters = freshReciters;
            _isLoadingReciters = false;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint('Firebase fetch dynamic reciters error: $e');
    }

    // Fallback to bundled repository reciters if Firebase has no files or offline
    if (mounted) {
      setState(() {
        _dynamicReciters = _dua.reciters;
        _isLoadingReciters = false;
      });
    }
  }

  @override
  void didUpdateWidget(covariant DuaDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duaId != widget.duaId) {
      _loadDua();
      _onSearchChanged(_searchController.text);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        _searchController.clear();
        _matches = [];
        _currentMatchIndex = 0;
      }
    });

    if (_isSearchActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchFocusNode.requestFocus();
      });
    }
  }

  void _onSearchChanged(String query) {
    final cleanQuery = ArabicSearchNormalizer.normalize(query.trim());
    if (cleanQuery.isEmpty) {
      setState(() {
        _matches = [];
        _currentMatchIndex = 0;
      });
      return;
    }

    final queryWords = cleanQuery.split(' ').where((w) => w.isNotEmpty).toList();
    final List<_SearchMatch> found = [];

    for (int p = 0; p < _dua.paragraphs.length; p++) {
      final paragraph = _dua.paragraphs[p];
      final tokens = paragraph.split(' ');
      int matchInPara = 0;

      for (int t = 0; t < tokens.length; t++) {
        final cleanToken = ArabicSearchNormalizer.normalize(tokens[t]);
        if (cleanToken.isEmpty) continue;

        bool isMatch = false;
        if (queryWords.length == 1) {
          isMatch = cleanToken.contains(queryWords.first);
        } else {
          isMatch = cleanToken.contains(cleanQuery) || cleanQuery.contains(cleanToken);
        }

        if (isMatch) {
          found.add(_SearchMatch(
            paragraphIndex: p,
            matchIndexInParagraph: matchInPara,
          ));
          matchInPara++;
        }
      }
    }

    setState(() {
      _matches = found;
      _currentMatchIndex = found.isNotEmpty ? 0 : 0;
    });

    if (found.isNotEmpty) {
      _scrollToCurrentMatch();
    }
  }

  void _nextMatch() {
    if (_matches.isEmpty) return;
    setState(() {
      _currentMatchIndex = (_currentMatchIndex + 1) % _matches.length;
    });
    _scrollToCurrentMatch();
  }

  void _previousMatch() {
    if (_matches.isEmpty) return;
    setState(() {
      _currentMatchIndex = (_currentMatchIndex - 1 + _matches.length) % _matches.length;
    });
    _scrollToCurrentMatch();
  }

  void _scrollToCurrentMatch() {
    if (_matches.isEmpty || _currentMatchIndex >= _matches.length) return;
    final match = _matches[_currentMatchIndex];
    if (match.paragraphIndex < _paragraphKeys.length) {
      final key = _paragraphKeys[match.paragraphIndex];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final currentContext = key.currentContext;
        if (currentContext != null) {
          Scrollable.ensureVisible(
            currentContext,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
            alignment: 0.25,
          );
        }
      });
    }
  }

  void _openReciterSelector() {
    showAdaptiveModal(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _DuaReciterBottomSheet(
        dua: _dua,
        initialReciters: _dynamicReciters,
        onRefresh: _fetchFreshReciters,
      ),
    );
  }

  void _openFontSettingsSheet() {
    showAdaptiveModal(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final theme = context.quranTheme;
          final isTablet = context.isTablet;
          return Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: isTablet
                  ? BorderRadius.circular(24.0)
                  : const BorderRadius.vertical(top: Radius.circular(24.0)),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isTablet) ...[
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
                Text(
                  'حجم خط القراءة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('أ', style: TextStyle(fontSize: 16, color: theme.textSecondary)),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: theme.goldAccent,
                          inactiveTrackColor: theme.borderColor,
                          thumbColor: theme.goldAccent,
                        ),
                        child: Slider(
                          value: _fontSize,
                          min: 16.0,
                          max: 34.0,
                          divisions: 9,
                          label: '${_fontSize.toInt()} pt',
                          onChanged: (val) {
                            setSheetState(() => _fontSize = val);
                            setState(() => _fontSize = val);
                          },
                        ),
                      ),
                    ),
                    Text('أ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: theme.textPrimary)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '﴿ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴾',
                  style: GoogleFonts.amiri(
                    fontSize: _fontSize,
                    height: 2.1,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final audioState = ref.watch(duaAudioPlayerProvider);
    final activeThemeMode = ref.watch(themeModeProvider);

    ref.listen<DuaAudioState>(duaAudioPlayerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    next.errorMessage!,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFDC2626),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.surfaceColor,
        elevation: 0.5,
        leading: _isSearchActive
            ? IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: _toggleSearch,
                tooltip: 'إغلاق البحث',
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
        title: _isSearchActive
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textDirection: TextDirection.rtl,
                style: TextStyle(color: theme.textPrimary, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'ابحث داخل نص الدعاء...',
                  hintStyle: TextStyle(color: theme.textSecondary.withValues(alpha: 0.7)),
                  border: InputBorder.none,
                  hintTextDirection: TextDirection.rtl,
                ),
                onChanged: _onSearchChanged,
              )
            : Column(
                children: [
                  Text(
                    _dua.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: theme.textPrimary,
                    ),
                  ),
                  Text(
                    _dua.category,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
        centerTitle: !_isSearchActive,
        actions: _isSearchActive
            ? [
                if (_matches.isNotEmpty)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_currentMatchIndex + 1} من ${_matches.length}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: theme.goldAccent,
                        ),
                      ),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_up_rounded),
                  tooltip: 'المطابقة السابقة',
                  onPressed: _matches.isNotEmpty ? _previousMatch : null,
                ),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  tooltip: 'المطابقة التالية',
                  onPressed: _matches.isNotEmpty ? _nextMatch : null,
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    tooltip: 'مسح',
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  tooltip: 'بحث في نص الدعاء',
                  onPressed: _toggleSearch,
                ),
                IconButton(
                  icon: const Icon(Icons.format_size_rounded),
                  tooltip: 'حجم الخط',
                  onPressed: _openFontSettingsSheet,
                ),
                PopupMenuButton<AppThemeMode>(
                  icon: const Icon(Icons.palette_outlined),
                  tooltip: 'المظهر',
                  initialValue: activeThemeMode,
                  onSelected: (mode) => ref.read(themeModeProvider.notifier).setThemeMode(mode),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: AppThemeMode.light, child: Text('فاتح ☀️')),
                    const PopupMenuItem(value: AppThemeMode.sepia, child: Text('سيبيا 📜')),
                    const PopupMenuItem(value: AppThemeMode.dark, child: Text('داكن 🌙')),
                    const PopupMenuItem(value: AppThemeMode.night, child: Text('ليلي 🌌')),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  tooltip: 'نسخ نص الدعاء كاملاً',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _dua.fullContent));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ نص الدعاء كاملاً إلى الحافظة')),
                    );
                  },
                ),
              ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 900.0,
          child: Stack(
            children: [
          // Main Scrollable Reader
          ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              18.0,
              16.0,
              18.0,
              // extra bottom padding if audio dock is active
              audioState.isDockVisible ? 140.0 : 40.0,
            ),
            children: [
              // 1. Prominent "استماع للدعاء" (Play Audio) Button & Banner
              _buildAudioHeroBanner(theme, audioState),
              const SizedBox(height: 16),

              // 2. Info / Description Header
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: theme.surfaceColor,
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: theme.borderColor.withValues(alpha: 0.6)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.info_outline_rounded, color: theme.goldAccent, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dua.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. Complete Authentic Paragraphs with In-Text Search Highlights
              ...List.generate(_dua.paragraphs.length, (pIndex) {
                final paragraphText = _dua.paragraphs[pIndex];
                return Padding(
                  key: _paragraphKeys[pIndex],
                  padding: const EdgeInsets.only(bottom: 18.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                    decoration: BoxDecoration(
                      color: theme.surfaceColor.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(
                        color: theme.borderColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: _buildParagraphText(pIndex, paragraphText, theme),
                  ),
                );
              }),

              const SizedBox(height: 24),
              // Concluding ornament
              Center(
                child: Text(
                  '۞ ۞ ۞',
                  style: TextStyle(
                    fontSize: 20,
                    color: theme.goldAccent.withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),

          // Bottom Sticky Audio Player Dock
          if (audioState.isDockVisible)
            Positioned(
              left: 12,
              right: 12,
              bottom: MediaQuery.paddingOf(context).bottom + 12,
              child: SafeArea(
                top: false,
                bottom: true,
                child: _buildStickyAudioDock(theme, audioState),
              ),
            ),
        ],
      ),
    ),
  ),
);
}

  Widget _buildAudioHeroBanner(QuranThemeExtension theme, DuaAudioState audioState) {
    final isThisDuaPlaying = audioState.currentDua?.id == _dua.id && audioState.isPlaying;
    final activeReciterName = audioState.currentDua?.id == _dua.id
        ? audioState.currentReciter?.name
        : null;

    final isZiyarat = _dua.category.contains('زيار') ||
        _dua.id == 'ashura' ||
        _dua.id == 'warith' ||
        _dua.id.contains('ziyarat') ||
        _dua.id.contains('zyarat');
    final headerTitle = isZiyarat ? 'استماع للزيارة' : 'استماع للدعاء';
    final headerSubtitle = activeReciterName != null
        ? 'القارئ الحالي: $activeReciterName'
        : 'اختر القارئ';

    final effectiveReciters = _dynamicReciters ?? _dua.reciters;
    final reciterCount = effectiveReciters.length;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.goldAccent.withValues(alpha: 0.18),
            theme.surfaceColor,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.goldAccent.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.goldAccent.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _openReciterSelector,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                // Pulse or Headphones icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.goldAccent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.goldAccent.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isThisDuaPlaying ? Icons.equalizer_rounded : Icons.headphones_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            headerTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                          ),
                          if (!_isLoadingReciters && reciterCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.goldAccent.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$reciterCount قراء',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.goldAccent,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        headerSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: theme.goldAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParagraphText(int paragraphIndex, String text, QuranThemeExtension theme) {
    if (!_isSearchActive || _searchController.text.trim().isEmpty) {
      return Text(
        text,
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
        style: GoogleFonts.amiri(
          fontSize: _fontSize,
          height: 2.2,
          color: theme.textPrimary,
        ),
      );
    }

    final cleanQuery = ArabicSearchNormalizer.normalize(_searchController.text.trim());
    final tokens = text.split(' ');
    final queryWords = cleanQuery.split(' ').where((w) => w.isNotEmpty).toList();
    final List<InlineSpan> spans = [];

    int paraMatchCounter = 0;
    for (int t = 0; t < tokens.length; t++) {
      final token = tokens[t];
      final cleanToken = ArabicSearchNormalizer.normalize(token);

      bool isMatch = false;
      if (cleanToken.isNotEmpty) {
        if (queryWords.length == 1) {
          isMatch = cleanToken.contains(queryWords.first);
        } else {
          isMatch = cleanToken.contains(cleanQuery) || cleanQuery.contains(cleanToken);
        }
      }

      final suffix = (t == tokens.length - 1) ? '' : ' ';

      if (isMatch) {
        // Check if this is the active current match
        bool isCurrentActive = false;
        if (_matches.isNotEmpty && _currentMatchIndex < _matches.length) {
          final current = _matches[_currentMatchIndex];
          if (current.paragraphIndex == paragraphIndex &&
              current.matchIndexInParagraph == paraMatchCounter) {
            isCurrentActive = true;
          }
        }
        paraMatchCounter++;

        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isCurrentActive
                    ? const Color(0xFFF59E0B) // Bright Amber for active match
                    : const Color(0xFFFFD54F).withValues(alpha: 0.45), // Gold highlight
                borderRadius: BorderRadius.circular(4),
                border: isCurrentActive
                    ? Border.all(color: const Color(0xFFB45309), width: 1.2)
                    : null,
              ),
              child: Text(
                '$token$suffix',
                textDirection: TextDirection.rtl,
                style: GoogleFonts.amiri(
                  fontSize: _fontSize,
                  height: 2.2,
                  fontWeight: FontWeight.bold,
                  color: isCurrentActive ? Colors.black : theme.textPrimary,
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '$token$suffix',
            style: GoogleFonts.amiri(
              fontSize: _fontSize,
              height: 2.2,
              color: theme.textPrimary,
            ),
          ),
        );
      }
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildStickyAudioDock(QuranThemeExtension theme, DuaAudioState audioState) {
    final position = audioState.position;
    final duration = audioState.duration;
    final maxMs = duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1.0;
    final currentMs = position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

    return Material(
      elevation: 12,
      borderRadius: BorderRadius.circular(20),
      color: theme.surfaceColor,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.goldAccent.withValues(alpha: 0.45), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Row: Reciter Name, Source, Close Button
            Row(
              children: [
                // Reciter Icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.mic_rounded, color: theme.goldAccent, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    audioState.currentReciter?.name ?? 'قارئ الدعاء',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Reciter selector button
                TextButton(
                  onPressed: _openReciterSelector,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    'تغيير القارئ',
                    style: TextStyle(fontSize: 12, color: theme.goldAccent),
                  ),
                ),
                // Close button
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'إغلاق المشغل',
                  onPressed: () {
                    ref.read(duaAudioPlayerProvider.notifier).stopAndClose();
                  },
                ),
              ],
            ),

            // Progress Slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: theme.goldAccent,
                inactiveTrackColor: theme.borderColor,
                thumbColor: theme.goldAccent,
              ),
              child: Slider(
                value: currentMs,
                min: 0,
                max: maxMs,
                onChanged: (val) {
                  ref.read(duaAudioPlayerProvider.notifier).seek(
                        Duration(milliseconds: val.toInt()),
                      );
                },
              ),
            ),

            // Live Time Indicator & Playback Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Elapsed / Total Duration e.g. "14:20 / 38:50"
                  Text(
                    '${_formatDuration(position)} / ${_formatDuration(duration)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),

                  // Center Controls: Skip -10, Play/Pause, Skip +10
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Backward 10s
                      IconButton(
                        icon: const Icon(Icons.replay_10_rounded),
                        iconSize: 22,
                        tooltip: 'تأخير 10 ثوانٍ',
                        onPressed: () {
                          ref.read(duaAudioPlayerProvider.notifier).seekBackward10Seconds();
                        },
                      ),
                      const SizedBox(width: 4),
                      // Play / Pause
                      audioState.isLoading
                          ? const SizedBox(
                              width: 36,
                              height: 36,
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: theme.goldAccent,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  audioState.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                onPressed: () {
                                  ref.read(duaAudioPlayerProvider.notifier).togglePlayPause();
                                },
                              ),
                            ),
                      const SizedBox(width: 4),
                      // Forward 10s
                      IconButton(
                        icon: const Icon(Icons.forward_10_rounded),
                        iconSize: 22,
                        tooltip: 'تقديم 10 ثوانٍ',
                        onPressed: () {
                          ref.read(duaAudioPlayerProvider.notifier).seekForward10Seconds();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuaReciterBottomSheet extends ConsumerStatefulWidget {
  final DuaItem dua;
  final List<DuaReciter>? initialReciters;
  final VoidCallback? onRefresh;

  const _DuaReciterBottomSheet({
    required this.dua,
    this.initialReciters,
    this.onRefresh,
  });

  @override
  ConsumerState<_DuaReciterBottomSheet> createState() => _DuaReciterBottomSheetState();
}

class _DuaReciterBottomSheetState extends ConsumerState<_DuaReciterBottomSheet> {
  late Future<List<DuaReciterItem>> _recitersFuture;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _fetch() {
    final (category, itemKey) = FirebaseDuaAudioService.resolveCategoryAndKey(
      widget.dua.id,
      category: widget.dua.category,
    );
    _recitersFuture = FirebaseDuaAudioService().fetchDynamicReciters(
      category: category,
      itemKey: itemKey,
    );
  }

  void _retry() {
    setState(() {
      _fetch();
    });
    widget.onRefresh?.call();
  }

  Widget _buildReciterList(List<DuaReciter> reciters, QuranThemeExtension theme, DuaAudioState currentAudio) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: reciters.map((reciter) {
        final isSelected = currentAudio.currentReciter?.id == reciter.id &&
            currentAudio.currentDua?.id == widget.dua.id;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.goldAccent.withValues(alpha: 0.12)
                : theme.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? theme.goldAccent
                  : theme.borderColor.withValues(alpha: 0.6),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.goldAccent
                    : theme.goldAccent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSelected && currentAudio.isPlaying
                    ? Icons.volume_up_rounded
                    : Icons.person_rounded,
                color: isSelected ? Colors.white : theme.goldAccent,
                size: 22,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    reciter.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: theme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            trailing: isSelected && currentAudio.isLoading
                ? SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: theme.goldAccent,
                    ),
                  )
                : Icon(
                    isSelected && currentAudio.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    color: theme.goldAccent,
                    size: 34,
                  ),
            onTap: () {
              Navigator.of(context).pop();
              ref.read(duaAudioPlayerProvider.notifier).playReciter(
                    dua: widget.dua,
                    reciter: reciter,
                  );
            },
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final currentAudio = ref.watch(duaAudioPlayerProvider);
    final isTablet = context.isTablet;

    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: isTablet
            ? BorderRadius.circular(24.0)
            : const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: theme.borderColor),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isTablet) ...[
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: theme.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.goldAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.record_voice_over_rounded, color: theme.goldAccent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختر القارئ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    Text(
                      'استمع لتلاوة عطرة لـ ${widget.dua.title}',
                      style: TextStyle(fontSize: 12, color: theme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 8),

          FutureBuilder<List<DuaReciterItem>>(
            future: _recitersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                if (widget.initialReciters != null && widget.initialReciters!.isNotEmpty) {
                  return _buildReciterList(widget.initialReciters!, theme, currentAudio);
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: theme.goldAccent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'جاري فحص التلاوات الصوتية المتاحة...',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final List<DuaReciter> recitersToDisplay;
              if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                recitersToDisplay = snapshot.data!.map((item) {
                  final localMatch = widget.dua.reciters.cast<DuaReciter?>().firstWhere(
                    (r) => r?.id == item.id || (r?.id == 'shahroudi' && item.id.contains('shahr')),
                    orElse: () => null,
                  );
                  return DuaReciter(
                    id: item.id,
                    name: item.name,
                    audioUrl: item.audioUrl,
                    assetPath: item.assetPath ?? localMatch?.assetPath,
                    isAvailable: true,
                  );
                }).toList();
              } else if (widget.dua.reciters.isNotEmpty) {
                // Fallback to local / bundled assets if Firebase has no uploaded files
                recitersToDisplay = widget.dua.reciters;
              } else {
                recitersToDisplay = [];
              }

              if (recitersToDisplay.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.music_off_rounded,
                        size: 40,
                        color: theme.textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'لا توجد تسجيلات صوتية متوفرة لهذا الدعاء حالياً',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('إعادة المحاولة والتحديث'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.goldAccent,
                          side: BorderSide(color: theme.goldAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _retry,
                      ),
                    ],
                  ),
                );
              }

              return _buildReciterList(recitersToDisplay, theme, currentAudio);
            },
          ),
        ],
      ),
    );
  }
}
