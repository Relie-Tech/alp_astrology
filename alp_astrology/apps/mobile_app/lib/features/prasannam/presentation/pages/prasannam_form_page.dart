import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_premium_form_scope.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../horoscope/presentation/widgets/horoscope_birth_form_widgets.dart';
import '../../../location/domain/entities/location_place.dart';
import '../../../location/presentation/providers/countries_provider.dart';
import '../../../location/presentation/providers/selected_location_provider.dart';
import '../../../panchangam/presentation/mappers/panchangam_transit_mapper.dart';
import '../../data/prasannam_saved_details.dart';
import '../../domain/prasannam_query.dart';
import 'prasannam_result_page.dart';

/// Prasannam entry form — ALP cream/gold theme.
class PrasannamFormPage extends ConsumerStatefulWidget {
  const PrasannamFormPage({super.key});

  @override
  ConsumerState<PrasannamFormPage> createState() => _PrasannamFormPageState();
}

class _PrasannamFormPageState extends ConsumerState<PrasannamFormPage> {
  final _prashnaController = TextEditingController();
  final _scrollController = ScrollController();
  final _placeSectionKey = GlobalKey();
  final _random = Random();

  bool _saveDetails = false;
  int _formResetKey = 0;
  bool _didLoadSaved = false;

  static const int _minPrashna = 1;
  static const int _maxPrashna = 120;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSaved());
  }

  @override
  void dispose() {
    _prashnaController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _restoreSaved() async {
    if (_didLoadSaved || !mounted) {
      return;
    }
    _didLoadSaved = true;
    final saved = await PrasannamSavedDetails.load();
    if (!mounted) {
      return;
    }
    if (saved == null) {
      await _applyDefaultQueryPlace();
      return;
    }
    setState(() {
      _prashnaController.text = '${saved.prashnaNumber}';
      _saveDetails = true;
    });
    ref.read(selectedLocationProvider.notifier).loadFromClient(
          country: saved.country,
          stateName: saved.state,
          city: saved.city,
          latitude: saved.latitude,
          longitude: saved.longitude,
          timezone: saved.timezone,
        );
  }

  /// Defaults query place to Chennai (same reference as Panchangam).
  Future<void> _applyDefaultQueryPlace() async {
    try {
      await ref.read(locationStartupProvider.future);
      final matches = await ref.read(locationRepositoryProvider).searchCities(
            country: PanchangamTransitMapper.defaultCountry,
            state: PanchangamTransitMapper.defaultState,
            keyword: PanchangamTransitMapper.defaultCity,
            limit: 20,
          );
      if (!mounted) {
        return;
      }

      final preferredCity = PanchangamTransitMapper.defaultCity.toLowerCase();
      LocationPlace? place;
      for (final match in matches) {
        if (match.city.toLowerCase() == preferredCity) {
          place = match;
          break;
        }
      }
      place ??= matches.isEmpty ? null : matches.first;

      if (place != null) {
        ref.read(selectedLocationProvider.notifier).selectCity(place);
        return;
      }
    } catch (_) {
      // Fall through to synthetic coordinates.
    }

    if (!mounted) {
      return;
    }
    ref.read(selectedLocationProvider.notifier).loadFromClient(
          country: PanchangamTransitMapper.defaultCountry,
          stateName: PanchangamTransitMapper.defaultState,
          city: PanchangamTransitMapper.defaultCity,
          latitude: PanchangamTransitMapper.defaultLatitude,
          longitude: PanchangamTransitMapper.defaultLongitude,
          timezone: PanchangamTransitMapper.defaultTimezone,
        );
  }

  void _generateRandomNumber() {
    final value = _random.nextInt(_maxPrashna) + _minPrashna;
    setState(() {
      _prashnaController.text = '$value';
    });
  }

  Future<void> _clearForm() async {
    setState(() {
      _formResetKey++;
      _prashnaController.clear();
      _saveDetails = false;
    });
    await PrasannamSavedDetails.clear();
    if (!mounted) {
      return;
    }
    await _applyDefaultQueryPlace();
  }

  void _scrollToPlace() {
    final context = _placeSectionKey.currentContext;
    if (context == null) {
      return;
    }
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: 0.1,
    );
  }

  String? _validate({required bool isEnglish}) {
    final raw = _prashnaController.text.trim();
    final number = int.tryParse(raw);
    if (number == null || number < _minPrashna || number > _maxPrashna) {
      return isEnglish
          ? 'Enter a Prasanna number between 1 and 120'
          : '1 முதல் 120 வரை பிரசன்ன எண்ணை உள்ளிடவும்';
    }

    final location = ref.read(selectedLocationProvider);
    if (location.country == null || location.country!.trim().isEmpty) {
      return isEnglish ? 'Select country' : 'நாட்டைத் தேர்வு செய்யவும்';
    }
    if (location.stateName == null || location.stateName!.trim().isEmpty) {
      return isEnglish
          ? 'Select state / province'
          : 'மாநிலத்தைத் தேர்வு செய்யவும்';
    }
    if (location.selected == null) {
      return isEnglish
          ? 'Select city from the list'
          : 'பட்டியலிலிருந்து நகரத்தைத் தேர்வு செய்யவும்';
    }
    return null;
  }

  Future<void> _submit({required bool isEnglish}) async {
    final error = _validate(isEnglish: isEnglish);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), duration: const Duration(seconds: 2)),
      );
      return;
    }

    final place = ref.read(selectedLocationProvider).selected!;
    final number = int.parse(_prashnaController.text.trim());

    if (_saveDetails) {
      await PrasannamSavedDetails.save(
        PrasannamSavedDetails(
          prashnaNumber: number,
          country: place.country,
          state: place.state,
          city: place.city,
          latitude: place.latitude,
          longitude: place.longitude,
          timezone: place.timezone,
        ),
      );
    } else {
      await PrasannamSavedDetails.clear();
    }

    if (!mounted) {
      return;
    }

    final query = PrasannamQuery(
      prashnaNumber: number,
      place: place,
      queryMoment: DateTime.now(),
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrasannamResultPage(query: query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(selectedLocationProvider);
    final selected = location.selected;

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final latText = selected == null
            ? '—'
            : selected.latitude.toStringAsFixed(5);
        final lonText = selected == null
            ? '—'
            : selected.longitude.toStringAsFixed(5);
        final tzText = selected?.timezone ?? '—';

        return Scaffold(
          backgroundColor: AlpBrandColors.homeCream,
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'Horary Matrix' : 'பிரசன்னம்',
          ),
          body: AlpPremiumFormScope(
            child: AlpResponsiveScreen(
              top: false,
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: AlpResponsive.pagePadding(context).copyWith(
                        top: 8,
                        bottom: 8,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: AlpResponsive.contentMaxWidth(context),
                          ),
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: const ClampingScrollPhysics(),
                            child: _PrasannamFormShell(
                              key: ValueKey<int>(_formResetKey),
                              isEnglish: isEnglish,
                              child: AlpResponsive.isWideStudio(context)
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Left Studio Column: Seed Projection Generator
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _GoldActionButton(
                                                label: isEnglish
                                                    ? 'Generate Random Number'
                                                    : 'சீரற்ற எண் உருவாக்கு',
                                                isEnglish: isEnglish,
                                                onPressed: _generateRandomNumber,
                                              ),
                                              const SizedBox(
                                                  height: HoroscopeFormLayout
                                                      .fieldGap),
                                              AlpFormTextField(
                                                dense: true,
                                                label: isEnglish
                                                    ? 'Prasanna Number'
                                                    : 'பிரசன்ன எண்',
                                                hint: isEnglish
                                                    ? 'Number between 1 to 120'
                                                    : '1 முதல் 120 வரை',
                                                prefixIcon: Icons.tag_outlined,
                                                controller: _prashnaController,
                                                keyboardType:
                                                    TextInputType.number,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                  LengthLimitingTextInputFormatter(
                                                      3),
                                                ],
                                              ),
                                              const SizedBox(height: 16),
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: AlpBrandColors
                                                      .homeGoldLight
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  border: Border.all(
                                                    color: AlpBrandColors
                                                        .homeGoldBorder
                                                        .withValues(alpha: 0.6),
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .auto_awesome_outlined,
                                                          color: AlpBrandColors
                                                              .homeGold,
                                                          size: 20,
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        Text(
                                                          isEnglish
                                                              ? 'Mathematical Projection'
                                                              : 'கணித முன்கணிப்பு',
                                                          style:
                                                              context.alpFont(
                                                            TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color:
                                                                  AlpBrandColors
                                                                      .homeGold,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      isEnglish
                                                          ? 'The selected seed projects dynamic planetary coordinates and sub-lord alignments with sub-arcsecond accuracy.'
                                                          : 'தேர்ந்தெடுக்கப்பட்ட எண் மூலப்புள்ளி அடிப்படையில் துல்லியமான கிரக மற்றும் உப-அதிபதி நிலைகள் கணக்கிடப்படும்.',
                                                      style: context.alpFont(
                                                        const TextStyle(
                                                          fontSize: 12.5,
                                                          color: AlpBrandColors
                                                              .textSecondary,
                                                          height: 1.4,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 24),
                                        // Right Studio Column: Place of Query & Coordinates
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              HoroscopeFormSectionDivider(
                                                title: isEnglish
                                                    ? 'Place of query'
                                                    : 'கேள்வி இடம்',
                                                isEnglish: isEnglish,
                                              ),
                                              KeyedSubtree(
                                                key: _placeSectionKey,
                                                child:
                                                    HoroscopeBirthPlaceSection(
                                                  isEnglish: isEnglish,
                                                  compact: true,
                                                ),
                                              ),
                                              const SizedBox(
                                                  height: HoroscopeFormLayout
                                                      .fieldGap),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: AlpFormReadOnlyField(
                                                      label: isEnglish
                                                          ? 'Latitude'
                                                          : 'அட்சரேகை',
                                                      value: latText,
                                                      icon: Icons
                                                          .explore_outlined,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: AlpFormReadOnlyField(
                                                      label: isEnglish
                                                          ? 'Longitude'
                                                          : 'தீர்க்கரேகை',
                                                      value: lonText,
                                                      icon: Icons
                                                          .explore_outlined,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                  height: HoroscopeFormLayout
                                                      .fieldGap),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Expanded(
                                                    child: AlpFormReadOnlyField(
                                                      label: isEnglish
                                                          ? 'Time Zone'
                                                          : 'நேர மண்டலம்',
                                                      value: tzText,
                                                      icon: Icons
                                                          .language_outlined,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  SizedBox(
                                                    height: 44,
                                                    child: OutlinedButton(
                                                      onPressed:
                                                          _scrollToPlace,
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        foregroundColor:
                                                            AlpBrandColors
                                                                .homeGold,
                                                        side: const BorderSide(
                                                          color: AlpBrandColors
                                                              .homeGoldBorder,
                                                        ),
                                                        shape:
                                                          RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                        ),
                                                        padding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 14,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        isEnglish
                                                            ? 'Modify'
                                                            : 'மாற்று',
                                                        style: AlpTypography
                                                            .forLanguage(
                                                          isEnglish: isEnglish,
                                                          textStyle:
                                                              const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _GoldActionButton(
                                          label: isEnglish
                                              ? 'Generate Random Number'
                                              : 'சீரற்ற எண் உருவாக்கு',
                                          isEnglish: isEnglish,
                                          onPressed: _generateRandomNumber,
                                        ),
                                        const SizedBox(
                                            height:
                                                HoroscopeFormLayout.fieldGap),
                                        AlpFormTextField(
                                          dense: true,
                                          label: isEnglish
                                              ? 'Prasanna Number'
                                              : 'பிரசன்ன எண்',
                                          hint: isEnglish
                                              ? 'Number between 1 to 120'
                                              : '1 முதல் 120 வரை',
                                          prefixIcon: Icons.tag_outlined,
                                          controller: _prashnaController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(3),
                                          ],
                                        ),
                                        HoroscopeFormSectionDivider(
                                          title: isEnglish
                                              ? 'Place of query'
                                              : 'கேள்வி இடம்',
                                          isEnglish: isEnglish,
                                        ),
                                        KeyedSubtree(
                                          key: _placeSectionKey,
                                          child: HoroscopeBirthPlaceSection(
                                            isEnglish: isEnglish,
                                            compact: true,
                                          ),
                                        ),
                                        const SizedBox(
                                            height:
                                                HoroscopeFormLayout.fieldGap),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AlpFormReadOnlyField(
                                                label: isEnglish
                                                    ? 'Latitude'
                                                    : 'அட்சரேகை',
                                                value: latText,
                                                icon: Icons.explore_outlined,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: AlpFormReadOnlyField(
                                                label: isEnglish
                                                    ? 'Longitude'
                                                    : 'தீர்க்கரேகை',
                                                value: lonText,
                                                icon: Icons.explore_outlined,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                            height:
                                                HoroscopeFormLayout.fieldGap),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              child: AlpFormReadOnlyField(
                                                label: isEnglish
                                                    ? 'Time Zone'
                                                    : 'நேர மண்டலம்',
                                                value: tzText,
                                                icon: Icons.language_outlined,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            SizedBox(
                                              height: 44,
                                              child: OutlinedButton(
                                                onPressed: _scrollToPlace,
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      AlpBrandColors.homeGold,
                                                  side: const BorderSide(
                                                    color: AlpBrandColors
                                                        .homeGoldBorder,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 14,
                                                  ),
                                                ),
                                                child: Text(
                                                  isEnglish
                                                      ? 'Modify'
                                                      : 'மாற்று',
                                                  style:
                                                      AlpTypography.forLanguage(
                                                    isEnglish: isEnglish,
                                                    textStyle: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _PrasannamActionBar(
                    isEnglish: isEnglish,
                    saveDetails: _saveDetails,
                    onSaveDetailsChanged: (value) =>
                        setState(() => _saveDetails = value),
                    onClear: () {
                      _clearForm();
                    },
                    onSubmit: () => _submit(isEnglish: isEnglish),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PrasannamFormShell extends StatelessWidget {
  const _PrasannamFormShell({
    required this.isEnglish,
    required this.child,
    super.key,
  });

  final bool isEnglish;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HoroscopeFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HoroscopeFormLayout.cardRadius),
        child: ColoredBox(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AlpBrandColors.primaryGradient,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoroscopeFormLayout.cardPadding,
                  12,
                  HoroscopeFormLayout.cardPadding,
                  HoroscopeFormLayout.cardPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AlpBrandColors.homeCream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AlpBrandColors.homeGoldBorder,
                              width: 1.2,
                            ),
                          ),
                          child: const Icon(
                            Icons.psychology_outlined,
                            color: AlpBrandColors.homeGold,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEnglish
                                ? 'Enter Prasannam details'
                                : 'பிரசன்னம் விவரங்கள் உள்ளிடவும்',
                            style: AlpTypography.forLanguage(
                              isEnglish: isEnglish,
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AlpBrandColors.homeGold,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: HoroscopeFormLayout.sectionGap),
                    child,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldActionButton extends StatelessWidget {
  const _GoldActionButton({
    required this.label,
    required this.isEnglish,
    required this.onPressed,
  });

  final String label;
  final bool isEnglish;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    return SizedBox(
      height: 46,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AlpBrandColors.homeGoldGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: labelFont.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrasannamActionBar extends StatelessWidget {
  const _PrasannamActionBar({
    required this.isEnglish,
    required this.saveDetails,
    required this.onSaveDetailsChanged,
    required this.onClear,
    required this.onSubmit,
  });

  final bool isEnglish;
  final bool saveDetails;
  final ValueChanged<bool> onSaveDetailsChanged;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final pageH = AlpResponsive.pageHorizontalPadding(context);
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Container(
      padding: EdgeInsets.fromLTRB(
        pageH,
        8,
        pageH,
        bottom > 0 ? bottom + 6 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.75),
          ),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => onSaveDetailsChanged(!saveDetails),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Checkbox(
                      value: saveDetails,
                      activeColor: AlpBrandColors.homeGold,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (checked) =>
                          onSaveDetailsChanged(checked ?? false),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isEnglish ? 'Save details' : 'விவரங்களை சேமி',
                      style: labelFont.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AlpBrandColors.homeGoldLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: onClear,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AlpBrandColors.homeGold,
                      side: const BorderSide(
                        color: AlpBrandColors.homeGoldBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isEnglish ? 'Clear' : 'அழி',
                      style: labelFont.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _GoldActionButton(
                  label: isEnglish ? 'Submit' : 'சமர்ப்பி',
                  isEnglish: isEnglish,
                  onPressed: onSubmit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
