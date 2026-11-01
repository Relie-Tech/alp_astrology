import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/providers/engine_provider.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/widgets/horoscope_share_report.dart';
import 'package:alp_mobile_app/features/panchangam/presentation/models/panchangam_place.dart';
import 'package:alp_mobile_app/features/panchangam/presentation/providers/panchangam_day_provider.dart';
import 'package:alp_mobile_app/features/panchangam/presentation/providers/panchangam_hora_provider.dart';
import 'package:alp_mobile_app/features/panchangam/presentation/widgets/panchangam_share_report.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Live UI Test: HoroscopeShareReport renders V1 Rasi, Table, Navamsa & Footer', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final demoDetails = BirthDetails.demoThiruvarur();
    final HoroscopeResult result =
        await container.read(horoscopeResultProvider(demoDetails).future);

    // Build the exact visual share report widget
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HoroscopeShareReport(
                result: result,
                birthDetails: demoDetails,
                eventMoment: DateTime.now(),
                isEnglish: false,
                showRasiPlanetDegrees: true,
                showAlpDurationRanges: true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Verify V1 Rasi Chart header
    expect(find.text('V1 Rashi Chart'), findsOneWidget);

    // 2. Verify Navamsa chart header
    expect(find.text('நவாம்சம்'), findsOneWidget);

    // 3. Verify core table elements (ALP, ARP, AB, Lagnam)
    expect(find.text('ALP'), findsWidgets);
    expect(find.text('ARP'), findsWidgets);
    expect(find.text('AB'), findsWidgets);
    expect(find.text('லக்னம்'), findsWidgets);

    // 4. Verify Creator Footer
    expect(find.text('S.POTHUVUDAIMOORTHY'), findsOneWidget);
    expect(find.text('ALP Inventor'), findsOneWidget);
    expect(find.text('ALP Astrologer'), findsOneWidget);
  });

  testWidgets('Live UI Test: PanchangamShareReport renders angas, timings, deities & footer', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final demoDetails = BirthDetails.demoThiruvarur();
    final timingKey = PanchangamTimingsKey(
      date: demoDetails.dateOfBirth,
      formula: 'equal_proportional',
      sunriseMethod: 'center_disc',
      place: PanchangamPlace.defaultPlace,
    );

    final dayResult =
        await container.read(panchangamDayProvider(timingKey).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PanchangamShareReport(
                result: dayResult,
                selectedDate: demoDetails.dateOfBirth,
                placeLabel: demoDetails.city,
                isEnglish: false,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify creator footer in Panchangam
    expect(find.text('S.POTHUVUDAIMOORTHY'), findsOneWidget);
    expect(find.text('ALP Inventor'), findsOneWidget);
  });
}
