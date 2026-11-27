import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/utils/birth_datetime_input.dart';
import '../../../../shared/utils/name_input_formatter.dart';
import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_birth_date_input.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_premium_form_scope.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../location/presentation/providers/selected_location_provider.dart';
import '../../../client_management/domain/entities/client.dart';
import '../../../client_management/presentation/pages/client_list_page.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../domain/entities/birth_details.dart';
import 'horoscope_result_page.dart';
import '../widgets/horoscope_birth_form_widgets.dart';

/// Horoscope birth input form — premium UI.
class HoroscopeBirthFormPage extends ConsumerStatefulWidget {
  const HoroscopeBirthFormPage({super.key});

  @override
  ConsumerState<HoroscopeBirthFormPage> createState() =>
      _HoroscopeBirthFormPageState();
}

class _HoroscopeBirthFormPageState
    extends ConsumerState<HoroscopeBirthFormPage> {
  final _nameController = TextEditingController();
  final _dayController = TextEditingController();
  final _monthController = TextEditingController();
  final _yearController = TextEditingController();
  final _hourController = TextEditingController();
  final _minuteController = TextEditingController();
  final _secondController = TextEditingController();

  ClientGender _gender = ClientGender.male;
  bool _isPm = false;
  bool _saveOnPhone = true;
  String? _loadedClientId;
  int _formResetKey = 0;
  String? _dobError;
  bool _dobTouched = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  bool get _isEnglish => appLanguageNotifier.value == 'en';

  void _clearForm() {
    setState(() {
      _formResetKey++;
      _nameController.clear();
      _dayController.clear();
      _monthController.clear();
      _yearController.clear();
      _hourController.clear();
      _minuteController.clear();
      _secondController.clear();
      _gender = ClientGender.male;
      _isPm = false;
      _saveOnPhone = true;
      _loadedClientId = null;
      _dobError = null;
      _dobTouched = false;
      ref.read(selectedLocationProvider.notifier).clear();
    });
  }

  Future<void> _openClientList() async {
    final client = await Navigator.of(context).push<Client>(
      MaterialPageRoute<Client>(
        builder: (_) => const ClientListPage(isSelectionMode: true),
      ),
    );

    if (client == null || !mounted) {
      return;
    }

    setState(() {
      _loadedClientId = client.id;
      _nameController.text = client.name;
      _gender = client.gender;
      
      final dob = client.dateOfBirth;
      if (dob != null) {
        _dayController.text = dob.day.toString().padLeft(2, '0');
        _monthController.text = dob.month.toString().padLeft(2, '0');
        _yearController.text = dob.year.toString().padLeft(4, '0');
        _dobTouched = true;
      }
      
      final tob = client.timeOfBirth;
      if (tob != null) {
        final h = tob.hour;
        _isPm = h >= 12;
        final displayH = h > 12 ? h - 12 : (h == 0 ? 12 : h);
        _hourController.text = displayH.toString().padLeft(2, '0');
        _minuteController.text = tob.minute.toString().padLeft(2, '0');
        _secondController.text = tob.second.toString().padLeft(2, '0');
      }
    });

    ref.read(selectedLocationProvider.notifier).loadFromClient(
      country: client.country,
      stateName: client.state,
      city: client.city,
      latitude: client.latitude,
      longitude: client.longitude,
      timezone: client.timezone,
    );
  }

  void _onBirthDateChanged() {
    setState(() {
      final isComplete = _dayController.text.length == 2 &&
          _monthController.text.length == 2 &&
          _yearController.text.length == 4;
      if (isComplete) {
        _dobTouched = true;
      }
      if (_dobTouched) {
        _dobError = birthDateSegmentsError(
          dayText: _dayController.text,
          monthText: _monthController.text,
          yearText: _yearController.text,
          isEnglish: _isEnglish,
          requireComplete: false,
        );
      }
    });
  }

  String? _validate() {
    if (_nameController.text.trim().isEmpty) {
      return _isEnglish ? 'Enter name' : 'பெயரை உள்ளிடவும்';
    }

    final dobError = birthDateSegmentsError(
      dayText: _dayController.text,
      monthText: _monthController.text,
      yearText: _yearController.text,
      isEnglish: _isEnglish,
    );
    if (dobError != null) {
      setState(() {
        _dobTouched = true;
        _dobError = dobError;
      });
      return dobError;
    }

    final tob = parseBirthTime(
      hourText: _hourController.text,
      minuteText: _minuteController.text,
      secondText: _secondController.text,
      isPm: _isPm,
    );
    if (tob == null) {
      return _isEnglish
          ? 'Enter valid time (HH:MM) and select AM/PM'
          : 'சரியான நேரத்தை உள்ளிடவும் (மணி:நிமி) மற்றும் AM/PM தேர்வு செய்யவும்';
    }

    final location = ref.read(selectedLocationProvider);
    if (location.country == null || location.country!.trim().isEmpty) {
      return _isEnglish ? 'Select country' : 'நாட்டைத் தேர்வு செய்யவும்';
    }
    if (location.stateName == null || location.stateName!.trim().isEmpty) {
      return _isEnglish
          ? 'Select state / province'
          : 'மாநிலத்தைத் தேர்வு செய்யவும்';
    }
    if (location.selected == null) {
      return _isEnglish
          ? 'Select city from the list'
          : 'பட்டியலிலிருந்து நகரத்தைத் தேர்வு செய்யவும்';
    }
    return null;
  }

  Future<void> _submit() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), duration: const Duration(seconds: 1)),
      );
      return;
    }

    final dateOfBirth = parseBirthDateSegments(
      dayText: _dayController.text,
      monthText: _monthController.text,
      yearText: _yearController.text,
    )!;
    final timeOfBirth = parseBirthTime(
      hourText: _hourController.text,
      minuteText: _minuteController.text,
      secondText: _secondController.text,
      isPm: _isPm,
    )!;

    final location = ref.read(selectedLocationProvider).selected!;

    final clientId = _loadedClientId ??
        '${DateTime.now().microsecondsSinceEpoch}_${identityHashCode(this)}';

    final birthDetails = BirthDetails(
      clientId: clientId,
      name: _nameController.text.trim(),
      gender: _gender,
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeOfBirth,
      country: location.country,
      state: location.state,
      city: location.city,
      latitude: location.latitude,
      longitude: location.longitude,
      timezone: location.timezone,
    );

    if (_saveOnPhone) {
      try {
        final client = Client(
          id: clientId,
          name: birthDetails.name,
          gender: birthDetails.gender,
          dateOfBirth: birthDetails.dateOfBirth,
          timeOfBirth: birthDetails.timeOfBirth,
          country: birthDetails.country,
          state: birthDetails.state,
          city: birthDetails.city,
          latitude: birthDetails.latitude,
          longitude: birthDetails.longitude,
          timezone: birthDetails.timezone,
        );
        await ref.read(clientsProvider.notifier).saveClient(client);
      } catch (e, stack) {
        debugPrint('[HoroscopeBirthFormPage] Non-fatal error saving client locally: $e\n$stack');
      }
    }

    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HoroscopeResultPage(birthDetails: birthDetails),
      ),
    );
  }

  Widget _buildDesktopForm(BuildContext context, bool isEnglish) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
            child: Text(
              isEnglish ? 'New Horoscope Calculation' : 'புதிய ஜாதகம் கணிப்பு',
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ),
          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Personal Info
                  Expanded(
                    child: _DesktopCard(
                      title: isEnglish ? 'Personal Information' : 'தனிப்பட்ட விவரங்கள்',
                      icon: Icons.person_outline,
                      isEnglish: isEnglish,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AlpFormTextField(
                            dense: true,
                            label: isEnglish ? 'Name' : 'பெயர்',
                            hint: isEnglish ? 'Enter name' : 'பெயரை உள்ளிடவும்',
                            prefixIcon: Icons.person_outline,
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            inputFormatters: [NameWordCapitalizationFormatter()],
                          ),
                          const SizedBox(height: 16),
                          AlpBirthDateInput(
                            compact: true,
                            label: isEnglish ? 'Date of Birth' : 'பிறந்த தேதி',
                            isEnglish: isEnglish,
                            dayController: _dayController,
                            monthController: _monthController,
                            yearController: _yearController,
                            errorText: _dobTouched ? _dobError : null,
                            onChanged: _onBirthDateChanged,
                          ),
                          const SizedBox(height: 16),
                          AlpFormTimeOfBirthInput(
                            compact: true,
                            label: isEnglish ? 'Time of Birth (Sec optional)' : 'பிறந்த நேரம் (விநாடி விருப்பம்)',
                            hourController: _hourController,
                            minuteController: _minuteController,
                            secondController: _secondController,
                            isPm: _isPm,
                            onPeriodChanged: (isPm) => setState(() => _isPm = isPm),
                          ),
                          const SizedBox(height: 16),
                          HoroscopeGenderField(
                            label: isEnglish ? 'Gender' : 'பாலினம்',
                            value: _gender,
                            isEnglish: isEnglish,
                            onChanged: (gender) => setState(() => _gender = gender),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Right Column: Location & Actions
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DesktopCard(
                          title: isEnglish ? 'Birth Location' : 'பிறந்த இடம்',
                          icon: Icons.location_on_outlined,
                          isEnglish: isEnglish,
                          child: HoroscopeBirthPlaceSection(
                            isEnglish: isEnglish,
                            compact: true,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Desktop Actions Card
                        _DesktopCard(
                          title: isEnglish ? 'Actions' : 'செயல்பாடுகள்',
                          icon: Icons.flash_on,
                          isEnglish: isEnglish,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: _saveOnPhone,
                                    activeColor: AlpBrandColors.primary,
                                    onChanged: (v) => setState(() => _saveOnPhone = v ?? true),
                                  ),
                                  Expanded(
                                    child: Text(
                                      isEnglish ? 'Save client to database' : 'தரவுத்தளத்தில் சேமி',
                                      style: TextStyle(
                                        color: AlpBrandColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _openClientList,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: Text(isEnglish ? 'Open Client' : 'வாடிக்கையாளரைத் திற'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _clearForm,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: Text(isEnglish ? 'Clear Form' : 'அழி'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AlpBrandColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Text(
                                  isEnglish ? 'Calculate Horoscope' : 'ஜாதகம் கணி',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileForm(BuildContext context, bool isEnglish) {
    return Scaffold(
      backgroundColor: AlpBrandColors.homeCream,
      appBar: AlpGradientAppBar(
        title: isEnglish ? 'ALP Calculation' : 'ஜாதகம்',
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
                        physics: const ClampingScrollPhysics(),
                        child: HoroscopePremiumFormShell(
                          key: ValueKey<int>(_formResetKey),
                          isEnglish: isEnglish,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AlpFormTextField(
                                dense: true,
                                label: isEnglish ? 'Name' : 'பெயர்',
                                hint: isEnglish ? 'Enter name' : 'பெயரை உள்ளிடவும்',
                                prefixIcon: Icons.person_outline,
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                inputFormatters: [NameWordCapitalizationFormatter()],
                              ),
                              const SizedBox(height: HoroscopeFormLayout.fieldGap),
                              AlpBirthDateInput(
                                compact: true,
                                label: isEnglish ? 'Date of Birth' : 'பிறந்த தேதி',
                                isEnglish: isEnglish,
                                dayController: _dayController,
                                monthController: _monthController,
                                yearController: _yearController,
                                errorText: _dobTouched ? _dobError : null,
                                onChanged: _onBirthDateChanged,
                              ),
                              const SizedBox(height: HoroscopeFormLayout.fieldGap),
                              AlpFormTimeOfBirthInput(
                                compact: true,
                                label: isEnglish ? 'Time of Birth (Sec optional)' : 'பிறந்த நேரம் (விநாடி விருப்பம்)',
                                hourController: _hourController,
                                minuteController: _minuteController,
                                secondController: _secondController,
                                isPm: _isPm,
                                onPeriodChanged: (isPm) => setState(() => _isPm = isPm),
                              ),
                              const SizedBox(height: HoroscopeFormLayout.fieldGap),
                              HoroscopeGenderField(
                                label: isEnglish ? 'Gender' : 'பாலினம்',
                                value: _gender,
                                isEnglish: isEnglish,
                                onChanged: (gender) => setState(() => _gender = gender),
                              ),
                              HoroscopeFormSectionDivider(
                                title: isEnglish ? 'Birth Place' : 'பிறந்த இடம்',
                                isEnglish: isEnglish,
                              ),
                              HoroscopeBirthPlaceSection(
                                isEnglish: isEnglish,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _FormActionBar(
                isEnglish: isEnglish,
                saveOnPhone: _saveOnPhone,
                onSaveOnPhoneChanged: (value) => setState(() => _saveOnPhone = value),
                onOpen: _openClientList,
                onClear: _clearForm,
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        if (AlpResponsive.isWideStudio(context)) {
          return _buildDesktopForm(context, isEnglish);
        }
        return _buildMobileForm(context, isEnglish);
      },
    );
  }
}

class _FormActionBar extends StatelessWidget {
  const _FormActionBar({
    required this.isEnglish,
    required this.saveOnPhone,
    required this.onSaveOnPhoneChanged,
    required this.onOpen,
    required this.onClear,
    required this.onSubmit,
  });

  final bool isEnglish;
  final bool saveOnPhone;
  final ValueChanged<bool> onSaveOnPhoneChanged;
  final VoidCallback onOpen;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  bool _useStackedLayout(BuildContext context) {
    final width = AlpResponsive.widthOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return width < AlpBreakpoints.w412 || textScale > 1.12;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final pageH = AlpResponsive.pageHorizontalPadding(context);
    final stacked = _useStackedLayout(context);

    final calculateButton = _CalculateActionButton(
      isEnglish: isEnglish,
      onPressed: () {
        HapticFeedback.lightImpact();
        onSubmit();
      },
    );
    final openButton = _OutlineActionButton(
      label: isEnglish ? 'Open' : 'திற',
      isEnglish: isEnglish,
      onPressed: () {
        HapticFeedback.selectionClick();
        onOpen();
      },
    );
    final clearButton = _OutlineActionButton(
      label: isEnglish ? 'Clear' : 'அழி',
      isEnglish: isEnglish,
      onPressed: () {
        HapticFeedback.selectionClick();
        onClear();
      },
    );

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
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AlpResponsive.contentMaxWidth(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          InkWell(
            onTap: () => onSaveOnPhoneChanged(!saveOnPhone),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Checkbox(
                      value: saveOnPhone,
                      activeColor: AlpBrandColors.homeGold,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (checked) =>
                          onSaveOnPhoneChanged(checked ?? true),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isEnglish
                          ? 'Save on this phone'
                          : 'இந்த தொலைபேசியில் சேமி',
                      style: AlpTypography.forLanguage(
                        isEnglish: isEnglish,
                        textStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AlpBrandColors.homeGoldLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          stacked
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                calculateButton,
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: openButton),
                    const SizedBox(width: 8),
                    Expanded(child: clearButton),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Flexible(child: openButton),
                const SizedBox(width: 8),
                Flexible(child: clearButton),
                const SizedBox(width: 8),
                Flexible(flex: 2, child: calculateButton),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _CalculateActionButton extends StatelessWidget {
  const _CalculateActionButton({
    required this.isEnglish,
    required this.onPressed,
  });

  final bool isEnglish;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final labelFont =
        AlpTypography.forLanguage(isEnglish: isEnglish);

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
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 16),
                const SizedBox(width: 6),
                Text(
                  isEnglish ? 'Calculate' : 'கணக்கிடு',
                  maxLines: 1,
                  style: labelFont.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineActionButton extends StatelessWidget {
  const _OutlineActionButton({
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

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: BorderSide(color: AlpBrandColors.homeGoldBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: labelFont.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AlpBrandColors.homeGold,
          ),
        ),
      ),
    );
  }
}

class _DesktopCard extends StatelessWidget {
  const _DesktopCard({
    required this.title,
    required this.icon,
    required this.isEnglish,
    required this.child,
  });

  final String title;
  final IconData icon;
  final bool isEnglish;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AlpBrandColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

