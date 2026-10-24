import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../audio/domain/entities/reciter.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../domain/models/playback_range.dart';
import '../providers/mushaf_providers.dart';

class MushafRangePlaybackSheet extends ConsumerStatefulWidget {
  final int initialSurah;
  final String initialSurahName;
  final int initialAyah;

  const MushafRangePlaybackSheet({
    super.key,
    required this.initialSurah,
    required this.initialSurahName,
    required this.initialAyah,
  });

  @override
  ConsumerState<MushafRangePlaybackSheet> createState() => _MushafRangePlaybackSheetState();
}

class _MushafRangePlaybackSheetState extends ConsumerState<MushafRangePlaybackSheet> {
  late PlaybackEndpointType _endpointType;
  late Reciter _selectedReciter;
  int _ayahRepeat = 1;
  int _rangeRepeat = 1;
  double _speed = 1.0;
  int _pauseSeconds = 0;
  int _sleepMinutes = 0;

  static const repeatOptions = [1, 2, 3, 5, 7, 10, 15, 20, 999];
  static const speedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
  static const pauseOptions = [0, 1, 2, 3, 5, 10];
  static const sleepOptions = [0, 5, 15, 30];

  @override
  void initState() {
    super.initState();
    _endpointType = PlaybackEndpointType.endOfSurah;
    _selectedReciter = Reciter.defaultReciters.first;
  }

  void _startPlayback() {
    Navigator.pop(context);

    // Start playback with selected reciter & ayah
    ref.read(audioPlayerProvider.notifier).playAyah(
          surahNumber: widget.initialSurah,
          surahName: widget.initialSurahName,
          ayahNumber: widget.initialAyah,
          totalAyahs: 286,
          reciter: _selectedReciter,
        );

    // Reveal floating player
    ref.read(floatingPlayerVisibleProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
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
                  // Grip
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

                  Center(
                    child: Text(
                      'إعدادات التلاوة وتحديد النطاق',
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Start point info card
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_outline_rounded, color: theme.goldAccent, size: 24),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'نقطة بداية التلاوة:',
                              style: TextStyle(color: Colors.white60, fontSize: 11.5),
                            ),
                            Text(
                              'سورة ${widget.initialSurahName} — آية ${widget.initialAyah}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16.0),

                  // 1. Endpoint Selector
                  const Text(
                    'نهاية نطاق التلاوة',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8.0),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: PlaybackEndpointType.values.map((ep) {
                      final isSelected = _endpointType == ep;
                      return ChoiceChip(
                        label: Text(ep.titleArabic),
                        selected: isSelected,
                        selectedColor: theme.goldAccent,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.black : Colors.white70,
                          fontSize: 12.0,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _endpointType = ep);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16.0),
                  const Divider(color: Colors.white12),

                  // 2. Reciter Picker
                  const Text(
                    'القارئ',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8.0),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Reciter>(
                        value: _selectedReciter,
                        dropdownColor: Colors.grey[900],
                        icon: Icon(Icons.arrow_drop_down_rounded, color: theme.goldAccent),
                        isExpanded: true,
                        items: Reciter.defaultReciters.map((reciter) {
                          return DropdownMenuItem<Reciter>(
                            value: reciter,
                            child: Text(
                              reciter.nameArabic,
                              style: const TextStyle(color: Colors.white, fontSize: 13.5),
                            ),
                          );
                        }).toList(),
                        onChanged: (newReciter) {
                          if (newReciter != null) {
                            setState(() => _selectedReciter = newReciter);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16.0),
                  const Divider(color: Colors.white12),

                  // 3. Repeat Controls: Ayah Repeat & Range Repeat
                  Row(
                    children: [
                      // Ayah repeat
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'تكرار كل آية',
                              style: TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _ayahRepeat,
                                  dropdownColor: Colors.grey[900],
                                  icon: Icon(Icons.arrow_drop_down, color: theme.goldAccent),
                                  isExpanded: true,
                                  items: repeatOptions.map((n) {
                                    return DropdownMenuItem(
                                      value: n,
                                      child: Text(
                                        n == 999 ? 'بلا حدود (∞)' : '$n مرة',
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setState(() => _ayahRepeat = v ?? 1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Range repeat
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'تكرار النطاق كاملاً',
                              style: TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _rangeRepeat,
                                  dropdownColor: Colors.grey[900],
                                  icon: Icon(Icons.arrow_drop_down, color: theme.goldAccent),
                                  isExpanded: true,
                                  items: repeatOptions.map((n) {
                                    return DropdownMenuItem(
                                      value: n,
                                      child: Text(
                                        n == 999 ? 'بلا حدود (∞)' : '$n مرة',
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setState(() => _rangeRepeat = v ?? 1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16.0),

                  // 4. Playback Speed & Sleep Timer
                  Row(
                    children: [
                      // Speed
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'سرعة التلاوة',
                              style: TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<double>(
                                  value: _speed,
                                  dropdownColor: Colors.grey[900],
                                  icon: Icon(Icons.arrow_drop_down, color: theme.goldAccent),
                                  isExpanded: true,
                                  items: speedOptions.map((s) {
                                    return DropdownMenuItem(
                                      value: s,
                                      child: Text('${s}x', style: const TextStyle(color: Colors.white, fontSize: 12)),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setState(() => _speed = v ?? 1.0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Sleep Timer
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'مؤقت النوم',
                              style: TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _sleepMinutes,
                                  dropdownColor: Colors.grey[900],
                                  icon: Icon(Icons.arrow_drop_down, color: theme.goldAccent),
                                  isExpanded: true,
                                  items: sleepOptions.map((m) {
                                    return DropdownMenuItem(
                                      value: m,
                                      child: Text(
                                        m == 0 ? 'معطل' : '$m دقيقة',
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setState(() => _sleepMinutes = v ?? 0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14.0),

                  // Pause between recitations
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'فترة التوقف بين الآيات (بالثواني)',
                        style: TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _pauseSeconds,
                            dropdownColor: Colors.grey[900],
                            icon: Icon(Icons.arrow_drop_down, color: theme.goldAccent),
                            isExpanded: true,
                            items: pauseOptions.map((s) {
                              return DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s == 0 ? 'بدون توقف' : '$s ثوانٍ',
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _pauseSeconds = v ?? 0),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22.0),

                  // Start Playback Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.goldAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: const Text(
                      'بدء التلاوة بالنطاق المحدد',
                      style: TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _startPlayback,
                  ),
                  const SizedBox(height: 10.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
