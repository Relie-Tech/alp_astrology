import 'rasi_segment.dart';

/// Mahadasha definition with ordered rasi slices for ARP placement.
class DashaSegment {
  const DashaSegment({
    required this.dashaName,
    required this.totalDurationYears,
    required this.rasiSegments,
  });

  final String dashaName;
  final double totalDurationYears;
  final List<RasiSegment> rasiSegments;

  /// Cumulative end-year for each rasi segment (same length as [rasiSegments]).
  List<double> get cumulativeEnds {
    final ends = <double>[];
    var total = 0.0;
    for (final segment in rasiSegments) {
      total += segment.durationInYears;
      ends.add(total);
    }
    return ends;
  }

  /// Index of the rasi slice that contains [elapsedYears] within this dasha.
  ///
  /// [elapsedYears] is measured from the mahadasha start (not birth).
  int rasiIndexAt(double elapsedYears) {
    if (rasiSegments.isEmpty) {
      throw StateError('DashaSegment "$dashaName" has no rasi segments.');
    }
    if (elapsedYears <= 0) {
      return 0;
    }
    final ends = cumulativeEnds;
    for (var i = 0; i < ends.length; i++) {
      if (elapsedYears < ends[i]) {
        return i;
      }
    }
    return rasiSegments.length - 1;
  }

  RasiSegment rasiSegmentAt(double elapsedYears) {
    return rasiSegments[rasiIndexAt(elapsedYears)];
  }

  factory DashaSegment.fromJson(Map<String, dynamic> json) {
    final dashaName = '${json['dashaName'] ?? ''}'.trim();
    final total = (json['totalDurationYears'] as num?)?.toDouble();
    if (dashaName.isEmpty || total == null || total <= 0) {
      throw FormatException('Invalid DashaSegment JSON: $json');
    }

    final rawSegments = json['rasiSegments'];
    late final List<RasiSegment> segments;

    if (rawSegments is List && rawSegments.isNotEmpty) {
      segments = [
        for (final item in rawSegments)
          if (item is Map<String, dynamic>)
            RasiSegment.fromJson(item)
          else if (item is Map)
            RasiSegment.fromJson(Map<String, dynamic>.from(item)),
      ];
    } else if (json['equalSplit'] == true) {
      final order = json['rasiOrder'];
      if (order is! List || order.isEmpty) {
        throw FormatException(
          'equalSplit requires non-empty rasiOrder for $dashaName',
        );
      }
      final names = [for (final name in order) '$name'.trim()];
      final slice = total / names.length;
      segments = [
        for (final name in names)
          RasiSegment(rasiName: name, durationInYears: slice),
      ];
    } else {
      throw FormatException(
        'DashaSegment "$dashaName" needs rasiSegments or equalSplit+rasiOrder',
      );
    }

    if (segments.isEmpty) {
      throw FormatException('DashaSegment "$dashaName" has empty rasi list.');
    }

    return DashaSegment(
      dashaName: dashaName,
      totalDurationYears: total,
      rasiSegments: List.unmodifiable(segments),
    );
  }

  Map<String, dynamic> toJson() => {
        'dashaName': dashaName,
        'totalDurationYears': totalDurationYears,
        'rasiSegments': [
          for (final segment in rasiSegments) segment.toJson(),
        ],
      };
}
