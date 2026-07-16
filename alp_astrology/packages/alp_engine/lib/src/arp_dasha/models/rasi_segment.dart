/// One rasi slice inside a mahadasha for Actively Running Planet (ARP).
class RasiSegment {
  const RasiSegment({
    required this.rasiName,
    required this.durationInYears,
  });

  final String rasiName;
  final double durationInYears;

  factory RasiSegment.fromJson(Map<String, dynamic> json) {
    final rasiName = '${json['rasiName'] ?? ''}'.trim();
    final duration = (json['durationInYears'] as num?)?.toDouble();
    if (rasiName.isEmpty || duration == null || duration <= 0) {
      throw FormatException('Invalid RasiSegment JSON: $json');
    }
    return RasiSegment(rasiName: rasiName, durationInYears: duration);
  }

  Map<String, dynamic> toJson() => {
        'rasiName': rasiName,
        'durationInYears': durationInYears,
      };
}
