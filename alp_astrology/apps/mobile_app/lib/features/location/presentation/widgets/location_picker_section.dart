import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../domain/entities/location_place.dart';
import '../providers/city_search_provider.dart';
import '../providers/countries_provider.dart';
import '../providers/selected_location_provider.dart';
import 'add_new_location_sheet.dart';

/// Predefined popular cities for instant 1-tap selection without typing.
const _popularCities = [
  LocationPlace(
    locationId: 'india|tamil nadu|chennai',
    city: 'Chennai',
    state: 'Tamil Nadu',
    country: 'India',
    latitude: 13.0827,
    longitude: 80.2707,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'india|tamil nadu|coimbatore',
    city: 'Coimbatore',
    state: 'Tamil Nadu',
    country: 'India',
    latitude: 11.0168,
    longitude: 76.9558,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'india|tamil nadu|madurai',
    city: 'Madurai',
    state: 'Tamil Nadu',
    country: 'India',
    latitude: 9.9252,
    longitude: 78.1198,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'india|tamil nadu|tiruchirappalli',
    city: 'Tiruchirappalli',
    state: 'Tamil Nadu',
    country: 'India',
    latitude: 10.7905,
    longitude: 78.7047,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'india|karnataka|bengaluru',
    city: 'Bengaluru',
    state: 'Karnataka',
    country: 'India',
    latitude: 12.9716,
    longitude: 77.5946,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'singapore|central singapore|singapore',
    city: 'Singapore',
    state: 'Central Singapore',
    country: 'Singapore',
    latitude: 1.3521,
    longitude: 103.8198,
    timezone: 'Asia/Singapore',
  ),
  LocationPlace(
    locationId: 'malaysia|kuala lumpur|kuala lumpur',
    city: 'Kuala Lumpur',
    state: 'Kuala Lumpur',
    country: 'Malaysia',
    latitude: 3.1390,
    longitude: 101.6869,
    timezone: 'Asia/Kuala_Lumpur',
  ),
  LocationPlace(
    locationId: 'united arab emirates|dubai|dubai',
    city: 'Dubai',
    state: 'Dubai',
    country: 'United Arab Emirates',
    latitude: 25.2048,
    longitude: 55.2708,
    timezone: 'Asia/Dubai',
  ),
  LocationPlace(
    locationId: 'united kingdom|england|london',
    city: 'London',
    state: 'England',
    country: 'United Kingdom',
    latitude: 51.5074,
    longitude: -0.1278,
    timezone: 'Europe/London',
  ),
  LocationPlace(
    locationId: 'united states|new york|new york',
    city: 'New York',
    state: 'New York',
    country: 'United States',
    latitude: 40.7128,
    longitude: -74.0060,
    timezone: 'America/New_York',
  ),
  LocationPlace(
    locationId: 'sri lanka|western|colombo',
    city: 'Colombo',
    state: 'Western',
    country: 'Sri Lanka',
    latitude: 6.9271,
    longitude: 79.8612,
    timezone: 'Asia/Colombo',
  ),
  LocationPlace(
    locationId: 'canada|ontario|toronto',
    city: 'Toronto',
    state: 'Ontario',
    country: 'Canada',
    latitude: 43.6532,
    longitude: -79.3832,
    timezone: 'America/Toronto',
  ),
  LocationPlace(
    locationId: 'australia|new south wales|sydney',
    city: 'Sydney',
    state: 'New South Wales',
    country: 'Australia',
    latitude: -33.8688,
    longitude: 151.2093,
    timezone: 'Australia/Sydney',
  ),
  LocationPlace(
    locationId: 'india|maharashtra|mumbai',
    city: 'Mumbai',
    state: 'Maharashtra',
    country: 'India',
    latitude: 19.0760,
    longitude: 72.8777,
    timezone: 'Asia/Kolkata',
  ),
  LocationPlace(
    locationId: 'india|delhi|delhi',
    city: 'Delhi',
    state: 'Delhi',
    country: 'India',
    latitude: 28.6139,
    longitude: 77.2090,
    timezone: 'Asia/Kolkata',
  ),
];

/// Offline global city search & country → state → city birth-place picker.
class LocationPickerSection extends ConsumerStatefulWidget {
  const LocationPickerSection({
    required this.isEnglish,
    this.compact = false,
    super.key,
  });

  final bool isEnglish;
  final bool compact;

  @override
  ConsumerState<LocationPickerSection> createState() =>
      _LocationPickerSectionState();
}

class _LocationPickerSectionState extends ConsumerState<LocationPickerSection> {
  bool _showManualCascade = false;

  @override
  void initState() {
    super.initState();
    // Warm city DB in background while country/state use the fast index.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationStartupProvider);
    });
  }

  bool get _isEnglish => widget.isEnglish;

  Future<void> _openCitySearchSheet() async {
    final picked = await showModalBottomSheet<LocationPlace>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _GlobalCitySearchSheet(
          isEnglish: _isEnglish,
        );
      },
    );

    if (picked != null) {
      ref.read(selectedLocationProvider.notifier).selectCity(picked);
      setState(() {});
    }
  }

  Future<void> _openAddNewLocationSheet({String? initialCity}) async {
    final place = await AddNewLocationSheet.show(
      context,
      isEnglish: _isEnglish,
      initialCity: initialCity,
      initialState: ref.read(selectedLocationProvider).stateName,
      initialCountry: ref.read(selectedLocationProvider).country,
    );
    if (place != null && mounted) {
      setState(() {});
    }
  }

  Future<void> _pickFromList({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String> onSelected,
  }) async {
    if (options.isEmpty) {
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _SearchableListSheet(
          title: title,
          options: options,
          current: current,
        );
      },
    );

    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selection = ref.watch(selectedLocationProvider);
    final countriesAsync = ref.watch(countriesProvider);
    final statesAsync = selection.country == null
        ? const AsyncValue<List<String>>.data([])
        : ref.watch(statesProvider(selection.country!));

    final fieldGap = widget.compact ? 8.0 : AlpFormLayout.fieldGap;

    // 1. Confirmed selection display card
    if (selection.hasSelection) {
      final place = selection.selected!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              border: Border.all(
                color: AlpBrandColors.homeGold.withValues(alpha: 0.4),
                width: 1.2,
              ),
              boxShadow: AlpBrandColors.homeCardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AlpBrandColors.homeCream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AlpBrandColors.homeGoldBorder),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: AlpBrandColors.homeGold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${place.city}, ${place.state}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.alpFont(const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AlpBrandColors.textPrimary,
                        )),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${place.country} • ${place.latitude.toStringAsFixed(2)}°, ${place.longitude.toStringAsFixed(2)}° • ${place.timezone}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.alpFont(TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AlpBrandColors.textSecondary,
                        )),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _openCitySearchSheet,
                  style: TextButton.styleFrom(
                    foregroundColor: AlpBrandColors.primary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  child: Text(
                    _isEnglish ? 'Change' : 'மாற்று',
                    style: context.alpFont(const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    )),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => _openAddNewLocationSheet(),
                icon: const Icon(Icons.add_location_alt_rounded, size: 14, color: Color(0xFFE65100)),
                label: Text(
                  _isEnglish ? '+ Add New Location' : '+ புதிய ஊர் சேர்க்க',
                  style: context.alpFont(const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE65100),
                  )),
                ),
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
              _buildFilterToggle(),
            ],
          ),
          if (_showManualCascade) _buildManualCascade(countriesAsync, statesAsync, selection, fieldGap),
        ],
      );
    }

    // 2. Unselected state: Tap-to-Search Card (Opens full search sheet pinned above keyboard)
    final searchCard = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AlpFormLabel(
          text: _isEnglish ? 'Birth City / Place' : 'பிறந்த நகரம் / ஊர்',
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _openCitySearchSheet,
          borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: widget.compact ? 12 : 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              border: Border.all(
                color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AlpBrandColors.homeGold.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.travel_explore,
                  size: AlpFormLayout.iconSize,
                  color: AlpBrandColors.homeGold,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isEnglish
                        ? 'Search city (e.g. Chennai, London, Singapore…)'
                        : 'நகரத்தைத் தேடவும் (எ.கா: சென்னை, லண்டன்…)',
                    style: context.alpFont(TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AlpBrandColors.textSecondary.withValues(alpha: 0.8),
                    )),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AlpBrandColors.homeCream, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AlpBrandColors.homeGoldBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search,
                        size: 14,
                        color: AlpBrandColors.homeGold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isEnglish ? 'Search' : 'தேடு',
                        style: context.alpFont(const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AlpBrandColors.homeGold,
                        )),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        searchCard,
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => _openAddNewLocationSheet(),
              icon: const Icon(Icons.add_location_alt_rounded, size: 15, color: Color(0xFFE65100)),
              label: Text(
                _isEnglish ? '+ Add New Location' : '+ புதிய ஊர் சேர்க்க',
                style: context.alpFont(const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE65100),
                )),
              ),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
            _buildFilterToggle(),
          ],
        ),
        if (_showManualCascade) _buildManualCascade(countriesAsync, statesAsync, selection, fieldGap),
      ],
    );
  }

  Widget _buildFilterToggle() {
    return Align(
      alignment: Alignment.centerRight,
      widthFactor: 1.0,
      child: TextButton.icon(
        onPressed: () => setState(() => _showManualCascade = !_showManualCascade),
        icon: Icon(
          _showManualCascade ? Icons.keyboard_arrow_up : Icons.tune,
          size: 16,
          color: AlpBrandColors.homeGold,
        ),
        label: Text(
          _showManualCascade
              ? (_isEnglish ? 'Hide Country/State filters' : 'வடிகட்டிகளை மறை')
              : (_isEnglish ? 'Browse by Country & State' : 'நாடு & மாநிலம் வாரியாக'),
          style: context.alpFont(const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AlpBrandColors.homeGold,
          )),
        ),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        ),
      ),
    );
  }

  Widget _buildManualCascade(
    AsyncValue<List<String>> countriesAsync,
    AsyncValue<List<String>> statesAsync,
    SelectedLocationState selection,
    double fieldGap,
  ) {
    final citiesReady = ref.watch(locationStartupProvider);
    final indexLoading = countriesAsync.isLoading;
    final indexError = countriesAsync.hasError;
    final cityDbLoading = citiesReady.isLoading;

    final countryField = countriesAsync.when(
      loading: () => AlpFormDropdownField(
        label: _isEnglish ? 'Country' : 'நாடு',
        value: selection.country,
        placeholder:
            _isEnglish ? 'Loading countries…' : 'நாடுகள் ஏற்றப்படுகிறது…',
        icon: Icons.public_outlined,
        onTap: () {},
        enabled: false,
        loading: true,
        dense: widget.compact,
      ),
      error: (_, __) => AlpFormDropdownField(
        label: _isEnglish ? 'Country' : 'நாடு',
        value: selection.country ?? 'India',
        placeholder: _isEnglish ? 'Tap to pick fallback' : 'Fallback தேர்வு',
        icon: Icons.public_outlined,
        dense: widget.compact,
        onTap: () => _pickFromList(
          title: _isEnglish ? 'Select Country' : 'நாடு தேர்வு',
          options: const [
            'India',
            'United States',
            'United Kingdom',
            'Singapore',
            'Malaysia',
            'Sri Lanka',
            'Australia',
            'Canada',
            'United Arab Emirates',
          ],
          current: selection.country,
          onSelected: (country) {
            ref.read(selectedLocationProvider.notifier).selectCountry(country);
          },
        ),
      ),
      data: (countries) => AlpFormDropdownField(
        label: _isEnglish ? 'Country' : 'நாடு',
        value: selection.country,
        placeholder: _isEnglish ? 'Select country' : 'நாட்டைத் தேர்வு செய்யவும்',
        icon: Icons.public_outlined,
        dense: widget.compact,
        onTap: () => _pickFromList(
          title: _isEnglish ? 'Select Country' : 'நாடு தேர்வு',
          options: countries,
          current: selection.country,
          onSelected: (country) {
            ref.read(selectedLocationProvider.notifier).selectCountry(country);
          },
        ),
      ),
    );

    final stateField = statesAsync.when(
      loading: () => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName,
        placeholder:
            _isEnglish ? 'Loading states…' : 'மாநிலங்கள் ஏற்றப்படுகிறது…',
        icon: Icons.map_outlined,
        onTap: () {},
        enabled: false,
        loading: true,
        dense: widget.compact,
      ),
      error: (_, __) => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName ?? 'Tamil Nadu',
        placeholder: _isEnglish ? 'Tap to pick fallback' : 'மாநிலம் தேர்வு',
        icon: Icons.map_outlined,
        dense: widget.compact,
        onTap: () => _pickFromList(
          title: _isEnglish ? 'Select State' : 'மாநிலம் தேர்வு',
          options: const [
            'Tamil Nadu',
            'Karnataka',
            'Kerala',
            'Andhra Pradesh',
            'Telangana',
            'Maharashtra',
            'Delhi',
            'Gujarat',
            'West Bengal',
            'Rajasthan',
            'Uttar Pradesh',
          ],
          current: selection.stateName,
          onSelected: (stateName) {
            ref
                .read(selectedLocationProvider.notifier)
                .selectState(stateName);
          },
        ),
      ),
      data: (states) => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName,
        placeholder: _isEnglish ? 'Select state' : 'மாநிலத்தைத் தேர்வு செய்யவும்',
        icon: Icons.map_outlined,
        enabled: selection.country != null && !indexLoading,
        dense: widget.compact,
        onTap: selection.country == null
            ? () {}
            : () => _pickFromList(
                  title: _isEnglish ? 'Select State' : 'மாநிலம் தேர்வு',
                  options: states,
                  current: selection.stateName,
                  onSelected: (stateName) {
                    ref
                        .read(selectedLocationProvider.notifier)
                        .selectState(stateName);
                  },
                ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (indexLoading ||
              cityDbLoading ||
              indexError ||
              citiesReady.hasError)
            _LocationStatusBanner(
              isEnglish: _isEnglish,
              indexLoading: indexLoading,
              cityDbLoading: cityDbLoading && !indexLoading,
              hasError: indexError || citiesReady.hasError,
              onRetry: () {
                ref.invalidate(locationIndexProvider);
                ref.invalidate(locationStartupProvider);
                ref.invalidate(countriesProvider);
                if (selection.country != null) {
                  ref.invalidate(statesProvider(selection.country!));
                }
              },
            ),
          if (widget.compact)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: countryField),
                const SizedBox(width: 8),
                Expanded(child: stateField),
              ],
            )
          else ...[
            countryField,
            SizedBox(height: fieldGap),
            stateField,
          ],
        ],
      ),
    );
  }
}

class _LocationStatusBanner extends StatelessWidget {
  const _LocationStatusBanner({
    required this.isEnglish,
    required this.indexLoading,
    required this.cityDbLoading,
    required this.hasError,
    required this.onRetry,
  });

  final bool isEnglish;
  final bool indexLoading;
  final bool cityDbLoading;
  final bool hasError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = hasError
        ? (isEnglish
            ? 'Location list failed to load.'
            : 'இடப் பட்டியல் ஏற்ற முடியவில்லை.')
        : indexLoading
            ? (isEnglish
                ? 'Loading countries & states…'
                : 'நாடு / மாநிலம் ஏற்றப்படுகிறது…')
            : (isEnglish
                ? 'Preparing city list in background…'
                : 'நகரப் பட்டியல் பின்னணியில் தயாராகிறது…');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: hasError ? const Color(0xFFFFF1F0) : const Color(0xFFFFF8EF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError
              ? const Color(0xFFFFC9C4)
              : AlpBrandColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          if (!hasError)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(Icons.error_outline, size: 18, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.alpFont(TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: hasError
                    ? Colors.red.shade800
                    : AlpBrandColors.textPrimary,
              )),
            ),
          ),
          if (hasError)
            TextButton(
              onPressed: onRetry,
              child: Text(
                isEnglish ? 'Retry' : 'மீண்டும்',
                style: context.alpFont(const TextStyle(
                  fontWeight: FontWeight.w700,
                )),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dedicated Global City Search Modal Bottom Sheet that sits directly above the keyboard.
/// Guarantees that keyboard NEVER obscures city suggestions.
class _GlobalCitySearchSheet extends ConsumerStatefulWidget {
  const _GlobalCitySearchSheet({
    required this.isEnglish,
  });

  final bool isEnglish;

  @override
  ConsumerState<_GlobalCitySearchSheet> createState() =>
      _GlobalCitySearchSheetState();
}

class _GlobalCitySearchSheetState
    extends ConsumerState<_GlobalCitySearchSheet> {
  late final TextEditingController _searchController;
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isEnglish = widget.isEnglish;
    final query = _searchController.text.trim();

    final resultsAsync = query.length >= 2
        ? ref.watch(globalCitySearchProvider(query))
        : null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: screenHeight * 0.88,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sheet Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AlpBrandColors.homeCream,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AlpBrandColors.homeGoldBorder),
                    ),
                    child: const Icon(
                      Icons.travel_explore,
                      size: 20,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEnglish ? 'Search Birth City' : 'பிறந்த ஊர் தேடுக',
                          style: context.alpFont(const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.textPrimary,
                          )),
                        ),
                        Text(
                          isEnglish
                              ? '33,700+ Worldwide Cities (Offline)'
                              : 'உலகளாவிய 33,700+ நகரங்கள்',
                          style: context.alpFont(TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AlpBrandColors.textSecondary,
                          )),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final added = await AddNewLocationSheet.show(
                        context,
                        isEnglish: isEnglish,
                        initialCity: _searchController.text.trim(),
                      );
                      if (added != null && context.mounted) {
                        Navigator.of(context).pop(added);
                      }
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: const Color(0xFFE65100),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    icon: const Icon(Icons.add_location_alt_rounded, size: 16),
                    label: Text(
                      isEnglish ? '+ Add' : '+ புதிய ஊர்',
                      style: context.alpFont(const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      )),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 22),
                    color: AlpBrandColors.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Search Input Field (Pinned at the top!)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (_) => setState(() {}),
                style: context.alpFont(const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AlpBrandColors.textPrimary,
                )),
                decoration: InputDecoration(
                  hintText: isEnglish
                      ? 'Type city name (e.g. Chennai, London, Singapore)'
                      : 'நகரத்தின் பெயர் (எ.கா: சென்னை, லண்டன், சிங்கப்பூர்)',
                  hintStyle: context.alpFont(TextStyle(
                    fontSize: 13,
                    color: AlpBrandColors.textSecondary.withValues(alpha: 0.65),
                  )),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AlpBrandColors.homeGold,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel, size: 20),
                          color: AlpBrandColors.textSecondary,
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF7F8FC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AlpBrandColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            if (query.length >= 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: InkWell(
                  onTap: () async {
                    final added = await AddNewLocationSheet.show(
                      context,
                      isEnglish: isEnglish,
                      initialCity: query,
                    );
                    if (added != null && context.mounted) {
                      Navigator.of(context).pop(added);
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add_location_alt_rounded, size: 15, color: Color(0xFFE65100)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isEnglish
                                ? "Can't find '$query'? Tap here to add as new location"
                                : "'$query' கிடைக்கவில்லையா? புதிய ஊராகச் சேர்க்க தட்டவும்",
                            style: context.alpFont(const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE65100),
                            )),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 11, color: Color(0xFFE65100)),
                      ],
                    ),
                  ),
                ),
              ),
            // Result list or popular cities (Expands into all remaining height directly above keyboard!)
            Expanded(
              child: _buildResultsView(context, query, resultsAsync, isEnglish),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsView(
    BuildContext context,
    String query,
    AsyncValue<List<LocationPlace>>? resultsAsync,
    bool isEnglish,
  ) {
    // A. Show popular quick-pick cities if search query is short
    if (query.length < 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.stars_rounded,
                  size: 16,
                  color: AlpBrandColors.homeGold,
                ),
                const SizedBox(width: 6),
                Text(
                  isEnglish ? 'Popular Cities' : 'பிரபலமான நகரங்கள்',
                  style: context.alpFont(const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.homeGold,
                  )),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _popularCities.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: Colors.grey.withValues(alpha: 0.12),
              ),
              itemBuilder: (context, index) {
                final place = _popularCities[index];
                return _buildPlaceTile(context, place);
              },
            ),
          ),
        ],
      );
    }

    // B. Live global query results
    if (resultsAsync == null) {
      return const SizedBox.shrink();
    }

    return resultsAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AlpBrandColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish ? 'Searching 33,700+ cities…' : 'நகரங்கள் தேடப்படுகிறது…',
              style: context.alpFont(TextStyle(
                fontSize: 12,
                color: AlpBrandColors.textSecondary,
              )),
            ),
          ],
        ),
      ),
      error: (err, stack) {
        debugPrint('[LocationPicker] Error loading cities for "$query": $err\n$stack');
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  size: 36,
                  color: AlpBrandColors.primary.withValues(alpha: 0.8),
                ),
                const SizedBox(height: 10),
                Text(
                  isEnglish ? 'Searching 33,700+ cities…' : 'நகரங்கள் ஏற்றப்படுகிறது…',
                  textAlign: TextAlign.center,
                  style: context.alpFont(const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textPrimary,
                  )),
                ),
                const SizedBox(height: 6),
                Text(
                  isEnglish
                      ? 'Tap below to retry search'
                      : 'தேடலை மீண்டும் தொடங்க பொத்தானை அழுத்தவும்',
                  textAlign: TextAlign.center,
                  style: context.alpFont(TextStyle(
                    fontSize: 12,
                    color: AlpBrandColors.textSecondary,
                  )),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.invalidate(globalCitySearchProvider(query));
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(isEnglish ? 'Retry' : 'மீண்டும் முயற்சிக்க'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AlpBrandColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      data: (cities) {
        if (cities.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 40,
                    color: Colors.grey.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isEnglish
                        ? 'No cities found matching "$query"'
                        : '"$query" என்ற பெயரில் நகரங்கள் இல்லை',
                    textAlign: TextAlign.center,
                    style: context.alpFont(const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AlpBrandColors.textPrimary,
                    )),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEnglish
                        ? 'Try checking spelling or use the Country & State filter below.'
                        : 'எழுத்துப் பிழையைச் சரிபார்க்கவும் அல்லது நாடு/மாநிலம் வரியாகத் தேடவும்.',
                    textAlign: TextAlign.center,
                    style: context.alpFont(TextStyle(
                      fontSize: 12,
                      color: AlpBrandColors.textSecondary,
                    )),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final added = await AddNewLocationSheet.show(
                        context,
                        isEnglish: isEnglish,
                        initialCity: query,
                      );
                      if (added != null && context.mounted) {
                        Navigator.of(context).pop(added);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add_location_alt_rounded, size: 18),
                    label: Text(
                      isEnglish
                          ? 'ADD "' + query + '" AS NEW LOCATION'
                          : '"' + query + '"-ஐ புதிய ஊராகச் சேர்க்க',
                      style: context.alpFont(const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      )),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount: cities.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.12),
          ),
          itemBuilder: (context, index) {
            final place = cities[index];
            return _buildPlaceTile(context, place);
          },
        );
      },
    );
  }

  Widget _buildPlaceTile(BuildContext context, LocationPlace place) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AlpBrandColors.homeCream,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.location_on_outlined,
          size: 20,
          color: AlpBrandColors.homeGold,
        ),
      ),
      title: Text(
        place.city,
        style: context.alpFont(const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AlpBrandColors.textPrimary,
        )),
      ),
      subtitle: Text(
        '${place.state}, ${place.country}',
        style: context.alpFont(TextStyle(
          fontSize: 11.5,
          color: AlpBrandColors.textSecondary,
        )),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${place.latitude.toStringAsFixed(2)}°, ${place.longitude.toStringAsFixed(2)}°',
            style: context.alpFont(TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textSecondary.withValues(alpha: 0.9),
            )),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F1F5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              place.timezone,
              style: context.alpFont(TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: AlpBrandColors.textSecondary,
              )),
            ),
          ),
        ],
      ),
      onTap: () {
        Navigator.of(context).pop(place);
      },
    );
  }
}

class _SearchableListSheet extends StatefulWidget {
  const _SearchableListSheet({
    required this.title,
    required this.options,
    required this.current,
  });

  final String title;
  final List<String> options;
  final String? current;

  @override
  State<_SearchableListSheet> createState() => _SearchableListSheetState();
}

class _SearchableListSheetState extends State<_SearchableListSheet> {
  late List<String> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = List<String>.from(widget.options);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filter(String query) {
    final normalized = query.trim().toLowerCase();
    setState(() {
      if (normalized.isEmpty) {
        _filtered = List<String>.from(widget.options);
        return;
      }
      _filtered = widget.options
          .where((option) => option.toLowerCase().contains(normalized))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: sheetHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: context.alpFont(const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                )),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: _filter,
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final option = _filtered[index];
                    final selected = option == widget.current;
                    return ListTile(
                      title: Text(
                        option,
                        style: context.alpFont(TextStyle(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? AlpBrandColors.primary
                              : AlpBrandColors.textPrimary,
                        )),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check,
                              color: AlpBrandColors.primary,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(option),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
