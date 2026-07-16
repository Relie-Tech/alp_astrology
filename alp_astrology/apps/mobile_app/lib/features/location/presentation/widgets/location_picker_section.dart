import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../domain/entities/location_place.dart';
import '../providers/city_search_provider.dart';
import '../providers/countries_provider.dart';
import '../providers/selected_location_provider.dart';

/// Offline country → state → city birth-place picker.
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
  late final TextEditingController _cityController;
  final _cityFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  bool get _isEnglish => widget.isEnglish;

  Future<void> _pickFromList({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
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

    final searchQuery = CitySearchQuery(
      country: selection.country ?? '',
      state: selection.stateName,
      keyword: selection.cityQuery,
    );
    final citiesAsync = ref.watch(citySearchProvider(searchQuery));

    ref.listen(selectedLocationProvider, (previous, next) {
      if (previous?.stateName != next.stateName &&
          next.stateName != null &&
          _cityController.text.isNotEmpty) {
        _cityController.clear();
      }
      if (previous?.cityQuery != next.cityQuery &&
          _cityController.text != next.cityQuery) {
        _cityController.text = next.cityQuery;
      }
    });

    final showCityResults = selection.country != null &&
        selection.stateName != null &&
        selection.cityQuery.trim().isNotEmpty &&
        !selection.hasSelection;

    final fieldGap = widget.compact ? 8.0 : AlpFormLayout.fieldGap;
    final cityResultsMaxHeight = widget.compact ? 100.0 : 220.0;

    Widget countryField = countriesAsync.when(
      loading: () => AlpFormDropdownField(
        label: _isEnglish ? 'Country' : 'நாடு',
        value: selection.country,
        placeholder: _isEnglish ? 'Select country' : 'நாட்டைத் தேர்வு செய்யவும்',
        icon: Icons.public_outlined,
        onTap: () {},
        enabled: false,
        dense: widget.compact,
      ),
      error: (_, __) => AlpFormDropdownField(
        label: _isEnglish ? 'Country' : 'நாடு',
        value: selection.country,
        placeholder: _isEnglish ? 'Location data unavailable' : 'தரவு இல்லை',
        icon: Icons.public_outlined,
        onTap: () {},
        enabled: false,
        dense: widget.compact,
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
            _cityController.clear();
          },
        ),
      ),
    );

    Widget stateField = statesAsync.when(
      loading: () => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName,
        placeholder: _isEnglish ? 'Select state' : 'மாநிலத்தைத் தேர்வு செய்யவும்',
        icon: Icons.map_outlined,
        onTap: () {},
        enabled: false,
        dense: widget.compact,
      ),
      error: (_, __) => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName,
        placeholder: _isEnglish ? 'Select state' : 'மாநிலத்தைத் தேர்வு செய்யவும்',
        icon: Icons.map_outlined,
        onTap: () {},
        enabled: selection.country != null,
        dense: widget.compact,
      ),
      data: (states) => AlpFormDropdownField(
        label: _isEnglish ? 'State / Province' : 'மாநிலம்',
        value: selection.stateName,
        placeholder: _isEnglish ? 'Select state' : 'மாநிலத்தைத் தேர்வு செய்யவும்',
        icon: Icons.map_outlined,
        enabled: selection.country != null,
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
                    _cityController.clear();
                  },
                ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        SizedBox(height: fieldGap),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AlpFormLabel(
              text: _isEnglish ? 'City / Town' : 'நகரம்',
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _cityController,
              focusNode: _cityFocusNode,
              enabled:
                  selection.country != null && selection.stateName != null,
              onChanged: (value) {
                ref.read(selectedLocationProvider.notifier).setCityQuery(value);
              },
              style: context.alpFont(const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              )),
              decoration: InputDecoration(
                hintText: selection.stateName == null
                    ? (_isEnglish
                        ? 'Select state first'
                        : 'முதலில் மாநிலம் தேர்வு செய்யவும்')
                    : (_isEnglish
                        ? 'Type first letter to search…'
                        : 'முதல் எழுத்து type செய்து தேடுங்கள்…'),
                hintStyle: context.alpFont(TextStyle(
                  color: AlpBrandColors.textSecondary.withValues(alpha: 0.7),
                )),
                prefixIcon: const Icon(
                  Icons.location_city_outlined,
                  size: AlpFormLayout.iconSize,
                  color: AlpBrandColors.textSecondary,
                ),
                filled: true,
                fillColor: const Color(0xFFFAFAFA),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: widget.compact ? 11 : 14,
                ),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AlpFormLayout.fieldRadius),
                  borderSide:
                      BorderSide(color: Colors.black.withValues(alpha: 0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AlpFormLayout.fieldRadius),
                  borderSide:
                      BorderSide(color: Colors.black.withValues(alpha: 0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AlpFormLayout.fieldRadius),
                  borderSide: const BorderSide(
                    color: AlpBrandColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            if (showCityResults)
              citiesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
                error: (_, __) => const SizedBox.shrink(),
                data: (cities) {
                  if (cities.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _isEnglish
                            ? 'No matching places in ${selection.stateName}'
                            : '${selection.stateName} - பொருந்தும் இடங்கள் இல்லை',
                        style: context.alpFont(TextStyle(
                          fontSize: 12,
                          color: AlpBrandColors.textSecondary,
                        )),
                      ),
                    );
                  }

                  return _CityResultsList(
                    cities: cities,
                    maxHeight: cityResultsMaxHeight,
                    onSelected: (place) {
                      ref.read(selectedLocationProvider.notifier).selectCity(place);
                      _cityFocusNode.unfocus();
                    },
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _CityResultsList extends StatelessWidget {
  const _CityResultsList({
    required this.cities,
    required this.onSelected,
    this.maxHeight = 220,
  });

  final List<LocationPlace> cities;
  final ValueChanged<LocationPlace> onSelected;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: cities.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: Colors.black.withValues(alpha: 0.06),
        ),
        itemBuilder: (context, index) {
          final place = cities[index];
          return ListTile(
            dense: true,
            title: Text(
              place.city,
              style: context.alpFont(const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              )),
            ),
            onTap: () => onSelected(place),
          );
        },
      ),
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
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.72;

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
