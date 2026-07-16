/// Vimshottari hierarchy level for chips and row metadata.
enum DashaLevel {
  mahadasha,
  antardasha,
  pratyantardasha,
  sookshma,
  prana,
}

/// Display helpers for [DashaLevel].
extension DashaLevelDisplay on DashaLevel {
  /// Short chip label (English).
  String get chipEn {
    return switch (this) {
      DashaLevel.mahadasha => 'MD',
      DashaLevel.antardasha => 'AD',
      DashaLevel.pratyantardasha => 'PD',
      DashaLevel.sookshma => 'SK',
      DashaLevel.prana => 'PR',
    };
  }

  /// Short chip label (Tamil).
  String get chipTa {
    return switch (this) {
      DashaLevel.mahadasha => 'மத',
      DashaLevel.antardasha => 'அத',
      DashaLevel.pratyantardasha => 'பிர',
      DashaLevel.sookshma => 'சூ',
      DashaLevel.prana => 'ப்ர',
    };
  }

  String chipLabel(bool useTamil) => useTamil ? chipTa : chipEn;

  String get titleEn {
    return switch (this) {
      DashaLevel.mahadasha => 'Mahadasha',
      DashaLevel.antardasha => 'Antardasha',
      DashaLevel.pratyantardasha => 'Pratyantardasha',
      DashaLevel.sookshma => 'Sookshma',
      DashaLevel.prana => 'Prana',
    };
  }

  String get titleTa {
    return switch (this) {
      DashaLevel.mahadasha => 'மகாதசை',
      DashaLevel.antardasha => 'அந்தரதசை',
      DashaLevel.pratyantardasha => 'பிரதியந்தரதசை',
      DashaLevel.sookshma => 'சூக்ஷ்ம தசை',
      DashaLevel.prana => 'பிராண தசை',
    };
  }

  String levelTitle(bool useTamil) => useTamil ? titleTa : titleEn;
}
