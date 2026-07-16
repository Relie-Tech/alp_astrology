/// Normalization and aliases for offline city/state search.
abstract final class LocationSearchUtils {
  static const Map<String, String> _cityAliases = <String, String>{
    'pondicherry': 'puducherry',
    'pondy': 'puducherry',
  };

  /// Lowercase token without spaces, punctuation, or diacritics.
  static String normalizeToken(String value) {
    var result = value.trim().toLowerCase();
    const replacements = <String, String>{
      'ā': 'a',
      'ă': 'a',
      'ą': 'a',
      'à': 'a',
      'á': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'å': 'a',
      'ī': 'i',
      'ì': 'i',
      'í': 'i',
      'î': 'i',
      'ï': 'i',
      'ı': 'i',
      'ū': 'u',
      'ù': 'u',
      'ú': 'u',
      'û': 'u',
      'ü': 'u',
      'ē': 'e',
      'è': 'e',
      'é': 'e',
      'ê': 'e',
      'ë': 'e',
      'ō': 'o',
      'ò': 'o',
      'ó': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ñ': 'n',
      'ç': 'c',
    };
    for (final entry in replacements.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result.replaceAll(RegExp(r'[\s\-_\.]'), '');
  }

  /// Expands a typed city prefix into search keys (incl. common aliases).
  static List<String> expandKeywords(String keyword) {
    final base = normalizeToken(keyword);
    if (base.isEmpty) {
      return const [];
    }

    final keys = <String>{base};

    final directAlias = _cityAliases[base];
    if (directAlias != null) {
      keys.add(directAlias);
    }

    for (final entry in _cityAliases.entries) {
      if (entry.key.startsWith(base) || entry.value.startsWith(base)) {
        keys.add(entry.key);
        keys.add(entry.value);
      }
    }

    return keys.toList();
  }

  /// User-facing state label for dropdowns and form fields.
  static String displayStateName(String state) {
    if (normalizeToken(state) == 'puducherry') {
      return 'Pondicherry';
    }
    return state;
  }

  /// Canonical state name stored in the offline dataset.
  static String canonicalStateName(String state) {
    if (normalizeToken(state) == 'pondicherry' ||
        normalizeToken(state) == 'puducherry') {
      return 'Puducherry';
    }
    return state;
  }

  /// Resolves alternate state names to DB values used in seed data.
  static List<String> expandStateFilter(String? state) {
    if (state == null || state.trim().isEmpty) {
      return const [];
    }

    final canonical = canonicalStateName(state);
    if (canonical == state) {
      return [state];
    }
    return [canonical, state];
  }

  /// Whether typed text is close enough to auto-confirm a single result.
  static bool isLikelyMatch(String typedQuery, String cityName) {
    final typed = normalizeToken(typedQuery);
    if (typed.isEmpty) {
      return false;
    }

    final city = normalizeToken(cityName);
    if (city.startsWith(typed) || typed.startsWith(city)) {
      return true;
    }

    for (final entry in _cityAliases.entries) {
      final aliasMatchesTyped = entry.key.startsWith(typed) ||
          entry.value.startsWith(typed) ||
          normalizeToken(entry.key) == typed;
      if (!aliasMatchesTyped) {
        continue;
      }
      if (city == entry.value || city == entry.key) {
        return true;
      }
    }

    return false;
  }
}
