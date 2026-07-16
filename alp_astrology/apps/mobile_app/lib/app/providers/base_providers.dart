import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Common environment configuration provider.
final appEnvironmentProvider = Provider<String>((ref) => 'production');

/// Feature toggle map provider placeholder.
final featureFlagsProvider = Provider<Map<String, bool>>(
  (ref) => const <String, bool>{},
);

/// Application startup state provider placeholder.
final appInitializedProvider = StateProvider<bool>((ref) => false);

