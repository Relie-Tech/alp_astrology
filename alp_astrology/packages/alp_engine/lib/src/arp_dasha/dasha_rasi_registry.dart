import '../vimshottari/vimshottari_rules.dart';
import 'models/dasha_segment.dart';

/// Registry of Dasha → RasiSegment mappings (JSON / config driven).
///
/// Core engine never hardcodes dasha→rasi switch cases; all mapping comes
/// from [fromJson] / [fromSegments].
class DashaRasiRegistry {
  DashaRasiRegistry._(this._byName);

  final Map<String, DashaSegment> _byName;

  /// Builds from a decoded JSON document.
  ///
  /// Expected shape:
  /// ```json
  /// {
  ///   "version": 1,
  ///   "defaultRasiOrder": ["Mesha", "..."],
  ///   "dashas": [ { "dashaName": "Ketu", "totalDurationYears": 7, "equalSplit": true } ]
  /// }
  /// ```
  factory DashaRasiRegistry.fromJson(Map<String, dynamic> json) {
    final defaultOrder = _stringList(json['defaultRasiOrder']);
    final rawDashas = json['dashas'];
    if (rawDashas is! List || rawDashas.isEmpty) {
      throw const FormatException('dasha_rasi_map.json: dashas[] is required.');
    }

    final segments = <DashaSegment>[];
    for (final item in rawDashas) {
      if (item is! Map) {
        continue;
      }
      final map = Map<String, dynamic>.from(item);
      if (map['equalSplit'] == true &&
          (map['rasiOrder'] == null || map['rasiOrder'] is! List) &&
          defaultOrder.isNotEmpty) {
        map['rasiOrder'] = defaultOrder;
      }
      segments.add(DashaSegment.fromJson(map));
    }

    return DashaRasiRegistry.fromSegments(segments);
  }

  factory DashaRasiRegistry.fromSegments(Iterable<DashaSegment> segments) {
    final map = <String, DashaSegment>{};
    for (final segment in segments) {
      map[segment.dashaName] = segment;
    }
    if (map.isEmpty) {
      throw ArgumentError('DashaRasiRegistry requires at least one segment.');
    }
    return DashaRasiRegistry._(Map.unmodifiable(map));
  }

  /// Convenience: equal zodiac split for all Vimshottari lords.
  factory DashaRasiRegistry.equalZodiacSplit({
    List<String> rasiOrder = _defaultZodiacOrder,
  }) {
    final segments = [
      for (var i = 0; i < VimshottariRules.lords.length; i++)
        DashaSegment.fromJson({
          'dashaName': VimshottariRules.lords[i],
          'totalDurationYears': VimshottariRules.lordYears[i],
          'equalSplit': true,
          'rasiOrder': rasiOrder,
        }),
    ];
    return DashaRasiRegistry.fromSegments(segments);
  }

  DashaSegment segmentFor(String dashaName) {
    final segment = _byName[dashaName];
    if (segment == null) {
      throw StateError(
        'No rasi mapping registered for dasha "$dashaName". '
        'Update dasha_rasi_map.json / registry.',
      );
    }
    return segment;
  }

  bool contains(String dashaName) => _byName.containsKey(dashaName);

  Iterable<DashaSegment> get all => _byName.values;

  static List<String> _stringList(Object? value) {
    if (value is! List) {
      return const [];
    }
    return [for (final item in value) '$item'.trim()];
  }

  static const List<String> _defaultZodiacOrder = [
    'Mesha',
    'Vrishabha',
    'Mithuna',
    'Karka',
    'Simha',
    'Kanya',
    'Tula',
    'Vrischika',
    'Dhanu',
    'Makara',
    'Kumbha',
    'Meena',
  ];
}
