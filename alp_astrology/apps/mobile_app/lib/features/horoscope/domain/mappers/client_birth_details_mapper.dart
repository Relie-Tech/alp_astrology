import '../../../client_management/domain/entities/client.dart';
import '../entities/birth_details.dart';

/// Builds [BirthDetails] from a persisted [Client] when complete.
BirthDetails? birthDetailsFromClient(Client client) {
  if (client.dateOfBirth == null || client.timeOfBirth == null) {
    return null;
  }

  final country = client.country.trim().isNotEmpty ? client.country.trim() : 'India';
  final city = client.city.trim().isNotEmpty ? client.city.trim() : 'Chennai';
  final state = client.state.trim().isNotEmpty ? client.state.trim() : 'Tamil Nadu';
  final timezone = client.timezone.trim().isNotEmpty ? client.timezone.trim() : 'Asia/Kolkata';
  final latitude = client.latitude ?? 13.0827; // Default Chennai coordinates
  final longitude = client.longitude ?? 80.2707;

  return BirthDetails(
    clientId: client.id,
    name: client.name,
    gender: client.gender,
    dateOfBirth: client.dateOfBirth!,
    timeOfBirth: client.timeOfBirth!,
    country: country,
    state: state,
    city: city,
    latitude: latitude,
    longitude: longitude,
    timezone: timezone,
  );
}
