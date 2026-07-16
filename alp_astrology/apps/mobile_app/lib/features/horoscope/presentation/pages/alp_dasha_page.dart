import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../providers/engine_provider.dart';
import '../screens/alp_dasha_hierarchy_tab.dart';
import '../widgets/horoscope_result_toolbar.dart';

/// Standalone ALP dasha hierarchy screen (opened from the Kundali strip).
class AlpDashaPage extends ConsumerStatefulWidget {
  const AlpDashaPage({
    required this.birthDetails,
    required this.result,
    required this.eventMoment,
    super.key,
  });

  final BirthDetails birthDetails;
  final HoroscopeResult result;
  final DateTime eventMoment;

  @override
  ConsumerState<AlpDashaPage> createState() => _AlpDashaPageState();
}

class _AlpDashaPageState extends ConsumerState<AlpDashaPage> {
  late DateTime _eventMoment;
  HoroscopeResult? _cachedEventResult;

  @override
  void initState() {
    super.initState();
    _eventMoment = _clampEventMoment(widget.eventMoment);
    _cachedEventResult = widget.result;
  }

  DateTime _clampEventMoment(DateTime moment) {
    final birth = widget.birthDetails.dateTimeOfBirth;
    return moment.isBefore(birth) ? birth : moment;
  }

  void _applyEventResult(HoroscopeResult value) {
    _cachedEventResult = value;
  }

  @override
  Widget build(BuildContext context) {
    final clampedEvent = _clampEventMoment(_eventMoment);
    final eventQuery = HoroscopeEventQuery(
      base: widget.birthDetails,
      eventMoment: clampedEvent,
    );
    final eventResultAsync = ref.watch(horoscopeEventResultProvider(eventQuery));
    ref.listen(horoscopeEventResultProvider(eventQuery), (previous, next) {
      next.whenData(_applyEventResult);
    });
    final result = eventResultAsync.when(
      data: (value) => value,
      loading: () => _cachedEventResult ?? widget.result,
      error: (_, __) => _cachedEventResult ?? widget.result,
    );

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'ALP Dasha' : 'ALP தசா',
          ),
          body: AlpResponsiveScreen(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AlpFormLayout.pageH,
                    8,
                    AlpFormLayout.pageH,
                    6,
                  ),
                  child: HoroscopeResultToolbar(
                    birthDetails: widget.birthDetails,
                    eventMoment: clampedEvent,
                    isEnglish: isEnglish,
                    onEventChanged: (moment) {
                      setState(() {
                        _eventMoment = _clampEventMoment(moment);
                      });
                    },
                  ),
                ),
                Expanded(
                  child: AlpDashaHierarchyTab(
                    result: result,
                    birthDetails: widget.birthDetails,
                    eventMoment: clampedEvent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
