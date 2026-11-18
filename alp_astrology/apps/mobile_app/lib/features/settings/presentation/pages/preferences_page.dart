import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/app_calculation_preferences_controller.dart';
import '../controllers/app_language_controller.dart';
import '../../../backup_restore/presentation/pages/backup_restore_page.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../theme/alp_brand_colors.dart';
abstract final class _PrefLayout {
  static const double sectionGap = 20;
  static const double fieldGap = 16;
  static const double cardPad = 16;
  static const double cardRadius = 16;
  static const double fieldRadius = 12;
  static const double fieldMinH = 52;
  static const double iconSize = 22;
  static const double iconSlot = 40;
}

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  String _chartStyle = 'south_indian';
  String _bhavaStyle = 'sripathi';
  late String _ayanamsa;
  String _language = 'ta';
  String _horaFormula = 'sunrise_to_sunrise';
  String _lunarNode = 'true';
  String _thithiCycle = 'sun_moon';
  String _jaathiKoota = 'vaishya';
  String _sunriseMethod = 'tip';
  String _addSubtractMode = 'add';
  String _defaultPlace = 'BENGALURU';
  bool _keepScreenOn = false;

  static const _ayanamsaOptions = <_ChoiceOption>[
    _ChoiceOption(id: 'lahiri', label: 'Lahiri'),
    _ChoiceOption(id: 'chitra_paksha', label: 'Chitra Paksha'),
    _ChoiceOption(id: 'pushya_paksha', label: 'Pushya Paksha'),
    _ChoiceOption(id: 'revathi_paksha', label: 'Revathi Paksha'),
    _ChoiceOption(id: 'fagan', label: 'Fagan'),
    _ChoiceOption(id: 'deluce', label: 'Deluce'),
    _ChoiceOption(id: 'raman', label: 'Raman'),
    _ChoiceOption(id: 'ushashashi', label: 'Ushashashi'),
    _ChoiceOption(id: 'krishnamurthy', label: 'Krishnamurthy'),
    _ChoiceOption(id: 'djwhal_khul', label: 'Djwhal Khul'),
    _ChoiceOption(id: 'yukteshwar', label: 'Yukteshwar'),
    _ChoiceOption(id: 'jn_bhasin', label: 'JN Bhasin'),
    _ChoiceOption(id: 'hipparchos', label: 'Hipparchos'),
    _ChoiceOption(id: 'sassanian', label: 'Sassanian'),
    _ChoiceOption(id: 'sayana', label: 'Sayana'),
    _ChoiceOption(id: 'custom', label: 'Customized Ayanamsa'),
  ];

  @override
  void initState() {
    super.initState();
    _language = appLanguageNotifier.value;
    _keepScreenOn = keepScreenOnNotifier.value;
    _horaFormula = horaFormulaNotifier.value;
    _sunriseMethod = sunriseMethodNotifier.value;
    _ayanamsa = ayanamsaPreferenceNotifier.value;
    _bhavaStyle = bhavaStyleNotifier.value;
    _lunarNode = lunarNodeNotifier.value;
  }

  String _labelFor(List<_ChoiceOption> options, String id) {
    return options.firstWhere((o) => o.id == id).label;
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    await setAppLanguage(_language);
    await setKeepScreenOn(_keepScreenOn);
    await setHoraFormula(_horaFormula);
    await setSunriseMethod(_sunriseMethod);
    await setAyanamsaPreference(_ayanamsa);
    await setBhavaStyle(_bhavaStyle);
    await setLunarNodeCalculation(_lunarNode);
    final isEnglish = _language == 'en';
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isEnglish
              ? 'Settings saved successfully'
              : 'விருப்பங்கள் சேமிக்கப்பட்டது',
          style:
              AlpTypography.forLanguage(isEnglish: isEnglish),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _pickOption({
    required String title,
    required List<_ChoiceOption> options,
    required String selectedId,
    required ValueChanged<String> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: context.alpFont(TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    )),
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: options
                      .map(
                        (option) => ListTile(
                          title: Text(option.label),
                          trailing: option.id == selectedId
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AlpBrandColors.primary,
                                )
                              : null,
                          onTap: () {
                            onSelected(option.id);
                            Navigator.pop(context);
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = appLanguageNotifier.value == 'en';
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: const AlpGradientAppBar(
        title: 'Akshaya Lagna Paddati',
        showShare: true,
      ),
      body: AlpResponsiveScreen(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AlpResponsive.pageHorizontalPadding(context),
                  _PrefLayout.sectionGap,
                  AlpResponsive.pageHorizontalPadding(context),
                  _PrefLayout.sectionGap,
                ),
                children: [
                _SettingsSection(
                  title: 'Profile Settings',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PrefTextField(
                        label: 'Astrologer Name',
                        hint: 'Enter astrologer name',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _PrefTextField(
                        label: 'Default Place',
                        hint: 'BENGALURU',
                        prefixIcon: Icons.location_on_outlined,
                        initialValue: _defaultPlace,
                        accentLabel: true,
                        onChanged: (v) => _defaultPlace = v,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _PrefLayout.sectionGap),
                _SettingsSection(
                  title: 'Chart Configuration',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SegmentGroup(
                        label: 'Chart Style',
                        equalWidth: true,
                        options: const [
                          _ChoiceOption(
                            id: 'south_indian',
                            label: 'South Indian',
                          ),
                          _ChoiceOption(
                            id: 'north_indian',
                            label: 'North Indian',
                          ),
                          _ChoiceOption(
                            id: 'north_east_indian',
                            label: 'North East',
                          ),
                        ],
                        selectedId: _chartStyle,
                        onChanged: (v) => setState(() => _chartStyle = v),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _SegmentGroup(
                        label: 'Bhava Style',
                        equalWidth: true,
                        options: const [
                          _ChoiceOption(
                            id: 'sripathi',
                            label: 'Sripathi Paddati',
                          ),
                          _ChoiceOption(
                            id: 'equal_30',
                            label: '30° Equal Rashi',
                          ),
                        ],
                        selectedId: _bhavaStyle,
                        onChanged: (v) => setState(() => _bhavaStyle = v),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _DropdownField(
                        label: 'Ayanamsa',
                        value: _labelFor(_ayanamsaOptions, _ayanamsa),
                        icon: Icons.public,
                        onTap: () => _pickOption(
                          title: 'Ayanamsa',
                          options: _ayanamsaOptions,
                          selectedId: _ayanamsa,
                          onSelected: (v) => setState(() => _ayanamsa = v),
                        ),
                      ),
                      if (_ayanamsa == 'custom') ...[
                        const SizedBox(height: _PrefLayout.fieldGap),
                        _SegmentGroup(
                          label: 'Adjustment',
                          equalWidth: true,
                          options: const [
                            _ChoiceOption(id: 'add', label: 'Add'),
                            _ChoiceOption(id: 'subtract', label: 'Subtract'),
                          ],
                          selectedId: _addSubtractMode,
                          onChanged: (v) =>
                              setState(() => _addSubtractMode = v),
                        ),
                        const SizedBox(height: _PrefLayout.fieldGap),
                        const _PrefTextField(
                          label: 'Degrees',
                          hint: '0.00',
                          prefixIcon: Icons.tune,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: _PrefLayout.sectionGap),
                _SettingsSection(
                  title: 'Advanced Settings',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DropdownField(
                        label: 'Formula for Hora',
                        value: _labelFor(
                          const [
                            _ChoiceOption(
                              id: 'sunrise_to_sunrise',
                              label: 'Sunrise to next Sunrise ÷ 24',
                            ),
                            _ChoiceOption(
                              id: 'split_day_night',
                              label: 'Day/Night split ÷ 12',
                            ),
                          ],
                          _horaFormula,
                        ),
                        icon: Icons.wb_sunny_outlined,
                        onTap: () => _pickOption(
                          title: 'Formula for Hora',
                          options: const [
                            _ChoiceOption(
                              id: 'sunrise_to_sunrise',
                              label: 'Sunrise to next Sunrise divided by 24',
                            ),
                            _ChoiceOption(
                              id: 'split_day_night',
                              label:
                                  'Sunrise to Sunset ÷ 12, Sunset to Sunrise ÷ 12',
                            ),
                          ],
                          selectedId: _horaFormula,
                          onSelected: (v) => setState(() => _horaFormula = v),
                        ),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _InfoField(
                        label: 'Dasha Calculation Year',
                        value: 'Solar Year (365.2462 days/year)',
                        icon: Icons.wb_sunny,
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _SegmentGroup(
                        label: 'Lunar Node Calculation',
                        equalWidth: true,
                        options: const [
                          _ChoiceOption(id: 'true', label: 'True'),
                          _ChoiceOption(id: 'mean', label: 'Mean'),
                        ],
                        selectedId: _lunarNode,
                        onChanged: (v) => setState(() => _lunarNode = v),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _DropdownField(
                        label: 'Thithi Lord Cycle',
                        value: _labelFor(
                          const [
                            _ChoiceOption(
                              id: 'venus_cycle',
                              label: 'Venus-Mercury-Mars-Saturn-Jupiter',
                            ),
                            _ChoiceOption(
                              id: 'sun_moon',
                              label: 'Sun-Moon-Mars-Mercury-Jupiter-Venus-Saturn-Rahu',
                            ),
                          ],
                          _thithiCycle,
                        ),
                        icon: Icons.calendar_month_outlined,
                        onTap: () => _pickOption(
                          title: 'Thithi Lord Cycle from Shukla Pratipada',
                          options: const [
                            _ChoiceOption(
                              id: 'venus_cycle',
                              label: 'Venus-Mercury-Mars-Saturn-Jupiter',
                            ),
                            _ChoiceOption(
                              id: 'sun_moon',
                              label:
                                  'Sun-Moon-Mars-Mercury-Jupiter-Venus-Saturn-Rahu',
                            ),
                          ],
                          selectedId: _thithiCycle,
                          onSelected: (v) => setState(() => _thithiCycle = v),
                        ),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _SegmentGroup(
                        label: 'Match Making Jaathi Koota',
                        equalWidth: true,
                        options: const [
                          _ChoiceOption(
                            id: 'vaishya',
                            label: 'Aries is Vaishya',
                          ),
                          _ChoiceOption(
                            id: 'kshatriya',
                            label: 'Aries is Kshatriya',
                          ),
                        ],
                        selectedId: _jaathiKoota,
                        onChanged: (v) => setState(() => _jaathiKoota = v),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _SegmentGroup(
                        label: 'Sunrise Calculation Method',
                        equalWidth: true,
                        options: const [
                          _ChoiceOption(id: 'tip', label: 'Tip of Disc'),
                          _ChoiceOption(id: 'center', label: 'Center'),
                          _ChoiceOption(id: 'bottom', label: 'Bottom'),
                        ],
                        selectedId: _sunriseMethod,
                        onChanged: (v) => setState(() => _sunriseMethod = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _PrefLayout.sectionGap),
                _SettingsSection(
                  title: 'Preferences',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _FieldLabel(text: 'Application Language'),
                      const SizedBox(height: 8),
                      _LanguageGrid(
                        selected: _language,
                        onSelected: (code) async {
                          setState(() => _language = code);
                          if (code == 'en' || code == 'ta') {
                            await setAppLanguage(code);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Note: Visibility of letters confirms support for language on phone.',
                        style: context.alpFont(TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: AlpBrandColors.textSecondary,
                        )),
                      ),
                      const SizedBox(height: _PrefLayout.fieldGap),
                      _ToggleRow(
                        title: 'Keep Screen Always ON',
                        subtitle: _keepScreenOn
                            ? 'உண்டு (Enabled)'
                            : 'இல்லை (Disabled)',
                        value: _keepScreenOn,
                        onChanged: (v) async {
                          setState(() => _keepScreenOn = v);
                          await setKeepScreenOn(v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _PrefLayout.sectionGap),
                _SettingsSection(
                  title: isEnglish ? 'Client Backup & Restore' : 'வாடிக்கையாளர் பேக்கப்',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFFF8E1),
                          child: Icon(Icons.cloud_sync_outlined, color: AlpBrandColors.homeGold),
                        ),
                        title: Text(
                          isEnglish ? 'Backup & Restore Clients' : 'வாடிக்கையாளர் பேக்கப் & ரீஸ்டோர்',
                          style: context.alpFont(const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.textPrimary,
                          )),
                        ),
                        subtitle: Text(
                          isEnglish
                              ? 'Save client records to File (WhatsApp / Drive) or Google Cloud'
                              : 'ஜாதகங்களை வாட்ஸ்அப், மொபைல் அல்லது கூகுள் டிரைவில் சேமிக்க',
                          style: context.alpFont(const TextStyle(
                            fontSize: 12,
                            color: AlpBrandColors.textSecondary,
                          )),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const BackupRestorePage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _SaveSettingsButton(onPressed: _save),
        ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: context.alpFont(TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AlpBrandColors.textSecondary,
            )),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(_PrefLayout.cardPad),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_PrefLayout.cardRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, this.accent = false});

  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.alpFont(TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: accent ? AlpBrandColors.primary : AlpBrandColors.textSecondary,
      )),
    );
  }
}

class _PrefTextField extends StatelessWidget {
  const _PrefTextField({
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.initialValue,
    this.accentLabel = false,
    this.onChanged,
  });

  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? initialValue;
  final bool accentLabel;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(text: label, accent: accentLabel),
        const SizedBox(height: 6),
        SizedBox(
          height: _PrefLayout.fieldMinH,
          child: TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            style: context.alpFont(TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            )),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: context.alpFont(TextStyle(
                color: AlpBrandColors.textSecondary.withValues(alpha: 0.7)),
              ),
              prefixIcon: Icon(
                prefixIcon,
                size: _PrefLayout.iconSize,
                color: AlpBrandColors.textSecondary,
              ),
              filled: true,
              fillColor: const Color(0xFFFAFAFA),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
                borderSide:
                    BorderSide(color: Colors.black.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
                borderSide:
                    BorderSide(color: Colors.black.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
                borderSide: const BorderSide(
                  color: AlpBrandColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentGroup extends StatelessWidget {
  const _SegmentGroup({
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.equalWidth = false,
  });

  final String label;
  final List<_ChoiceOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final bool equalWidth;

  @override
  Widget build(BuildContext context) {
    final chips = options
        .map(
          (o) => _SegmentChip(
            label: o.label,
            selected: o.id == selectedId,
            onTap: () => onChanged(o.id),
            expand: equalWidth,
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(text: label),
        const SizedBox(height: 8),
        if (equalWidth && options.length <= 3)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < chips.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: chips[i]),
              ],
            ],
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips,
          ),
      ],
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.expand = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final chip = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? AlpBrandColors.primary.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AlpBrandColors.primary
                  : Colors.black.withValues(alpha: 0.12),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.alpFont(TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: selected
                    ? AlpBrandColors.primary
                    : AlpBrandColors.textPrimary,
              )),
            ),
          ),
        ),
      ),
    );

    return expand ? chip : chip;
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _PrefLayout.fieldMinH),
          child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: _PrefLayout.iconSlot,
                child: Icon(
                  icon,
                  size: _PrefLayout.iconSize,
                  color: AlpBrandColors.textSecondary,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: context.alpFont(TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AlpBrandColors.textSecondary,
                      )),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.alpFont(TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: AlpBrandColors.primary,
                      )),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 24,
                color: AlpBrandColors.textSecondary,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _PrefLayout.fieldMinH),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: _PrefLayout.iconSlot,
            child: Icon(
              icon,
              size: _PrefLayout.iconSize,
              color: AlpBrandColors.secondary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: context.alpFont(TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textSecondary,
                  )),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: context.alpFont(TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: AlpBrandColors.textPrimary,
                  )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageGrid extends StatelessWidget {
  const _LanguageGrid({
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  static const _languages = <({String code, String label})>[
    (code: 'en', label: 'English'),
    (code: 'ta', label: 'தமிழ்'),
    (code: 'kn', label: 'ಕನ್ನಡ'),
    (code: 'hi', label: 'हिन्दी'),
    (code: 'ml', label: 'മലയാളം'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _LanguageChip(
                  label: _languages[i].label,
                  selected: selected == _languages[i].code,
                  onTap: () => onSelected(_languages[i].code),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _LanguageChip(
                label: _languages[3].label,
                selected: selected == _languages[3].code,
                onTap: () => onSelected(_languages[3].code),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _LanguageChip(
                label: _languages[4].label,
                selected: selected == _languages[4].code,
                onTap: () => onSelected(_languages[4].code),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          height: 42,
          decoration: BoxDecoration(
            color: selected
                ? AlpBrandColors.primary.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AlpBrandColors.primary
                  : Colors.black.withValues(alpha: 0.12),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSansTamil(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AlpBrandColors.primary
                    : AlpBrandColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _PrefLayout.fieldMinH),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(_PrefLayout.fieldRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: _PrefLayout.iconSlot,
            child: Icon(
              Icons.smartphone_outlined,
              size: _PrefLayout.iconSize,
              color: AlpBrandColors.textSecondary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: context.alpFont(TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  )),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.notoSansTamil(
                    fontSize: 12,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AlpBrandColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SaveSettingsButton extends StatelessWidget {
  const _SaveSettingsButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AlpResponsive.pageHorizontalPadding(context),
        10,
        AlpResponsive.pageHorizontalPadding(context),
        bottom > 0 ? bottom : _PrefLayout.fieldGap,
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
      child: Material(
        elevation: 2,
        shadowColor: AlpBrandColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              gradient: AlpBrandColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Save Settings',
                  style: context.alpFont(TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceOption {
  const _ChoiceOption({required this.id, required this.label});

  final String id;
  final String label;
}

