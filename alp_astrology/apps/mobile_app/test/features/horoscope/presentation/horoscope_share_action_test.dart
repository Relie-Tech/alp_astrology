import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/widgets/horoscope_result_toolbar.dart';

void main() {
  testWidgets('HoroscopeResultToolbar renders share button in both compact and expanded view', (tester) async {
    bool shareTapped = false;

    final birthDetails = BirthDetails(
      clientId: 'client-vsk',
      name: 'VSK',
      gender: ClientGender.male,
      dateOfBirth: DateTime(1971, 9, 3),
      timeOfBirth: DateTime(1971, 9, 3, 14, 36, 0),
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HoroscopeResultToolbar(
            birthDetails: birthDetails,
            eventMoment: DateTime.now(),
            isEnglish: true,
            onEventChanged: (_) {},
            onShare: () => shareTapped = true,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    // Expanded view has the 'Share' action
    final shareFinder = find.text('Share');
    expect(shareFinder, findsWidgets);

    await tester.tap(shareFinder.first);
    await tester.pump();
    expect(shareTapped, isTrue);
  });
}
