import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpBoundaryNavigator', () {
    final birth = DateTime(1990, 5, 15, 10, 30);
    const lagna = 123.45;

    test('pada and rashi arrows always change active indices', () {
      var event = DateTime(2026, 7, 13, 15, 0);
      const linear = AlpLinearBoundaryTimeEngine();

      for (var i = 0; i < 8; i++) {
        final current = linear.calculateBoundariesSync(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventLocalDateTime: event,
        );

        final nextPada = AlpBoundaryNavigator.nextPadaMoment(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventMoment: event,
        );
        final prevPada = AlpBoundaryNavigator.previousPadaMoment(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventMoment: event,
        );
        final nextRashi = AlpBoundaryNavigator.nextRashiMoment(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventMoment: event,
        );
        final prevRashi = AlpBoundaryNavigator.previousRashiMoment(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventMoment: event,
        );

        final afterNextPada = linear.calculateBoundariesSync(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventLocalDateTime: nextPada,
        );
        final afterPrevPada = linear.calculateBoundariesSync(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventLocalDateTime: prevPada,
        );
        final afterNextRashi = linear.calculateBoundariesSync(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventLocalDateTime: nextRashi,
        );
        final afterPrevRashi = linear.calculateBoundariesSync(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          eventLocalDateTime: prevRashi,
        );

        expect(afterNextPada.padaIndex, isNot(current.padaIndex));
        expect(afterPrevPada.padaIndex, isNot(current.padaIndex));
        expect(afterNextRashi.rashiIndex, isNot(current.rashiIndex));
        expect(afterPrevRashi.rashiIndex, isNot(current.rashiIndex));

        // Right arrow must advance time (was stuck on linear endTime+1s).
        expect(nextPada.isAfter(event), isTrue);
        expect(nextRashi.isAfter(event), isTrue);

        event = nextPada;
      }
    });
  });
}
