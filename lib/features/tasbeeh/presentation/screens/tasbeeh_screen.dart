import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';

enum TasbeehMode {
  zahra, // 34 Allahu Akbar, 33 Alhamdulillah, 33 Subhanallah
  free,  // General Custom Dhikr
}

class TasbeehScreen extends ConsumerStatefulWidget {
  const TasbeehScreen({super.key});

  @override
  ConsumerState<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends ConsumerState<TasbeehScreen> {
  TasbeehMode _mode = TasbeehMode.zahra;

  // Tasbeeh Al-Zahra state
  int _zahraStep = 0; // 0 = Allahu Akbar (34), 1 = Alhamdulillah (33), 2 = Subhanallah (33)
  int _zahraCurrentCount = 0;

  // General Tasbeeh state
  int _freeCount = 0;
  final int _freeTarget = 100;
  String _selectedDhikr = 'اللهم صل على محمد وآل محمد';

  bool _hapticEnabled = true;

  static const List<String> _freeDhikrOptions = [
    'اللهم صل على محمد وآل محمد',
    'سبحان الله وبحمده سبحان الله العظيم',
    'لا إله إلا الله',
    'أستغفر الله ربي وأتوب إليه',
    'لا حول ولا قوة إلا بالله العلي العظيم',
    'يا صاحب الزمان أدركنا',
  ];

  static const List<Map<String, dynamic>> _zahraSteps = [
    {'title': 'اللهُ أَكْبَرُ', 'target': 34, 'subtitle': '٣٤ مرة'},
    {'title': 'الْحَمْدُ لِلَّهِ', 'target': 33, 'subtitle': '٣٣ مرة'},
    {'title': 'سُبْحَانَ اللَّهِ', 'target': 33, 'subtitle': '٣٣ مرة'},
  ];

  void _increment() {
    if (_hapticEnabled) {
      HapticFeedback.lightImpact();
    }

    if (_mode == TasbeehMode.zahra) {
      final target = _zahraSteps[_zahraStep]['target'] as int;
      if (_zahraCurrentCount + 1 < target) {
        setState(() {
          _zahraCurrentCount++;
        });
      } else {
        // Step target reached!
        if (_hapticEnabled) {
          HapticFeedback.mediumImpact();
        }

        if (_zahraStep < 2) {
          setState(() {
            _zahraStep++;
            _zahraCurrentCount = 0;
          });
        } else {
          // Completed full 100 beads of Tasbeeh Al-Zahra!
          setState(() {
            _zahraCurrentCount = target;
          });
          _showZahraCompletionDialog();
        }
      }
    } else {
      setState(() {
        _freeCount++;
      });
      if (_freeTarget > 0 && _freeCount == _freeTarget && _hapticEnabled) {
        HapticFeedback.heavyImpact();
      }
    }
  }

  void _reset() {
    setState(() {
      if (_mode == TasbeehMode.zahra) {
        _zahraStep = 0;
        _zahraCurrentCount = 0;
      } else {
        _freeCount = 0;
      }
    });
    if (_hapticEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _showZahraCompletionDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = context.quranTheme;
        return AlertDialog(
          backgroundColor: theme.surfaceColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'تقبل الله طاعتكم 🤲',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.goldAccent, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تم إتمام تسبيح الصديقة الطاهرة فاطمة الزهراء (عليها السلام) كاملاً بنجاح (١٠٠ تسبيحة).',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.textPrimary, fontSize: 14.5, height: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                '«مَا عُبِدَ اللَّهُ بِشَيْءٍ مِنَ التَّحْمِيدِ أَفْضَلَ مِنْ تَسْبِيحِ فَاطِمَةَ (ع)»\n— الإمام الصادق (ع)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 12.0,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _reset();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.goldAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                ),
                child: const Text('إعادة التسبيح', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    final int currentDisplayCount = _mode == TasbeehMode.zahra ? _zahraCurrentCount : _freeCount;
    final int currentTarget = _mode == TasbeehMode.zahra
        ? _zahraSteps[_zahraStep]['target'] as int
        : _freeTarget;

    final String activeDhikrTitle = _mode == TasbeehMode.zahra
        ? _zahraSteps[_zahraStep]['title'] as String
        : _selectedDhikr;

    final String activeDhikrSubtitle = _mode == TasbeehMode.zahra
        ? _zahraSteps[_zahraStep]['subtitle'] as String
        : 'الهدف: $currentTarget';

    // Total progress across all 100 counts in Zahra mode
    final int totalZahraBeads = (_zahraStep == 0)
        ? _zahraCurrentCount
        : (_zahraStep == 1)
            ? 34 + _zahraCurrentCount
            : 67 + _zahraCurrentCount;

    final double progressFraction = _mode == TasbeehMode.zahra
        ? (totalZahraBeads / 100.0).clamp(0.0, 1.0)
        : currentTarget > 0
            ? (_freeCount / currentTarget).clamp(0.0, 1.0)
            : 0.0;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _hapticEnabled ? Icons.vibration_rounded : Icons.smartphone_rounded,
              color: _hapticEnabled ? theme.goldAccent : theme.textSecondary,
            ),
            tooltip: 'الاهتزاز',
            onPressed: () {
              setState(() {
                _hapticEnabled = !_hapticEnabled;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: theme.textSecondary),
            tooltip: 'تصفير العداد',
            onPressed: _reset,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Mode Switcher (تسبيح الزهراء ع / التسبيح الحر)
          Container(
            margin: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: theme.borderColor.withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _mode = TasbeehMode.zahra;
                      });
                    },
                    borderRadius: BorderRadius.circular(10.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      decoration: BoxDecoration(
                        color: _mode == TasbeehMode.zahra
                            ? theme.goldAccent.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: _mode == TasbeehMode.zahra
                            ? Border.all(color: theme.goldAccent.withValues(alpha: 0.5))
                            : null,
                      ),
                      child: Text(
                        'تسبيح فاطمة الزهراء (ع)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: _mode == TasbeehMode.zahra ? FontWeight.bold : FontWeight.normal,
                          color: _mode == TasbeehMode.zahra ? theme.goldAccent : theme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4.0),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _mode = TasbeehMode.free;
                      });
                    },
                    borderRadius: BorderRadius.circular(10.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      decoration: BoxDecoration(
                        color: _mode == TasbeehMode.free
                            ? theme.goldAccent.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: _mode == TasbeehMode.free
                            ? Border.all(color: theme.goldAccent.withValues(alpha: 0.5))
                            : null,
                      ),
                      child: Text(
                        'التسبيح الحر والمفتوح',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: _mode == TasbeehMode.free ? FontWeight.bold : FontWeight.normal,
                          color: _mode == TasbeehMode.free ? theme.goldAccent : theme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Zahra 3-Step Indicator
          if (_mode == TasbeehMode.zahra)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Row(
                children: [
                  _buildZahraStepBadge(index: 0, title: 'الله أكبر (34)', active: _zahraStep == 0, theme: theme),
                  const SizedBox(width: 6),
                  _buildZahraStepBadge(index: 1, title: 'الحمد لله (33)', active: _zahraStep == 1, theme: theme),
                  const SizedBox(width: 6),
                  _buildZahraStepBadge(index: 2, title: 'سبحان الله (33)', active: _zahraStep == 2, theme: theme),
                ],
              ),
            ),

          // 2. Free Dhikr Dropdown Picker
          if (_mode == TasbeehMode.free)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                decoration: BoxDecoration(
                  color: theme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.borderColor),
                ),
                child: DropdownButton<String>(
                  value: _selectedDhikr,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  dropdownColor: theme.surfaceColor,
                  style: TextStyle(color: theme.textPrimary, fontSize: 13.5),
                  items: _freeDhikrOptions.map((dhikr) {
                    return DropdownMenuItem(
                      value: dhikr,
                      child: Text(dhikr, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedDhikr = val;
                      });
                    }
                  },
                ),
              ),
            ),

          const Spacer(),

          // 3. Active Dhikr Title & Calligraphy
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                Text(
                  activeDhikrTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.tafsirStyle(
                    fontSize: 34.0,
                    color: theme.goldAccent,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  activeDhikrSubtitle,
                  style: TextStyle(
                    fontSize: 14.0,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24.0),

          // 4. Interactive Satisfying Circular Counter
          Center(
            child: GestureDetector(
              onTap: _increment,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.surfaceColor,
                  border: Border.all(
                    color: theme.goldAccent.withValues(alpha: 0.5),
                    width: 4.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.goldAccent.withValues(alpha: 0.15),
                      blurRadius: 28,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Circular Progress Track
                    SizedBox(
                      width: 216,
                      height: 216,
                      child: CircularProgressIndicator(
                        value: progressFraction,
                        strokeWidth: 6.0,
                        backgroundColor: theme.borderColor.withValues(alpha: 0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(theme.goldAccent),
                      ),
                    ),

                    // Counter Digits
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$currentDisplayCount',
                          style: TextStyle(
                            fontSize: 64.0,
                            fontWeight: FontWeight.bold,
                            color: theme.textPrimary,
                          ),
                        ),
                        Text(
                          'اضغط للتسبيح',
                          style: TextStyle(
                            fontSize: 13.0,
                            color: theme.textSecondary.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Spacer(),

          // 5. Total Session Stats Bar
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Text(
              _mode == TasbeehMode.zahra
                  ? 'إجمالي حبات التسبيح: $totalZahraBeads من ١٠٠'
                  : 'مجموع الذكر: $_freeCount',
              style: TextStyle(
                fontSize: 13.5,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZahraStepBadge({
    required int index,
    required String title,
    required bool active,
    required QuranThemeExtension theme,
  }) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          color: active ? theme.goldAccent : theme.surfaceColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? theme.goldAccent : theme.borderColor,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? Colors.black : theme.textSecondary,
          ),
        ),
      ),
    );
  }
}
