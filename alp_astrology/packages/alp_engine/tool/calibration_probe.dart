import 'package:alp_engine/alp_engine.dart';

void main() {
  final birth = DateTime(1974, 12, 26, 9, 20, 0);
  final event = DateTime(2026, 7, 1, 9, 20, 0);
  const legacyBirthLagna = 270.0 + 22 + 16 / 60 + 59 / 3600;

  final age = const AgeCalculationService().calculate(
    birthDateTime: birth,
    currentDateTime: event,
  );
  final prog = AlpProgressionService.progressionDegreesBetween(
    birthDateTime: birth,
    moment: event,
  );
  final alp = AlpProgressionService.alpLongitudeAt(
    birthLagnaLongitude: legacyBirthLagna,
    birthDateTime: birth,
    moment: event,
  );

  print('Age: ${age.years}y ${age.months}m ${age.days}d '
      '${age.hours}h ${age.minutes}m ${age.seconds}s');
  print('Progression deg: $prog');
  print('ALP: ${dms(alp)}');

  for (final h in [0, 9, 17]) {
    final m = h == 17 ? 39 : 20;
    final e = DateTime(2026, 7, 1, h, m, h == 17 ? 59 : 0);
    final p = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birth,
      moment: e,
    );
    print('Event $e -> prog $p -> ${dms(legacyBirthLagna + p)}');
  }
}

String dms(double lon) {
  final n = ((lon % 360) + 360) % 360;
  final sign = (n / 30).floor();
  final ins = n - sign * 30;
  final d = ins.floor();
  final m = ((ins - d) * 60).floor();
  final s = (((ins - d) * 60 - m) * 60).round();
  return 'sign=$sign ${d}° ${m}\' ${s}" (lon=$n)';
}
