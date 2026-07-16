import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/alp_boundary_display_mapper.dart';
import '../providers/horoscope_alp_boundary_provider.dart';
import 'horoscope_alp_glass_card.dart';

/// Resolves [AlpLinearBoundaryTimeEngine] output and renders the ALP info panel.
class HoroscopeAlpBoundarySection extends ConsumerWidget {
  const HoroscopeAlpBoundarySection({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.showDurationRanges = true,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;

  /// When false (free tier), only ALP nakshatra title — no from/to dates.
  final bool showDurationRanges;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lagnaLongitude = result.lagnamResult.longitude;
    if (lagnaLongitude == null) {
      return const SizedBox.shrink();
    }

    final query = HoroscopeAlpBoundaryQuery(
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      birthLagnaLongitude: lagnaLongitude,
    );
    final window = ref.watch(horoscopeAlpBoundaryProvider(query));
    final model = AlpBoundaryDisplayMapper.fromTimeWindow(
      window: window,
      birthLagnaLongitude: lagnaLongitude,
      isEnglish: isEnglish,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: HoroscopeAlpInfoPanel(
        model: model,
        isEnglish: isEnglish,
        showDurationRanges: showDurationRanges,
      ),
    );
  }
}
