import 'package:alp/models/client_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ClientModel serializes and deserializes correctly', () {
    final client = ClientModel.create(
      name: 'Ravi',
      dateOfBirth: DateTime(1990, 5, 15),
      birthTimeHour: 10,
      birthTimeMinute: 30,
      birthPlace: 'Chennai',
    );

    final restored = ClientModel.fromMap(client.toMap());

    expect(restored.name, client.name);
    expect(restored.birthPlace, client.birthPlace);
    expect(restored.birthTimeHour, client.birthTimeHour);
    expect(restored.birthTimeMinute, client.birthTimeMinute);
  });
}
