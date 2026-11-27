import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/utils/birth_datetime_input.dart';
import '../../../../shared/utils/name_input_formatter.dart';
import '../../../../shared/widgets/alp_birth_date_input.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gender_radio_row.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_gradient_button.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../client_management/domain/entities/client.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../../location/presentation/providers/selected_location_provider.dart';
import '../../../location/presentation/widgets/location_picker_section.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';

/// Edit saved client birth profile — preferences-style UI.
class BirthDetailsPage extends ConsumerStatefulWidget {
  const BirthDetailsPage({
    required this.client,
    super.key,
  });

  final Client client;

  @override
  ConsumerState<BirthDetailsPage> createState() => _BirthDetailsPageState();
}

class _BirthDetailsPageState extends ConsumerState<BirthDetailsPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _dayController;
  late final TextEditingController _monthController;
  late final TextEditingController _yearController;
  late final TextEditingController _hourController;
  late final TextEditingController _minuteController;
  late final TextEditingController _secondController;

  late ClientGender _gender;
  late bool _isPm;
  String? _dobError;
  bool _dobTouched = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client.name);
    _dayController = TextEditingController();
    _monthController = TextEditingController();
    _yearController = TextEditingController();
    applyBirthDateToControllers(
      widget.client.dateOfBirth,
      dayController: _dayController,
      monthController: _monthController,
      yearController: _yearController,
    );

    _hourController = TextEditingController();
    _minuteController = TextEditingController();
    _secondController = TextEditingController();
    _gender = widget.client.gender == ClientGender.female
        ? ClientGender.female
        : ClientGender.male;

    formatBirthTimeParts(
      widget.client.timeOfBirth,
      apply: (hour, minute, second, isPm) {
        _hourController.text = hour;
        _minuteController.text = minute;
        _secondController.text = second;
        _isPm = isPm;
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedLocationProvider.notifier).loadFromClient(
            country: widget.client.country,
            stateName: widget.client.state,
            city: widget.client.city,
            latitude: widget.client.latitude,
            longitude: widget.client.longitude,
            timezone: widget.client.timezone,
          );
    });
  }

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
    if (parseBirthTime(
          hourText: _hourController.text,
          minuteText: _minuteController.text,
          secondText: _secondController.text,
          isPm: _isPm,
        ) ==
        null) {
      return _isEnglish
          ? 'Enter valid time (HH:MM) and select AM/PM'
          : 'சரியான நேரத்தை உள்ளிடவும் (மணி:நிமி) மற்றும் AM/PM தேர்வு செய்யவும்';
    }
    final locationState = ref.read(selectedLocationProvider);
    if (locationState.country == null || locationState.country!.trim().isEmpty) {
      return _isEnglish ? 'Select country' : 'நாட்டைத் தேர்வு செய்யவும்';
    }
    if (locationState.stateName == null ||
        locationState.stateName!.trim().isEmpty) {
      return _isEnglish
          ? 'Select state / province'
          : 'மாநிலத்தைத் தேர்வு செய்யவும்';
    }
    if (locationState.selected == null) {
      return _isEnglish
          ? 'Select city from the list'
          : 'பட்டியலிலிருந்து நகரத்தைத் தேர்வு செய்யவும்';
    }
    return null;
  }

  Client? _buildClient() {
    final location = ref.read(selectedLocationProvider).selected;
    if (location == null) {
      return null;
    }

    return Client(
      id: widget.client.id,
      name: _nameController.text.trim(),
      gender: _gender,
      dateOfBirth: parseBirthDateSegments(
        dayText: _dayController.text,
        monthText: _monthController.text,
        yearText: _yearController.text,
      ),
      timeOfBirth: parseBirthTime(
        hourText: _hourController.text,
        minuteText: _minuteController.text,
        secondText: _secondController.text,
        isPm: _isPm,
      ),
      country: location.country,
      state: location.state,
      city: location.city,
      latitude: location.latitude,
      longitude: location.longitude,
      timezone: location.timezone,
    );
  }

  Future<void> _save() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), duration: const Duration(seconds: 1)),
      );
      return;
    }

    final client = _buildClient();
    if (client == null) {
      return;
    }

    await ref.read(clientsProvider.notifier).saveClient(client);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEnglish ? 'Client saved' : 'வாடிக்கையாளர் சேமிக்கப்பட்டது',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(selectedLocationProvider).selected;
    final latitudeText =
        location == null ? '' : location.latitude.toStringAsFixed(5);
    final longitudeText =
        location == null ? '' : location.longitude.toStringAsFixed(5);
    final timezoneText = location?.timezone ?? '';
    final bottom = MediaQuery.paddingOf(context).bottom;

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'Edit Client' : 'வாடிக்கையாளர் திருத்து',
          ),
          body: AlpResponsiveScreen(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: AlpResponsive.pagePadding(context).copyWith(
                      top: AlpFormLayout.sectionGap,
                    ),
                    children: [
                    AlpFormSection(
                      title: isEnglish ? 'Birth Details' : 'பிறப்பு விவரங்கள்',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AlpFormTextField(
                            label: isEnglish ? 'Name' : 'பெயர்',
                            hint: isEnglish ? 'Enter name' : 'பெயரை உள்ளிடவும்',
                            prefixIcon: Icons.person_outline,
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            inputFormatters: [
                              NameWordCapitalizationFormatter(),
                            ],
                          ),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          AlpBirthDateInput(
                            label: isEnglish ? 'Date of Birth' : 'பிறந்த தேதி',
                            isEnglish: isEnglish,
                            dayController: _dayController,
                            monthController: _monthController,
                            yearController: _yearController,
                            errorText: _dobTouched ? _dobError : null,
                            onChanged: _onBirthDateChanged,
                          ),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          AlpFormTimeOfBirthInput(
                            compact: true,
                            label: isEnglish ? 'Time of Birth (Sec optional)' : 'பிறந்த நேரம் (விநாடி விருப்பம்)',
                            hourController: _hourController,
                            minuteController: _minuteController,
                            secondController: _secondController,
                            isPm: _isPm,
                            onPeriodChanged: (isPm) =>
                                setState(() => _isPm = isPm),
                          ),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          LocationPickerSection(isEnglish: isEnglish),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          AlpGenderRadioRow(
                            label: isEnglish ? 'Gender' : 'பாலினம்',
                            value: _gender,
                            isEnglish: isEnglish,
                            onChanged: (gender) =>
                                setState(() => _gender = gender),
                          ),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          Row(
                            children: [
                              Expanded(
                                child: AlpFormReadOnlyField(
                                  label: 'Latitude',
                                  value: latitudeText,
                                  icon: Icons.explore_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AlpFormReadOnlyField(
                                  label: 'Longitude',
                                  value: longitudeText,
                                  icon: Icons.explore_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AlpFormLayout.fieldGap),
                          AlpFormReadOnlyField(
                            label: 'Timezone',
                            value: timezoneText,
                            icon: Icons.language_outlined,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  AlpResponsive.pageHorizontalPadding(context),
                  10,
                  AlpResponsive.pageHorizontalPadding(context),
                  bottom > 0 ? bottom : AlpFormLayout.fieldGap,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: AlpGradientButton(
                  label: isEnglish ? 'Save' : 'சேமி',
                  onPressed: _save,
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
