import '../../../client_management/domain/entities/client.dart';
import '../entities/birth_details.dart';

/// Builds [BirthDetails] from a persisted [Client] when complete.
BirthDetails? birthDetailsFromClient(Client client) {
  if (!client.hasCompleteBirthProfile ||
      client.dateOfBirth == null ||
      client.timeOfBirth == null) {
    return null;
  }

  return BirthDetails(
    clientId: client.id,
    name: client.name,
    gender: client.gender,
    dateOfBirth: client.dateOfBirth!,
    timeOfBirth: client.timeOfBirth!,
    country: client.country,
    state: client.state,
    city: client.city,
    latitude: client.latitude,
    longitude: client.longitude,
    timezone: client.timezone,
  );
}
