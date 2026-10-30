import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/calendar/hijri_calendar_service.dart';
import '../../../../core/design_system/responsive_layout.dart';

class HijriCalendarScreen extends ConsumerStatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  ConsumerState<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends ConsumerState<HijriCalendarScreen> {
  int _selectedMonth = 1;
  int _selectedYear = 1448;
  int _selectedDay = 1;

  @override
  void initState() {
    super.initState();
    final today = ref.read(todayHijriDateProvider);
    _selectedMonth = today.month;
    _selectedYear = today.year;
    _selectedDay = today.day;
  }

  void _showDateConverterSheet(BuildContext context) {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _DateConverterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final today = ref.watch(todayHijriDateProvider);
    final currentOffset = ref.watch(hijriOffsetProvider);

    final monthName = HijriCalendarService.hijriMonthNames[_selectedMonth - 1];
    final totalDaysInMonth = HijriCalendarService.getDaysInMonth(
      _selectedYear,
      _selectedMonth,
      offsetDays: currentOffset,
    );

    // Compute Gregorian date for the currently selected day
    final safeSelectedDay = _selectedDay.clamp(1, totalDaysInMonth);
    final selectedDayGregorian = HijriCalendarService.hijriToGregorian(
      year: _selectedYear,
      month: _selectedMonth,
      day: safeSelectedDay,
      offsetDays: currentOffset,
    );
    final formattedGregorian = intl.DateFormat('d MMMM yyyy م', 'ar').format(selectedDayGregorian);
    final selectedDayWeekdayName = HijriCalendarService.arabicWeekdayNames[selectedDayGregorian.weekday] ?? '';

    // Occasion for selected day
    final selectedDayOccasion = HijriCalendarService.getOccasion(_selectedMonth, safeSelectedDay);

    // All occasions for this month
    final monthOccasions = HijriCalendarService.getOccasionsForMonth(_selectedMonth);

    // Weekday of Day 1 of selected month to align grid (Saturday = column 0 ... Friday = column 6)
    final firstDayGregorian = HijriCalendarService.hijriToGregorian(
      year: _selectedYear,
      month: _selectedMonth,
      day: 1,
      offsetDays: currentOffset,
    );
    // In our Arabic calendar: Saturday (6) is col 0, Sunday (7) is col 1, Monday (1) is col 2, ..., Friday (5) is col 6
    final int firstDayCol = (firstDayGregorian.weekday == DateTime.saturday)
        ? 0
        : (firstDayGregorian.weekday == DateTime.sunday)
            ? 1
            : firstDayGregorian.weekday + 1;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'تقويم الهادي والمناسبات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.sync_alt_rounded, color: theme.goldAccent),
            tooltip: 'محول التاريخ (هجري ⇄ ميلادي)',
            onPressed: () => _showDateConverterSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        children: [
          // 1. Today's Highlight Banner
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.surfaceColor,
                  theme.surfaceColor.withValues(alpha: 0.85),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: theme.goldAccent.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_month_rounded, color: theme.goldAccent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'تاريخ اليوم (تقويم الهادي - البحرين)',
                          style: TextStyle(
                            fontSize: 13.0,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _selectedMonth = today.month;
                          _selectedYear = today.year;
                          _selectedDay = today.day;
                        });
                      },
                      borderRadius: BorderRadius.circular(8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: theme.goldAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          'الانتقال لليوم',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Text(
                  today.formatFull(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22.0,
                    fontWeight: FontWeight.bold,
                    color: theme.goldAccent,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'الموافق: ${intl.DateFormat('EEEE، d MMMM yyyy م', 'ar').format(DateTime.now())}',
                  style: TextStyle(
                    fontSize: 13.0,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12.0),

          // 2. Date Adjustment Section (Responsive Wrap - Fix Overflow)
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(
                color: theme.borderColor.withValues(alpha: 0.7),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 18, color: theme.goldAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'معايرة بداية الشهر حسب رؤية الهلال المحلية',
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Text(
                  'يمكنك تعديل اليوم ليتطابق بدقة 100% مع إعلان ثبوت الهلال الشرعي.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 10.0),
                // Horizontal scrolling picker to guarantee 0 overflow on any screen size
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [-2, -1, 0, 1, 2].map((offset) {
                      final isSelected = currentOffset == offset;
                      final label = offset == 0
                          ? 'مطابق (0)'
                          : offset > 0
                              ? '+$offset يوم'
                              : '$offset يوم';

                      return Padding(
                        padding: const EdgeInsets.only(left: 6.0),
                        child: ChoiceChip(
                          label: Text(
                            label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.black : theme.textPrimary,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: theme.goldAccent,
                          backgroundColor: theme.backgroundColor,
                          onSelected: (_) {
                            ref.read(hijriOffsetProvider.notifier).setOffset(offset);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14.0),

          // 3. Month Navigation Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: theme.borderColor.withValues(alpha: 0.6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                  tooltip: 'الشهر السابق',
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 1) {
                        _selectedMonth = 12;
                        _selectedYear--;
                      } else {
                        _selectedMonth--;
                      }
                      _selectedDay = 1;
                    });
                  },
                ),
                Column(
                  children: [
                    Text(
                      '$monthName $_selectedYear هـ',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                    Text(
                      '($totalDaysInMonth يوماً)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                  tooltip: 'الشهر القادم',
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 12) {
                        _selectedMonth = 1;
                        _selectedYear++;
                      } else {
                        _selectedMonth++;
                      }
                      _selectedDay = 1;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10.0),

          // 4. Interactive 7-Column Month Calendar Grid
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor.withValues(alpha: 0.7)),
            ),
            child: Column(
              children: [
                // Weekday Header Row
                Row(
                  children: const [
                    'السبت',
                    'الأحد',
                    'الإثنين',
                    'الثلاثاء',
                    'الأربعاء',
                    'الخميس',
                    'الجمعة',
                  ].map((w) {
                    return Expanded(
                      child: Text(
                        w,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC5A059),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 16),

                // Days Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: firstDayCol + totalDaysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    if (index < firstDayCol) {
                      return const SizedBox.shrink(); // Empty cells before Day 1
                    }

                    final dayNumber = index - firstDayCol + 1;
                    final isToday = today.year == _selectedYear &&
                        today.month == _selectedMonth &&
                        today.day == dayNumber;
                    final isSelected = _selectedDay == dayNumber;
                    final hasOccasion = HijriCalendarService.getOccasion(_selectedMonth, dayNumber) != null;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedDay = dayNumber;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.goldAccent
                              : isToday
                                  ? theme.goldAccent.withValues(alpha: 0.2)
                                  : theme.backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? theme.goldAccent
                                : isToday
                                    ? theme.goldAccent
                                    : theme.borderColor.withValues(alpha: 0.5),
                            width: isToday || isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              '$dayNumber',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: (isSelected || isToday) ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.black : theme.textPrimary,
                              ),
                            ),
                            if (hasOccasion)
                              Positioned(
                                bottom: 3,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected ? Colors.black : theme.goldAccent,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12.0),

          // 5. Day Detail Card (Tapped Day Details)
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: selectedDayOccasion != null
                    ? (selectedDayOccasion.isCelebration ? const Color(0xFF10B981) : const Color(0xFF52525B))
                    : theme.goldAccent.withValues(alpha: 0.3),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.event_available_rounded, size: 18, color: theme.goldAccent),
                        const SizedBox(width: 8),
                        Text(
                          'تفاصيل اليوم المحدد',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      selectedDayWeekdayName,
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(
                  '$selectedDayWeekdayName، $safeSelectedDay $monthName $_selectedYear هـ',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  'الموافق ميلادياً: $formattedGregorian',
                  style: TextStyle(
                    fontSize: 13.0,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8.0),
                if (selectedDayOccasion != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: selectedDayOccasion.isCelebration
                          ? const Color(0xFF10B981).withValues(alpha: 0.12)
                          : const Color(0xFF18181B),
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(
                        color: selectedDayOccasion.isCelebration
                            ? const Color(0xFF10B981).withValues(alpha: 0.3)
                            : const Color(0xFF52525B),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        selectedDayOccasion.isCelebration
                            ? const Icon(
                                Icons.celebration_rounded,
                                size: 18,
                                color: Color(0xFF10B981),
                              )
                            : const Text('🏴', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedDayOccasion.isCelebration
                                    ? '${selectedDayOccasion.title} 🌸'
                                    : '${selectedDayOccasion.title} 🏴',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: selectedDayOccasion.isCelebration
                                      ? const Color(0xFF10B981)
                                      : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                selectedDayOccasion.description,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: theme.textSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    'لا توجد مناسبات مأثورة مسجلة في هذا اليوم المبارك.',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: theme.textSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16.0),

          // 6. Complete Month Occasions List (ALWAYS VISIBLE)
          Row(
            children: [
              Icon(Icons.history_edu_rounded, color: theme.goldAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'مناسبات أهل البيت (ع) لشهر $monthName',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),

          if (monthOccasions.isEmpty)
            Container(
              padding: const EdgeInsets.all(20.0),
              alignment: Alignment.center,
              child: Text(
                'لا توجد مناسبات مسجلة في هذا الشهر',
                style: TextStyle(color: theme.textSecondary),
              ),
            )
          else
            ...monthOccasions.map((occ) {
              final isOccToday = today.month == occ.month && today.day == occ.day;
              final isSelectedDay = _selectedMonth == occ.month && _selectedDay == occ.day;
              final badgeColor = occ.isCelebration ? const Color(0xFF10B981) : const Color(0xFF18181B);
              final badgeBorder = occ.isCelebration
                  ? const Color(0xFF10B981).withValues(alpha: 0.4)
                  : const Color(0xFF52525B);

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDay = occ.day;
                  });
                },
                borderRadius: BorderRadius.circular(14.0),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10.0),
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: theme.surfaceColor,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(
                      color: isSelectedDay
                          ? theme.goldAccent
                          : isOccToday
                              ? theme.goldAccent.withValues(alpha: 0.6)
                              : theme.borderColor.withValues(alpha: 0.6),
                      width: isSelectedDay ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: occ.isCelebration
                              ? badgeColor.withValues(alpha: 0.15)
                              : const Color(0xFF18181B),
                          shape: BoxShape.circle,
                          border: Border.all(color: badgeBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${occ.day}',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.bold,
                            color: occ.isCelebration ? badgeColor : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  occ.isCelebration ? '${occ.title} 🌸' : '${occ.title} 🏴',
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textPrimary,
                                  ),
                                ),
                                if (isOccToday) ...[
                                  const SizedBox(width: 6.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: theme.goldAccent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'اليوم',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3.0),
                            Text(
                              occ.description,
                              style: TextStyle(
                                fontSize: 12.0,
                                color: theme.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}

/// Date Converter Bottom Sheet: Hijri <-> Gregorian
class _DateConverterBottomSheet extends StatefulWidget {
  const _DateConverterBottomSheet();

  @override
  State<_DateConverterBottomSheet> createState() => _DateConverterBottomSheetState();
}

class _DateConverterBottomSheetState extends State<_DateConverterBottomSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Gregorian to Hijri state
  DateTime _selectedGregDate = DateTime.now();

  // Hijri to Gregorian state
  int _hDay = 1;
  int _hMonth = 1;
  int _hYear = 1448;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final nowHijri = HijriCalendarService.convert(DateTime.now());
    _hDay = nowHijri.day;
    _hMonth = nowHijri.month;
    _hYear = nowHijri.year;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    final convertedToHijri = HijriCalendarService.convert(_selectedGregDate);
    final convertedToGreg = HijriCalendarService.hijriToGregorian(
      year: _hYear,
      month: _hMonth,
      day: _hDay,
    );

    final isTablet = context.isTablet;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: isTablet
            ? BorderRadius.circular(24.0)
            : const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle (phones only)
          if (!isTablet) ...[
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Title
          Text(
            'محول التاريخ الشامل (هجري ⇄ ميلادي)',
            style: TextStyle(
              fontSize: 17.0,
              fontWeight: FontWeight.bold,
              color: theme.goldAccent,
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: theme.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: theme.goldAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              labelColor: Colors.black,
              unselectedLabelColor: theme.textSecondary,
              tabs: const [
                Tab(text: 'ميلادي ➔ هجري'),
                Tab(text: 'هجري ➔ ميلادي'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 250,
            child: TabBarView(
              controller: _tabController,
              children: [
                // Mode 1: Gregorian to Hijri
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedGregDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedGregDate = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.date_range_rounded),
                      label: Text(
                        'اختر التاريخ الميلادي (${intl.DateFormat('d MMMM yyyy م', 'ar').format(_selectedGregDate)})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                        foregroundColor: theme.goldAccent,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.backgroundColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.goldAccent.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          Text('التاريخ الهجري الموافق:', style: TextStyle(color: theme.textSecondary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                            convertedToHijri.formatFull(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Mode 2: Hijri to Gregorian
                Column(
                  children: [
                    Row(
                      children: [
                        // Day Picker
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _hDay.clamp(1, 30),
                            decoration: const InputDecoration(labelText: 'اليوم'),
                            items: List.generate(30, (i) => i + 1).map((d) {
                              return DropdownMenuItem(value: d, child: Text('$d'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _hDay = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Month Picker
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<int>(
                            initialValue: _hMonth,
                            decoration: const InputDecoration(labelText: 'الشهر'),
                            items: List.generate(12, (i) => i + 1).map((m) {
                              return DropdownMenuItem(
                                value: m,
                                child: Text(HijriCalendarService.hijriMonthNames[m - 1], overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _hMonth = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Year Picker
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _hYear,
                            decoration: const InputDecoration(labelText: 'السنة'),
                            items: [1446, 1447, 1448, 1449, 1450].map((y) {
                              return DropdownMenuItem(value: y, child: Text('$y'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _hYear = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.backgroundColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.goldAccent.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          Text('التاريخ الميلادي الموافق:', style: TextStyle(color: theme.textSecondary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                            intl.DateFormat('EEEE، d MMMM yyyy م', 'ar').format(convertedToGreg),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
