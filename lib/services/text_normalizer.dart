class TextNormalizer {
  /// Leetspeak mapping for common evasive characters
  static const Map<String, String> _leetMap = {
    '@': 'a',
    '4': 'a',
    '8': 'b',
    'c': 'c',
    '3': 'e',
    '1': 'i',
    '!': 'i',
    '|': 'l',
    '0': 'o',
    '5': 's',
    '\$': 's',
    '7': 't',
    '+': 't',
    'v': 'u',
  };

  /// Normalizes input text by decoding leetspeak, lowercasing, stripping punctuation,
  /// and collapsing spaces.
  static String normalize(String text) {
    if (text.isEmpty) return '';

    String result = text.toLowerCase();

    // Substitute leetspeak characters
    final buffer = StringBuffer();
    for (int i = 0; i < result.length; i++) {
      final char = result[i];
      if (_leetMap.containsKey(char)) {
        buffer.write(_leetMap[char]);
      } else {
        buffer.write(char);
      }
    }
    result = buffer.toString();

    // Strip non-alphanumeric except spaces
    result = result.replaceAll(RegExp(r'[^a-z0-9\s]'), '');

    // Collapse multiple spaces into single space
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result;
  }
}
