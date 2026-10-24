import 'package:flutter/material.dart';

/// Normalizes Arabic text for flexible Quranic verse searching.
/// Strips tashkeel, Quranic annotations, and harmonizes alef/ya/ta-marbuta variants.
class ArabicSearchNormalizer {
  // Regex pattern matching all Arabic diacritics, dagger alefs, and Quranic signs
  static final RegExp _diacriticsRegex = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\uFEFF\u200B-\u200D]',
  );

  /// Strips diacritics and normalizes letter variations (أ/إ/آ/ٱ -> ا, ى -> ي, ة -> ه, etc.)
  static String normalize(String text) {
    if (text.isEmpty) return text;

    String result = text.replaceAll(_diacriticsRegex, '');

    // Harmonize Alef variants
    result = result.replaceAll(RegExp(r'[أإآٱٲٳء]'), 'ا');

    // Harmonize Ya / Alef Maqsura
    result = result.replaceAll('ى', 'ي');

    // Harmonize Ta Marbuta
    result = result.replaceAll('ة', 'ه');

    // Remove Tatweel / Kashida
    result = result.replaceAll('ـ', '');

    // Collapse multiple spaces into single space and trim
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result.toLowerCase();
  }

  /// Builds a [TextSpan] rendering [textUthmani] with words matching [searchQuery]
  /// highlighted in [highlightColor].
  static TextSpan buildHighlightedTextSpan({
    required String textUthmani,
    required String searchQuery,
    required Color highlightColor,
    required TextStyle baseStyle,
  }) {
    final cleanQuery = normalize(searchQuery);
    if (cleanQuery.isEmpty) {
      return TextSpan(text: textUthmani, style: baseStyle);
    }

    final tokens = textUthmani.split(' ');
    final queryWords = cleanQuery.split(' ').where((w) => w.isNotEmpty).toList();

    final List<InlineSpan> spans = [];

    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      final cleanToken = normalize(token);

      bool isMatch = false;
      if (cleanToken.isNotEmpty) {
        if (queryWords.length == 1) {
          isMatch = cleanToken.contains(queryWords.first);
        } else {
          isMatch = cleanToken.contains(cleanQuery) || cleanQuery.contains(cleanToken);
        }
      }

      final textSuffix = (i == tokens.length - 1) ? '' : ' ';

      if (isMatch) {
        spans.add(
          TextSpan(
            text: '$token$textSuffix',
            style: baseStyle.copyWith(
              color: highlightColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '$token$textSuffix',
            style: baseStyle,
          ),
        );
      }
    }

    return TextSpan(children: spans);
  }
}
