import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/alp_boundary_display_mapper.dart';
import '../providers/horoscope_alp_boundary_provider.dart';

/// ALP rasi and nakshatra pulli steppers above the horoscope tab bar.
///
/// Arrow taps update labels immediately (local engine) then notify the parent.
class HoroscopeAlpNavigationStrip extends ConsumerStatefulWidget {
  const HoroscopeAlpNavigationStrip({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    required this.onEventChanged,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final ValueChanged<DateTime> onEventChanged;

  @override
  ConsumerState<HoroscopeAlpNavigationStrip> createState() =>
      _HoroscopeAlpNavigationStripState();
}

class _HoroscopeAlpNavigationStripState
    extends ConsumerState<HoroscopeAlpNavigationStrip> {
  static const _engine = AlpLinearBoundaryTimeEngine();

  /// Local event used for instant label refresh (may lead parent slightly).
  DateTime? _localEventMoment;

  DateTime get _effectiveEvent => _localEventMoment ?? widget.eventMoment;

  @override
  void didUpdateWidget(covariant HoroscopeAlpNavigationStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventMoment.millisecondsSinceEpoch !=
        widget.eventMoment.millisecondsSinceEpoch) {
      // Parent caught up — drop optimistic override.
      _localEventMoment = null;
    }
  }

  AlpTimeWindow _windowFor(DateTime eventMoment, double lagnaLongitude) {
    return _engine.calculateBoundariesSync(
      birthLagnaLongitude: lagnaLongitude,
      birthDateTime: widget.birthDetails.dateTimeOfBirth,
      eventLocalDateTime: eventMoment,
    );
  }

  void _goTo(DateTime target) {
    final birth = widget.birthDetails.dateTimeOfBirth;
    final clamped = target.isBefore(birth) ? birth : target;
    if (clamped.millisecondsSinceEpoch ==
        _effectiveEvent.millisecondsSinceEpoch) {
      return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _localEventMoment = clamped;
    });
    widget.onEventChanged(clamped);
  }

  void _stepPada({required bool forward}) {
    final lagnaLongitude = widget.result.lagnamResult.longitude;
    if (lagnaLongitude == null) {
      return;
    }
    final birth = widget.birthDetails.dateTimeOfBirth;
    final event = _effectiveEvent;
    final target = forward
        ? AlpBoundaryNavigator.nextPadaMoment(
            birthLagnaLongitude: lagnaLongitude,
            birthDateTime: birth,
            eventMoment: event,
          )
        : AlpBoundaryNavigator.previousPadaMoment(
            birthLagnaLongitude: lagnaLongitude,
            birthDateTime: birth,
            eventMoment: event,
          );
    _goTo(target);
  }

  void _stepRashi({required bool forward}) {
    final lagnaLongitude = widget.result.lagnamResult.longitude;
    if (lagnaLongitude == null) {
      return;
    }
    final birth = widget.birthDetails.dateTimeOfBirth;
    final event = _effectiveEvent;
    final target = forward
        ? AlpBoundaryNavigator.nextRashiMoment(
            birthLagnaLongitude: lagnaLongitude,
            birthDateTime: birth,
            eventMoment: event,
          )
        : AlpBoundaryNavigator.previousRashiMoment(
            birthLagnaLongitude: lagnaLongitude,
            birthDateTime: birth,
            eventMoment: event,
          );
    _goTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final lagnaLongitude = widget.result.lagnamResult.longitude;
    if (lagnaLongitude == null) {
      return const SizedBox.shrink();
    }

    final eventMoment = _effectiveEvent;
    final AlpTimeWindow window;
    if (_localEventMoment != null) {
      window = _windowFor(eventMoment, lagnaLongitude);
    } else {
      final query = HoroscopeAlpBoundaryQuery(
        birthDetails: widget.birthDetails,
        eventMoment: eventMoment,
        birthLagnaLongitude: lagnaLongitude,
      );
      window = ref.watch(horoscopeAlpBoundaryProvider(query));
    }

    final model = AlpBoundaryDisplayMapper.fromTimeWindow(
      window: window,
      birthLagnaLongitude: lagnaLongitude,
      isEnglish: widget.isEnglish,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        0,
        AlpFormLayout.pageH,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: _AlpNavCell(
              label: model.alpRashiNavLabel,
              isEnglish: widget.isEnglish,
              onPrevious: () => _stepRashi(forward: false),
              onNext: () => _stepRashi(forward: true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _AlpNavCell(
              label: model.alpPulliNavLabel,
              isEnglish: widget.isEnglish,
              onPrevious: () => _stepPada(forward: false),
              onNext: () => _stepPada(forward: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlpNavCell extends StatelessWidget {
  const _AlpNavCell({
    required this.label,
    required this.isEnglish,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final bool isEnglish;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final textFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
          ),
        ),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              _NavArrowButton(
                icon: Icons.chevron_left_rounded,
                onTap: onPrevious,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: Text(
                    label,
                    key: ValueKey<String>(label),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textFont.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ),
              _NavArrowButton(
                icon: Icons.chevron_right_rounded,
                onTap: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  const _NavArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.35),
      child: InkWell(
        onTap: onTap,
        splashColor: AlpBrandColors.homeGold.withValues(alpha: 0.28),
        highlightColor: AlpBrandColors.homeGold.withValues(alpha: 0.14),
        child: SizedBox(
          width: 42,
          height: 40,
          child: Icon(
            icon,
            size: 24,
            color: AlpBrandColors.homeGold,
          ),
        ),
      ),
    );
  }
}
