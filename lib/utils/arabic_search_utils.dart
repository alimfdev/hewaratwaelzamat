/// Utility class for Arabic text normalization, variant generation,
/// and diacritic/hamza-agnostic search matching.
class ArabicSearchUtils {
  ArabicSearchUtils._();

  /// Regex pattern to match Arabic diacritics (Tashkeel) and Tatweel (ـ).
  /// Range includes:
  /// - \u064B: Tanween Fath (ً)
  /// - \u064C: Tanween Damm (ٌ)
  /// - \u064D: Tanween Kasr (ٍ)
  /// - \u064E: Fatha (َ)
  /// - \u064F: Damma (ُ)
  /// - \u0650: Kasra (ِ)
  /// - \u0651: Shadda (ّ)
  /// - \u0652: Sukun (ْ)
  /// - \u0653: Maddah (~)
  /// - \u0654: Hamza Above
  /// - \u0655: Hamza Below
  /// - \u0670: Dagger Alef (ٰ)
  /// - \u0640: Tatweel (ـ)
  static final RegExp _tashkeelRegex = RegExp(
    r'[\u064B-\u065F\u0640\u0670\u0617-\u061A]',
  );
  static final RegExp _alefRegex = RegExp(r'[\u0622\u0623\u0625\u0671]');
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  /// Standardizes Arabic text by removing tashkeel and mapping character
  /// variations (Alef forms, Taa Marbouta, Alef Maqsura, Hamzas) to a uniform
  /// representation.
  static String normalize(String input) {
    if (input.isEmpty) return '';

    // 1. Remove Tashkeel and Tatweel
    var text = input.replaceAll(_tashkeelRegex, '');

    // 2. Normalize Alef forms (أ, إ, آ, ٱ -> ا)
    text = text.replaceAll(_alefRegex, 'ا');

    // 3. Normalize Taa Marbouta (ة -> ه)
    text = text.replaceAll('\u0629', 'ه');

    // 4. Normalize Alef Maqsura (ى -> ي)
    text = text.replaceAll('\u0649', 'ي');

    // 5. Lowercase for non-Arabic characters
    return text.toLowerCase().trim();
  }

  /// Checks if [source] contains [query] after normalizing both strings.
  /// Handles multi-word queries: all query tokens must match normalized source.
  static bool matches(String source, String query) {
    final normSource = normalize(source);
    final normQuery = normalize(query);

    if (normQuery.isEmpty) return true;
    if (normSource.isEmpty) return false;

    // Check if full query matches
    if (normSource.contains(normQuery)) return true;

    // Split into individual token words and ensure each word is in the source
    final queryWords = normQuery
        .split(_whitespaceRegex)
        .where((w) => w.isNotEmpty);
    if (queryWords.isEmpty) return true;

    return queryWords.every((word) => normSource.contains(word));
  }

  /// Calculates a relevance score for ranking search results.
  /// Exact and normalized title matches receive higher priority.
  static int scoreMatch(String title, String excerpt, String query) {
    final normTitle = normalize(title);
    final normExcerpt = normalize(excerpt);
    final normQuery = normalize(query);

    if (normQuery.isEmpty) return 0;

    int score = 0;
    if (normTitle == normQuery) {
      score += 100;
    } else if (normTitle.startsWith(normQuery)) {
      score += 80;
    } else if (normTitle.contains(normQuery)) {
      score += 50;
    }

    final queryWords = normQuery
        .split(_whitespaceRegex)
        .where((w) => w.isNotEmpty);
    for (final word in queryWords) {
      if (normTitle.contains(word)) score += 15;
      if (normExcerpt.contains(word)) score += 5;
    }

    return score;
  }

  /// Generates a list of distinct query variants to send to WordPress REST API
  /// so that searches like "فرايتماني" or "كاذبا" retrieve posts stored with
  /// hamza ("فرأيتماني") or tanween ("كاذبًا").
  /// Generates a list of distinct, prioritized query variants to send to WordPress REST API
  /// so that searches like "فرايتماني" or "كاذبا" retrieve posts stored with
  /// hamza ("فرأيتماني") or tanween ("كاذبًا").
  static List<String> generateSearchVariants(String query) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return const [];

    final variants = <String>[cleanQuery];

    final words = cleanQuery
        .split(_whitespaceRegex)
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return variants;

    for (final word in words) {
      final wordVars = <String>[];

      // 1. Single-alef replacements (replacing ONE 'ا' with 'أ' at a time)
      // e.g. 'فرايتماني' -> 'فرأيتماني'
      final parts = word.split('ا');
      if (parts.length > 1) {
        for (var i = 0; i < parts.length - 1; i++) {
          final v =
              '${parts.sublist(0, i + 1).join('ا')}أ${parts.sublist(i + 1).join('ا')}';
          if (v != word && !wordVars.contains(v)) {
            wordVars.add(v);
          }
        }
      }

      // 2. Normalize 'أ', 'إ', 'آ', 'ٱ' -> 'ا'
      final normWord = word.replaceAll(_alefRegex, 'ا');
      if (normWord != word && !wordVars.contains(normWord)) {
        wordVars.add(normWord);
      }

      // 3. Handle trailing alef / tanween (e.g. كاذبا -> كاذب, كاذبًا)
      if (word.length >= 3 && word.endsWith('ا')) {
        final stem = word.substring(0, word.length - 1);
        if (!wordVars.contains(stem)) wordVars.add(stem);
        final tanween = '$stemًا';
        if (!wordVars.contains(tanween)) wordVars.add(tanween);
      }

      // 4. Taa Marbouta / Haa
      if (word.contains('ة')) {
        final v = word.replaceAll('ة', 'ه');
        if (!wordVars.contains(v)) wordVars.add(v);
      } else if (word.endsWith('ه') && word.length > 2) {
        final v = '${word.substring(0, word.length - 1)}ة';
        if (!wordVars.contains(v)) wordVars.add(v);
      }

      // 5. Alef Maqsura / Ya
      if (word.contains('ى')) {
        final v = word.replaceAll('ى', 'ي');
        if (!wordVars.contains(v)) wordVars.add(v);
      } else if (word.endsWith('ي') && word.length > 2) {
        final v = '${word.substring(0, word.length - 1)}ى';
        if (!wordVars.contains(v)) wordVars.add(v);
      }

      for (final v in wordVars) {
        if (!variants.contains(v) && variants.length < 6) {
          variants.add(v);
        }
      }
    }

    return variants;
  }
}
