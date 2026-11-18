import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../app/providers/isar_providers.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/location_place.dart';
import '../providers/selected_location_provider.dart';

/// Modal bottom sheet allowing users to add a missing town/city with coordinates.
class AddNewLocationSheet extends ConsumerStatefulWidget {
  const AddNewLocationSheet({
    required this.isEnglish,
    this.initialCity,
    this.initialState,
    this.initialCountry,
    super.key,
  });

  final bool isEnglish;
  final String? initialCity;
  final String? initialState;
  final String? initialCountry;

  static Future<LocationPlace?> show(
    BuildContext context, {
    required bool isEnglish,
    String? initialCity,
    String? initialState,
    String? initialCountry,
  }) {
    return showModalBottomSheet<LocationPlace>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddNewLocationSheet(
          isEnglish: isEnglish,
          initialCity: initialCity,
          initialState: initialState,
          initialCountry: initialCountry,
        );
      },
    );
  }

  @override
  ConsumerState<AddNewLocationSheet> createState() =>
      _AddNewLocationSheetState();
}

class _AddNewLocationSheetState extends ConsumerState<AddNewLocationSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _countryController;
  late final TextEditingController _latController;
  late final TextEditingController _lonController;
  late final TextEditingController _tzController;

  bool _isDetecting = false;
  String? _detectStatus;

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController(text: widget.initialCity ?? '');
    _stateController = TextEditingController(
      text: widget.initialState?.trim().isNotEmpty == true
          ? widget.initialState!
          : 'Tamil Nadu',
    );
    _countryController = TextEditingController(
      text: widget.initialCountry?.trim().isNotEmpty == true
          ? widget.initialCountry!
          : 'India',
    );
    _latController = TextEditingController();
    _lonController = TextEditingController();
    _tzController = TextEditingController(text: 'Asia/Kolkata');
  }

  @override
  void dispose() {
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _latController.dispose();
    _lonController.dispose();
    _tzController.dispose();
    super.dispose();
  }

  bool get _isEn => widget.isEnglish;

  /// Optional online geocode helper using OpenStreetMap Nominatim.
  Future<void> _detectCoordinatesOnline() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEn
              ? 'Please enter city name first'
              : 'முதலில் ஊர் பெயரை உள்ளிடவும்'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isDetecting = true;
      _detectStatus = null;
    });

    final state = _stateController.text.trim();
    final country = _countryController.text.trim();
    final query = [city, if (state.isNotEmpty) state, if (country.isNotEmpty) country].join(', ');

    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'ALPAstrologyApp/1.0 (support@alpastrology.com)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          final first = data.first as Map<String, dynamic>;
          final lat = double.tryParse(first['lat']?.toString() ?? '');
          final lon = double.tryParse(first['lon']?.toString() ?? '');

          if (lat != null && lon != null) {
            _latController.text = lat.toStringAsFixed(4);
            _lonController.text = lon.toStringAsFixed(4);
            setState(() {
              _detectStatus = _isEn
                  ? 'Coordinates detected successfully!'
                  : 'அட்ச/தீர்க்கரேகை கண்டறியப்பட்டது!';
            });
            return;
          }
        }
      }

      setState(() {
        _detectStatus = _isEn
            ? 'Not found online. Please enter manually.'
            : 'இணையத்தில் கிடைக்கவில்லை. கைமுறையாக உள்ளிடவும்.';
      });
    } catch (e) {
      setState(() {
        _detectStatus = _isEn
            ? 'Connection error. Please enter manually.'
            : 'இணையப் பிழை. கைமுறையாக உள்ளிடவும்.';
      });
    } finally {
      if (mounted) {
        setState(() => _isDetecting = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final country = _countryController.text.trim();
    final lat = double.parse(_latController.text.trim());
    final lon = double.parse(_lonController.text.trim());
    final tz = _tzController.text.trim().isEmpty ? 'Asia/Kolkata' : _tzController.text.trim();

    final locationId =
        '${country.toLowerCase()}|${state.toLowerCase()}|${city.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}';

    final place = LocationPlace(
      locationId: locationId,
      country: country,
      state: state,
      city: city,
      latitude: lat,
      longitude: lon,
      timezone: tz,
    );

    // 1. Save to local repository & persistent preferences
    await ref.read(locationRepositoryProvider).addCustomLocation(place);

    // 2. Select this city in the global provider
    ref.read(selectedLocationProvider.notifier).selectCity(place);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEn
              ? '"$city" added and selected successfully!'
              : '"$city" வெற்றிகரமாக சேர்க்கப்பட்டு தேர்ந்தெடுக்கப்பட்டது!',
        ),
        backgroundColor: AlpBrandColors.primary,
        duration: const Duration(seconds: 3),
      ),
    );

    Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header Row
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AlpBrandColors.homeCream,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AlpBrandColors.homeGoldBorder),
                      ),
                      child: const Icon(
                        Icons.add_location_alt_rounded,
                        color: AlpBrandColors.homeGold,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEn ? 'Add New Location' : 'புதிய ஊரைச் சேர்க்க',
                            style: context.alpFont(const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AlpBrandColors.textPrimary,
                            )),
                          ),
                          Text(
                            _isEn
                                ? 'Add missing town, village, or custom place'
                                : 'பட்டியலில் இல்லாத ஊர்/கிராமத்தை சேர்க்க',
                            style: context.alpFont(TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AlpBrandColors.textSecondary,
                            )),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 22),
                      color: AlpBrandColors.textSecondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // City Name Field
                _buildLabel(_isEn ? 'Place / City Name *' : 'ஊர் / நகரத்தின் பெயர் *'),
                TextFormField(
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  style: context.alpFont(const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textPrimary,
                  )),
                  decoration: _inputDecoration(
                    hint: _isEn ? 'e.g. Paramakudi, Kottur' : 'எ.கா: பரமக்குடி, கோட்டூர்',
                    prefixIcon: Icons.location_city_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return _isEn ? 'Enter place name' : 'ஊர் பெயரை உள்ளிடவும்';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // State & Country Fields Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(_isEn ? 'State *' : 'மாநிலம் *'),
                          TextFormField(
                            controller: _stateController,
                            textCapitalization: TextCapitalization.words,
                            style: context.alpFont(const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            )),
                            decoration: _inputDecoration(
                              hint: 'Tamil Nadu',
                              prefixIcon: Icons.map_rounded,
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? (_isEn ? 'Required' : 'தேவை') : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(_isEn ? 'Country *' : 'நாடு *'),
                          TextFormField(
                            controller: _countryController,
                            textCapitalization: TextCapitalization.words,
                            style: context.alpFont(const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            )),
                            decoration: _inputDecoration(
                              hint: 'India',
                              prefixIcon: Icons.public_rounded,
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? (_isEn ? 'Required' : 'தேவை') : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Coordinates Section Header with Auto-Detect Button
                Row(
                  children: [
                    _buildLabel(_isEn ? 'Coordinates (Lat / Lon) *' : 'அட்ச & தீர்க்கரேகை *'),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _isDetecting ? null : _detectCoordinatesOnline,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        foregroundColor: AlpBrandColors.homeGold,
                      ),
                      icon: _isDetecting
                          ? const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AlpBrandColors.homeGold,
                              ),
                            )
                          : const Icon(Icons.my_location_rounded, size: 14),
                      label: Text(
                        _isEn ? 'Auto-Detect' : 'தானாகக் கண்டறி',
                        style: context.alpFont(const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        )),
                      ),
                    ),
                  ],
                ),

                if (_detectStatus != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      _detectStatus!,
                      style: context.alpFont(TextStyle(
                        fontSize: 11,
                        color: _detectStatus!.contains('success') ||
                                _detectStatus!.contains('கண்டறியப்பட்டது')
                            ? Colors.green.shade700
                            : Colors.orange.shade800,
                        fontWeight: FontWeight.w600,
                      )),
                    ),
                  ),

                // Latitude and Longitude Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        style: context.alpFont(const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        )),
                        decoration: _inputDecoration(
                          hint: 'Lat (e.g. 10.7905)',
                          prefixIcon: Icons.north_rounded,
                          helper: _isEn ? 'Latitude (-90 to +90)' : 'அட்சரேகை',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return _isEn ? 'Enter lat' : 'அட்சரேகை உள்ளிடவும்';
                          }
                          final n = double.tryParse(value.trim());
                          if (n == null || n < -90 || n > 90) {
                            return _isEn ? '-90 to 90' : '-90 முதல் 90 வரை';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lonController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        style: context.alpFont(const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        )),
                        decoration: _inputDecoration(
                          hint: 'Lon (e.g. 78.7047)',
                          prefixIcon: Icons.east_rounded,
                          helper: _isEn ? 'Longitude (-180 to +180)' : 'தீர்க்கரேகை',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return _isEn ? 'Enter lon' : 'தீர்க்கரேகை உள்ளிடவும்';
                          }
                          final n = double.tryParse(value.trim());
                          if (n == null || n < -180 || n > 180) {
                            return _isEn ? '-180 to 180' : '-180 முதல் 180 வரை';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Timezone Field
                _buildLabel(_isEn ? 'Timezone' : 'நேர மண்டலம்'),
                TextFormField(
                  controller: _tzController,
                  style: context.alpFont(const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  )),
                  decoration: _inputDecoration(
                    hint: 'Asia/Kolkata',
                    prefixIcon: Icons.access_time_rounded,
                    helper: _isEn
                        ? 'Default: Asia/Kolkata (+05:30 for India)'
                        : 'இயல்புநிலை: Asia/Kolkata (+05:30)',
                  ),
                ),
                const SizedBox(height: 22),

                // Submit Button (Matching Client Screenshot: Orange/Gold Primary "ADD NEW LOCATION")
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100), // Vibrant Orange matching client screenshot
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_location_alt_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _isEn ? 'ADD NEW LOCATION' : 'புதிய ஊரைச் சேர்க்க (ADD LOCATION)',
                          style: context.alpFont(const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          )),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: context.alpFont(const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AlpBrandColors.textPrimary,
        )),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    String? helper,
  }) {
    return InputDecoration(
      hintText: hint,
      helperText: helper,
      helperStyle: context.alpFont(TextStyle(
        fontSize: 11,
        color: AlpBrandColors.textSecondary.withValues(alpha: 0.8),
      )),
      hintStyle: context.alpFont(TextStyle(
        fontSize: 13,
        color: AlpBrandColors.textSecondary.withValues(alpha: 0.6),
      )),
      prefixIcon: Icon(prefixIcon, size: 18, color: AlpBrandColors.homeGold),
      filled: true,
      fillColor: const Color(0xFFFBFBFE),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AlpBrandColors.primary, width: 1.5),
      ),
    );
  }
}

