import '../../domain/horoscope_repository.dart';
import '../datasources/horoscope_local_datasource.dart';

/// Local Isar-backed repository architecture for horoscope data.
class HoroscopeRepositoryLocal implements HoroscopeRepository {
  /// Creates [HoroscopeRepositoryLocal].
  const HoroscopeRepositoryLocal(this.localDataSource);

  /// Local datasource dependency.
  final HoroscopeLocalDataSource localDataSource;

  @override
  Future<void> saveHoroscopeResult() {
    throw UnimplementedError('Map result model and persist locally.');
  }

  @override
  Future<List<Object>> getHoroscopesByClient(String clientId) {
    throw UnimplementedError('Load client calculations from local store.');
  }
}

