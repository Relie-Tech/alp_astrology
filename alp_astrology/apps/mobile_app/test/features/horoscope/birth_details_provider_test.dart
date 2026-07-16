import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/providers/birth_details_provider.dart';

void main() {
  test('birth details validation requires dob, time, country, and city', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(birthDetailsProvider.notifier);
    notifier.loadForClient(
      const Client(id: '1', name: 'Ravi', gender: ClientGender.male),
    );

    expect(notifier.validate(), isFalse);
    expect(container.read(birthDetailsProvider).fieldErrors.keys, contains('dateOfBirth'));
    expect(container.read(birthDetailsProvider).fieldErrors.keys, contains('timeOfBirth'));
    expect(container.read(birthDetailsProvider).fieldErrors.keys, contains('country'));
    expect(container.read(birthDetailsProvider).fieldErrors.keys, contains('city'));

    notifier.setDateOfBirth(DateTime(1990, 5, 15));
    notifier.setTimeOfBirth(DateTime(2000, 1, 1, 10, 30));
    notifier.setCountry('India');
    notifier.setCity('Chennai');

    final details = notifier.toBirthDetails();
    expect(details, isNotNull);
    expect(details!.name, 'Ravi');
    expect(details.country, 'India');
    expect(details.city, 'Chennai');
    expect(details.dateTimeOfBirth.hour, 10);
  });
}
