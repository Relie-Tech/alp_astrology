import 'package:alp_engine/alp_engine.dart';

void main() {
  const birthLagna = 270.0 + 22.0 + 16.0 / 60.0 + 59.0 / 3600.0;
  final birth = DateTime(1974, 12, 26, 9, 20, 0);
  const ageService = AgeCalculationService();

  final pada4StartLon = NakshatraResolver.padaStartLongitude(
    nakshatraIndex: 21,
    pada: 4,
  );
  final pada4EndLon = NakshatraResolver.padaEndLongitude(
    nakshatraIndex: 21,
    pada: 4,
  );

  final arcToStart = AlpVelocityCalculator.forwardArcDegrees(
    fromLongitude: pada4StartLon,
    toLongitude: birthLagna,
  );
  final arcFromBirthToEnd = AlpVelocityCalculator.forwardArcDegrees(
    fromLongitude: birthLagna,
    toLongitude: pada4EndLon,
  );

  final start = AlpProgressionService.dateTimeBeforeArc(
    anchor: birth,
    degrees: arcToStart,
    ageService: ageService,
  );
  final endFromBirth = AlpProgressionService.dateTimeAfterArc(
    anchor: birth,
    degrees: AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: birthLagna,
      toLongitude: pada4EndLon,
    ) +
        AlpProgressionService.progressionDegreesBetween(
          birthDateTime: birth,
          moment: birth,
        ),
    ageService: ageService,
  );

  // Total progression from birth to pada 4 end boundary
  final progressionToEnd = AlpVelocityCalculator.forwardArcDegrees(
    fromLongitude: pada4StartLon,
    toLongitude: pada4EndLon,
  ) -
      arcToStart +
      arcToStart; // = forward arc from birth lagna at birth... 

  // Correct: at birth progression=0, ALP=birthLagna. End when ALP hits pada4EndLon
  final arcBirthToEnd = AlpVelocityCalculator.forwardArcDegrees(
    fromLongitude: birthLagna,
    toLongitude: pada4EndLon,
  );

  final endAbsolute = AlpProgressionService.dateTimeAfterArc(
    anchor: birth,
    degrees: arcBirthToEnd,
    ageService: ageService,
  );

  print('Pada 4 start lon: $pada4StartLon');
  print('Pada 4 end lon: $pada4EndLon');
  print('START (before birth by arc inside): $start');
  print('END (after birth to pada end lon): $endAbsolute');
  print('END (chained +1 pada span from start): ${AlpProgressionService.dateTimeAfterArc(anchor: start, degrees: AlpPadaConstants.spanDegrees, ageService: ageService)}');
}
