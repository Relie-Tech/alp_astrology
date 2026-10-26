import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/screens/horoscope_rule_charts_tab.dart';
import 'package:alp_mobile_app/features/settings/presentation/controllers/app_language_controller.dart';
import '../test_support/thiruvarur_ui_fixture.dart';

void main() {
  setUp(() {
    appLanguageNotifier.value = 'en';
  });

  testWidgets('HoroscopeRuleChartsTab renders all 5 rules (Rule 1 to 5) and allows navigating', (tester) async {
    // Set desktop screen size
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final result = ThiruvarurUiFixture.horoscopeResult();
    final birthDetails = ThiruvarurUiFixture.birthDetails();
    final eventMoment = DateTime(2026, 10, 20, 8, 0);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: HoroscopeRuleChartsTab(
              result: result,
              birthDetails: birthDetails,
              eventMoment: eventMoment,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify all 5 rules are visible in pills with names 'Rule 1' to 'Rule 5'
    expect(find.widgetWithText(InkWell, 'Rule 1'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Rule 2'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Rule 3'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Rule 4'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Rule 5'), findsOneWidget);

    // Verify AB and ARP are NOT in the rule tab
    expect(find.text('AB (33.75°)'), findsNothing);
    expect(find.text('ARP Wheel'), findsNothing);

    // Tap Rule 4
    await tester.tap(find.widgetWithText(InkWell, 'Rule 4'));
    await tester.pumpAndSettle();

    // Verify Rule 4 is active
    expect(find.widgetWithText(InkWell, 'Rule 4'), findsOneWidget);

    // Tap Rule 5
    await tester.tap(find.widgetWithText(InkWell, 'Rule 5'));
    await tester.pumpAndSettle();

    // Verify Rule 5 is active
    expect(find.widgetWithText(InkWell, 'Rule 5'), findsOneWidget);

    // Toggle to single-row scroll mode
    await tester.tap(find.byIcon(Icons.view_carousel_rounded));
    await tester.pumpAndSettle();

    // In scroll mode, Left and Right chevron buttons should exist
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

    // Tapping left/right chevrons should not throw
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    // Toggle back to Wrap mode
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pumpAndSettle();

    // All tabs visible again
    expect(find.widgetWithText(InkWell, 'Rule 4'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Rule 5'), findsOneWidget);
  });
}
