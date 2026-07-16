import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_time_with_seconds_picker.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';

/// Control strip for birth details and dasha reference date/time.
class HoroscopeResultToolbar extends StatelessWidget {
  const HoroscopeResultToolbar({
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    required this.onEventChanged,
    this.canCorrectBirthTime = false,
    this.onBirthTimeChanged,
    this.onBirthTimeCorrectionLocked,
    super.key,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final ValueChanged<DateTime> onEventChanged;

  /// Paid users may correct birth clock time and recalculate the chart.
  final bool canCorrectBirthTime;
  final ValueChanged<DateTime>? onBirthTimeChanged;
  final VoidCallback? onBirthTimeCorrectionLocked;

  static final _birthDateFormat = DateFormat('dd-MM-yyyy');
  static final _eventDateFormat = DateFormat('dd-MM-yyyy');
  static final _timeFormat = DateFormat('HH:mm:ss');

  Future<void> _pickEventDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: eventMoment,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: isEnglish ? 'Reference date' : 'குறிப்பு தேதி',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AlpBrandColors.homeGold,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) {
      return;
    }
    onEventChanged(
      DateTime(
        picked.year,
        picked.month,
        picked.day,
        eventMoment.hour,
        eventMoment.minute,
        eventMoment.second,
      ),
    );
  }

  Future<void> _pickEventTime(BuildContext context) async {
    final picked = await AlpTimeWithSecondsPicker.show(
      context,
      hour: eventMoment.hour,
      minute: eventMoment.minute,
      second: eventMoment.second,
      isEnglish: isEnglish,
      title: isEnglish ? 'Reference time' : 'குறிப்பு நேரம்',
    );
    if (picked == null) {
      return;
    }
    onEventChanged(
      DateTime(
        eventMoment.year,
        eventMoment.month,
        eventMoment.day,
        picked.hour,
        picked.minute,
        picked.second,
      ),
    );
  }

  Future<void> _pickBirthTime(BuildContext context) async {
    if (!canCorrectBirthTime) {
      onBirthTimeCorrectionLocked?.call();
      return;
    }
    final birthDateTime = birthDetails.dateTimeOfBirth;
    final picked = await AlpTimeWithSecondsPicker.show(
      context,
      hour: birthDateTime.hour,
      minute: birthDateTime.minute,
      second: birthDateTime.second,
      isEnglish: isEnglish,
      title: isEnglish ? 'Correct birth time' : 'பிறப்பு நேர திருத்தம்',
    );
    if (picked == null) {
      return;
    }
    onBirthTimeChanged?.call(
      DateTime(
        birthDateTime.year,
        birthDateTime.month,
        birthDateTime.day,
        picked.hour,
        picked.minute,
        picked.second,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    final birthDateTime = birthDetails.dateTimeOfBirth;
    final birthTimeEditable =
        canCorrectBirthTime || onBirthTimeCorrectionLocked != null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ToolbarRow(
            label: isEnglish ? 'Birth Details:' : 'பிறப்பு விவரம்:',
            labelFont: labelFont,
            children: [
              Expanded(
                child: _ValueChip(
                  text: _birthDateFormat.format(birthDateTime),
                  style: _ChipStyle.birth,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ValueChip(
                  text: _timeFormat.format(birthDateTime),
                  style: _ChipStyle.birth,
                  onTap: birthTimeEditable
                      ? () => _pickBirthTime(context)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ToolbarRow(
            label: isEnglish ? 'Birth Place' : 'பிறந்த ஊர்',
            labelFont: labelFont,
            children: [
              Expanded(
                child: _PlaceField(
                  text: birthDetails.city.toUpperCase(),
                  isEnglish: isEnglish,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ToolbarRow(
            label: isEnglish ? 'Event Date:' : 'நிகழ்வு தேதி:',
            labelFont: labelFont,
            children: [
              Expanded(
                child: _ValueChip(
                  text: _eventDateFormat.format(eventMoment),
                  style: _ChipStyle.transit,
                  onTap: () => _pickEventDate(context),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ValueChip(
                  text: _timeFormat.format(eventMoment),
                  style: _ChipStyle.transit,
                  onTap: () => _pickEventTime(context),
                ),
              ),
              const SizedBox(width: 6),
              _ActionButton(
                label: isEnglish ? 'Now' : 'தற்போது',
                onTap: () => onEventChanged(DateTime.now()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolbarRow extends StatelessWidget {
  const _ToolbarRow({
    required this.label,
    required this.labelFont,
    required this.children,
  });

  final String label;
  final TextStyle labelFont;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: labelFont.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.homeGold,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(width: 4),
        ...children,
      ],
    );
  }
}

enum _ChipStyle { birth, transit }

class _ValueChip extends StatelessWidget {
  const _ValueChip({
    required this.text,
    required this.style,
    this.onTap,
  });

  final String text;
  final _ChipStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isBirth = style == _ChipStyle.birth;
    final child = Container(
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: isBirth ? AlpBrandColors.homeGoldGradient : null,
        color: isBirth ? null : AlpBrandColors.homeCream,
        borderRadius: BorderRadius.circular(8),
        border: isBirth
            ? Border.all(
                color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
              )
            : Border.all(
                color: AlpBrandColors.homeGoldBorder,
              ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.alpFont(TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isBirth ? Colors.white : AlpBrandColors.homeGold,
          letterSpacing: 0.2,
        )),
      ),
    );

    if (onTap == null) {
      return child;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: child,
      ),
    );
  }
}

class _PlaceField extends StatelessWidget {
  const _PlaceField({
    required this.text,
    required this.isEnglish,
  });

  final String text;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AlpBrandColors.homeCream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AlpBrandColors.homeGoldBorder),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AlpBrandColors.textPrimary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          decoration: BoxDecoration(
            gradient: AlpBrandColors.homeGoldGradient,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
            ),
          ),
          child: Container(
            height: 34,
            constraints: const BoxConstraints(minWidth: 58),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              style: context.alpFont(TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              )),
            ),
          ),
        ),
      ),
    );
  }
}
