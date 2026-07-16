import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../client_management/domain/entities/client.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../domain/entities/birth_details.dart';
import 'birth_details_state.dart';

/// Birth details form state backed by persisted client profiles.
class BirthDetailsNotifier extends Notifier<BirthDetailsState> {
  @override
  BirthDetailsState build() => const BirthDetailsState();

  /// Loads the form for [client], restoring persisted profile fields.
  void loadForClient(Client client) {
    state = BirthDetailsState(
      client: client,
      dateOfBirth: client.dateOfBirth,
      timeOfBirth: client.timeOfBirth,
      country: client.country,
      state: client.state,
      city: client.city,
      latitude: _coordinateToText(client.latitude),
      longitude: _coordinateToText(client.longitude),
      timezone: client.timezone,
    );
  }

  void setName(String value) {
    final client = state.client;
    if (client == null) {
      return;
    }
    state = state.copyWith(
      client: client.copyWith(name: value),
      fieldErrors: _without('name'),
    );
  }

  void setGender(ClientGender gender) {
    final client = state.client;
    if (client == null) {
      return;
    }
    state = state.copyWith(client: client.copyWith(gender: gender));
  }

  void setDateOfBirth(DateTime value) {
    state = state.copyWith(
      dateOfBirth: value,
      fieldErrors: _without('dateOfBirth'),
    );
  }

  void setTimeOfBirth(DateTime value) {
    state = state.copyWith(
      timeOfBirth: value,
      fieldErrors: _without('timeOfBirth'),
    );
  }

  void setCountry(String value) {
    state = state.copyWith(
      country: value,
      fieldErrors: _without('country'),
    );
  }

  void setStateName(String value) {
    state = state.copyWith(state: value);
  }

  void setCity(String value) {
    state = state.copyWith(
      city: value,
      fieldErrors: _without('city'),
    );
  }

  void setLatitude(String value) {
    state = state.copyWith(latitude: value);
  }

  void setLongitude(String value) {
    state = state.copyWith(longitude: value);
  }

  void setTimezone(String value) {
    state = state.copyWith(timezone: value);
  }

  /// Builds the current client profile from the form.
  Client? toClientProfile() {
    final current = state;
    final client = current.client;
    if (client == null) {
      return null;
    }

    return client.copyWith(
      name: client.name.trim(),
      dateOfBirth: current.dateOfBirth,
      timeOfBirth: current.timeOfBirth,
      country: current.country.trim(),
      state: current.state.trim(),
      city: current.city.trim(),
      latitude: _parseCoordinate(current.latitude),
      longitude: _parseCoordinate(current.longitude),
      timezone: current.timezone.trim(),
    );
  }

  /// Validates required fields and returns `true` when valid.
  bool validate() {
    final errors = <String, String>{};
    final current = state;

    if ((current.client?.name.trim().isEmpty ?? true)) {
      errors['name'] = 'Client name is required';
    }
    if (current.dateOfBirth == null) {
      errors['dateOfBirth'] = 'Date of birth is required';
    }
    if (current.timeOfBirth == null) {
      errors['timeOfBirth'] = 'Time of birth is required';
    }
    if (current.country.trim().isEmpty) {
      errors['country'] = 'Country is required';
    }
    if (current.city.trim().isEmpty) {
      errors['city'] = 'City is required';
    }

    state = current.copyWith(fieldErrors: errors);
    return errors.isEmpty;
  }

  /// Persists the current form as a client profile.
  Future<bool> saveProfile() async {
    if (!validate()) {
      return false;
    }

    final profile = toClientProfile();
    if (profile == null) {
      return false;
    }

    await ref.read(clientsProvider.notifier).saveClient(profile);
    state = state.copyWith(client: profile, fieldErrors: {});
    return true;
  }

  /// Builds [BirthDetails] when the form is valid.
  BirthDetails? toBirthDetails() {
    if (!validate()) {
      return null;
    }

    final profile = toClientProfile();
    if (profile == null || !profile.hasCompleteBirthProfile) {
      return null;
    }

    return BirthDetails(
      clientId: profile.id,
      name: profile.name,
      gender: profile.gender,
      dateOfBirth: profile.dateOfBirth!,
      timeOfBirth: profile.timeOfBirth!,
      country: profile.country,
      state: profile.state,
      city: profile.city,
      latitude: profile.latitude,
      longitude: profile.longitude,
      timezone: profile.timezone,
    );
  }

  Map<String, String> _without(String key) {
    final next = Map<String, String>.from(state.fieldErrors);
    next.remove(key);
    return next;
  }

  double? _parseCoordinate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return double.tryParse(trimmed);
  }

  String _coordinateToText(double? value) {
    if (value == null) {
      return '';
    }
    return value.toString();
  }
}

/// Provider for birth details form state.
final birthDetailsProvider =
    NotifierProvider<BirthDetailsNotifier, BirthDetailsState>(
  BirthDetailsNotifier.new,
);
