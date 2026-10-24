import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../data/duas_data.dart';
import '../../domain/entities/dua_model.dart';
import 'dua_detail_screen.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'الكل';

  final List<String> _categories = [
    'الكل',
    'الأدعية المشهورة',
    'الصحيفة السجادية',
    'الزيارات المأثورة',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    const all = DuasRepository.allDuas;

    final filtered = all.where((d) {
      final matchesCategory = _selectedCategory == 'الكل' || d.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return d.title.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.surfaceColor,
        elevation: 0.5,
        title: Text(
          'الأدعية والزيارات المأثورة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: theme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: TextStyle(color: theme.textPrimary),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث في الأدعية والزيارات المباركة...',
                hintStyle: TextStyle(color: theme.textSecondary.withValues(alpha: 0.7)),
                hintTextDirection: TextDirection.rtl,
                prefixIcon: Icon(Icons.search_rounded, color: theme.goldAccent),
                filled: true,
                fillColor: theme.surfaceColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.goldAccent, width: 1.5),
                ),
              ),
            ),
          ),

          // Category Chips
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : theme.textSecondary,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: theme.goldAccent,
                  backgroundColor: theme.surfaceColor,
                  side: BorderSide(
                    color: isSelected
                        ? theme.goldAccent
                        : theme.borderColor.withValues(alpha: 0.6),
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Duas List Cards
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 54, color: theme.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد أدعية مطابقة للبحث',
                          style: TextStyle(fontSize: 15, color: theme.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 24.0),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _buildDuaCard(context, item, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuaCard(BuildContext context, DuaItem item, QuranThemeExtension theme) {
    final hasAudio = item.reciters.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: theme.borderColor.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.0),
          onTap: () => _navigateToDua(context, item.id),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Category tag & Audio badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.category,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: theme.goldAccent,
                        ),
                      ),
                    ),
                    if (hasAudio)
                      Row(
                        children: [
                          Icon(Icons.headphones_rounded, size: 14, color: theme.goldAccent),
                          const SizedBox(width: 4),
                          Text(
                            'صوت متاح (${item.reciters.length})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.goldAccent,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title & Icon
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.auto_stories_rounded, color: theme.goldAccent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              height: 1.4,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // Bottom Action: Read and Listen
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.paragraphs.length} مقاطع • النص الأصلي الكامل',
                      style: TextStyle(fontSize: 11.5, color: theme.textSecondary),
                    ),
                    Row(
                      children: [
                        Text(
                          'قراءة واستماع',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: theme.goldAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToDua(BuildContext context, String duaId) {
    try {
      context.push('/duas/$duaId');
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DuaDetailScreen(duaId: duaId),
        ),
      );
    }
  }
}
