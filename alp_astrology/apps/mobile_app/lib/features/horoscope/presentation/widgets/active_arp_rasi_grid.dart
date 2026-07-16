import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../providers/active_arp_provider.dart';
import '../widgets/rasi_grid.dart';

/// Riverpod-driven ARP grid — listens to [activeArpProvider] and moves the badge.
class ActiveArpRasiGrid extends ConsumerWidget {
  const ActiveArpRasiGrid({
    required this.birthDetails,
    required this.eventMoment,
    required this.birthMoonLongitude,
    this.isEnglish = true,
    super.key,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final double birthMoonLongitude;
  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      activeArpProvider(
        ActiveArpQuery(
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          birthMoonLongitude: birthMoonLongitude,
        ),
      ),
    );

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          isEnglish
              ? 'Unable to resolve ARP: $error'
              : 'ARP கணக்கிட முடியவில்லை: $error',
          style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
            color: AlpBrandColors.textSecondary,
          ),
        ),
      ),
      data: (snapshot) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEnglish
                  ? '${snapshot.dashaName} dasha · ${snapshot.rasiName}'
                  : '${snapshot.dashaName} தசா · ${snapshot.rasiName}',
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
            const SizedBox(height: AlpFormLayout.fieldGap),
            RasiGrid(activeRasiName: snapshot.rasiName),
          ],
        );
      },
    );
  }
}
