import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../horoscope/domain/entities/horoscope_result.dart';
import '../../../horoscope/presentation/providers/engine_provider.dart';
import '../../domain/prasannam_query.dart';
import '../mappers/prasannam_lagna_mapper.dart';

/// Current-moment chart + Prasannam-shifted lagna chart for [query].
class PrasannamResultBundle {
  const PrasannamResultBundle({
    required this.query,
    required this.current,
    required this.prasannam,
  });

  final PrasannamQuery query;
  final HoroscopeResult current;
  final HoroscopeResult prasannam;
}

/// Runs the horoscope pipeline at query time, then applies lagna + N×3°.
final prasannamResultProvider =
    FutureProvider.autoDispose.family<PrasannamResultBundle, PrasannamQuery>(
  (ref, query) async {
    final birthDetails = query.toBirthDetails();
    final current = await ref.watch(horoscopeResultProvider(birthDetails).future);
    final prasannam = await PrasannamLagnaMapper.shiftedResult(
      current: current,
      prashnaNumber: query.prashnaNumber,
    );
    return PrasannamResultBundle(
      query: query,
      current: current,
      prasannam: prasannam,
    );
  },
);
