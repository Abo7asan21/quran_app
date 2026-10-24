import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../domain/models/mushaf_reading_mode.dart';
import '../providers/mushaf_providers.dart';

class MushafReadingSettingsSheet extends ConsumerWidget {
  final ValueChanged<int> onJumpToPage;
  final VoidCallback onOpenRandomLocation;

  const MushafReadingSettingsSheet({
    super.key,
    required this.onJumpToPage,
    required this.onOpenRandomLocation,
  });

  void _showDirectPageDialog(BuildContext context, int currentPage) {
    final textController = TextEditingController(text: '$currentPage');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('انتقال إلى صفحة', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: textController,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: const InputDecoration(
            hintText: 'أدخل رقم الصفحة (1 - 604)',
            hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              final page = int.tryParse(textController.text.trim());
              if (page != null && page >= 1 && page <= 604) {
                Navigator.pop(ctx);
                Navigator.pop(context);
                onJumpToPage(page);
              }
            },
            child: const Text('انتقال'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final settings = ref.watch(mushafSettingsProvider);
    final notifier = ref.read(mushafSettingsProvider.notifier);
    final currentPage = ref.watch(mushafCurrentPageProvider);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.90),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Title
                  Center(
                    child: Text(
                      'إعدادات القراءة والمصحف',
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // 1. Reading Mode Selector (Segmented)
                  const Text(
                    'نمط القراءة',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8.0),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      children: MushafReadingMode.values.map((mode) {
                        final isSelected = settings.readingMode == mode;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => notifier.setReadingMode(mode),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10.0),
                              decoration: BoxDecoration(
                                color: isSelected ? theme.goldAccent : Colors.transparent,
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Text(
                                mode.shortTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.black : Colors.white70,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16.0),
                  const Divider(color: Colors.white12),

                  // 2. Continuous Text Option (Persistent Setting)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: theme.goldAccent,
                    title: const Text(
                      'نص متتابع — الآيات بجانب بعضها',
                      style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      settings.isContinuousText
                          ? 'عرض الآيات متصلة كفقرة انسيابية مع فواصل مزخرفة'
                          : 'بدء كل آية في سطر مستقل',
                      style: const TextStyle(color: Colors.white60, fontSize: 12.0),
                    ),
                    value: settings.isContinuousText,
                    onChanged: (_) => notifier.toggleContinuousText(),
                  ),

                  const Divider(color: Colors.white12),

                  // 3. Text Size Slider (22 - 52)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'حجم خط القرآن',
                        style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${settings.fontSize.round()} نقطة',
                        style: TextStyle(color: theme.goldAccent, fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: theme.goldAccent,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: theme.goldAccent,
                      overlayColor: theme.goldAccent.withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      min: 22.0,
                      max: 52.0,
                      divisions: 15,
                      value: settings.fontSize,
                      onChanged: (val) => notifier.setFontSize(val),
                    ),
                  ),

                  const Divider(color: Colors.white12),

                  // 4. English Translation (Pickthall)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: theme.goldAccent,
                    title: const Text(
                      'عرض الترجمة الإنجليزية (Pickthall)',
                      style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'ترجمة محمد مارمادوك بيكثال للإنجليزية',
                      style: TextStyle(color: Colors.white60, fontSize: 12.0),
                    ),
                    value: settings.showTranslation,
                    onChanged: (_) => notifier.toggleTranslation(),
                  ),

                  const Divider(color: Colors.white12),

                  // 5. Keep Screen Awake & Focus Mode
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: theme.goldAccent,
                    title: const Text(
                      'إبقاء الشاشة مضاءة أثناء القراءة',
                      style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    value: settings.keepScreenAwake,
                    onChanged: (_) => notifier.toggleKeepAwake(),
                  ),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: theme.goldAccent,
                    title: const Text(
                      'وضع التركيز (إخفاء أشرطة الأدوات)',
                      style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    value: settings.isFocusMode,
                    onChanged: (_) => notifier.toggleFocusMode(),
                  ),

                  const SizedBox(height: 12.0),

                  // 6. Navigation Actions: Go to page & Random location
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: theme.goldAccent.withValues(alpha: 0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.numbers_rounded, size: 18),
                          label: const Text('انتقال لرقم صفحة', style: TextStyle(fontSize: 12.5)),
                          onPressed: () => _showDirectPageDialog(context, currentPage),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.goldAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          label: const Text('موضع عشوائي', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            Navigator.pop(context);
                            onOpenRandomLocation();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
