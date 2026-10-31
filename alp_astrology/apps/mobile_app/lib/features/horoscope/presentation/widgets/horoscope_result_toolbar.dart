import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_time_with_seconds_picker.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';

/// Control strip for birth details and dasha reference date/time.
class HoroscopeResultToolbar extends StatefulWidget {
  const HoroscopeResultToolbar({
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    required this.onEventChanged,
    this.canCorrectBirthTime = false,
    this.onBirthTimeChanged,
    this.onBirthDateChanged,
    this.onBirthTimeCorrectionLocked,
    this.initiallyExpanded = true,
    this.onShare,
    super.key,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final ValueChanged<DateTime> onEventChanged;

  /// Paid users may correct birth clock time or date and recalculate the chart.
  final bool canCorrectBirthTime;
  final ValueChanged<DateTime>? onBirthTimeChanged;
  final ValueChanged<DateTime>? onBirthDateChanged;
  final VoidCallback? onBirthTimeCorrectionLocked;
  final bool initiallyExpanded;
  final VoidCallback? onShare;

  @override
  State<HoroscopeResultToolbar> createState() => _HoroscopeResultToolbarState();
}

class _HoroscopeResultToolbarState extends State<HoroscopeResultToolbar> {
  static final _birthDateFormat = DateFormat('dd-MM-yyyy');
  static final _eventDateFormat = DateFormat('dd-MM-yyyy');
  static final _timeFormat = DateFormat('HH:mm:ss');

  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  Future<void> _pickEventDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.eventMoment,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: widget.isEnglish ? 'Reference date' : 'குறிப்பு தேதி',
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
    widget.onEventChanged(
      DateTime(
        picked.year,
        picked.month,
        picked.day,
        widget.eventMoment.hour,
        widget.eventMoment.minute,
        widget.eventMoment.second,
      ),
    );
  }

  Future<void> _pickEventTime(BuildContext context) async {
    final picked = await AlpTimeWithSecondsPicker.show(
      context,
      hour: widget.eventMoment.hour,
      minute: widget.eventMoment.minute,
      second: widget.eventMoment.second,
      isEnglish: widget.isEnglish,
      title: widget.isEnglish ? 'Reference time' : 'குறிப்பு நேரம்',
    );
    if (picked == null) {
      return;
    }
    widget.onEventChanged(
      DateTime(
        widget.eventMoment.year,
        widget.eventMoment.month,
        widget.eventMoment.day,
        picked.hour,
        picked.minute,
        picked.second,
      ),
    );
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    if (!widget.canCorrectBirthTime) {
      widget.onBirthTimeCorrectionLocked?.call();
      return;
    }
    final birthDateTime = widget.birthDetails.dateTimeOfBirth;
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDateTime,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: widget.isEnglish ? 'CORRECT BIRTH DATE' : 'பிறந்த தேதி திருத்தம்',
      cancelText: widget.isEnglish ? 'CANCEL' : 'ரத்து',
      confirmText: widget.isEnglish ? 'SET DATE' : 'தேதி மாற்றுக',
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
    widget.onBirthDateChanged?.call(picked);
  }

  Future<void> _pickBirthTime(BuildContext context) async {
    if (!widget.canCorrectBirthTime) {
      widget.onBirthTimeCorrectionLocked?.call();
      return;
    }
    final birthDateTime = widget.birthDetails.dateTimeOfBirth;
    final picked = await AlpTimeWithSecondsPicker.show(
      context,
      hour: birthDateTime.hour,
      minute: birthDateTime.minute,
      second: birthDateTime.second,
      isEnglish: widget.isEnglish,
      title: widget.isEnglish ? 'Correct birth time' : 'பிறப்பு நேர திருத்தம்',
    );
    if (picked == null) {
      return;
    }
    widget.onBirthTimeChanged?.call(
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
    final isEnglish = widget.isEnglish;
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    final birthDateTime = widget.birthDetails.dateTimeOfBirth;
    final birthTimeEditable =
        widget.canCorrectBirthTime || widget.onBirthTimeCorrectionLocked != null;

    // 1. Compact HUD view (Single Row - saves ~95px viewport height for the chart!)
    if (!_isExpanded) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          ),
          boxShadow: AlpBrandColors.homeCardShadow,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AlpBrandColors.homeCream,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AlpBrandColors.homeGoldBorder),
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 18,
                color: AlpBrandColors.homeGold,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.birthDetails.city.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelFont.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${isEnglish ? "Transit" : "கோச்சாரம்"}: ${_eventDateFormat.format(widget.eventMoment)} ${_timeFormat.format(widget.eventMoment)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelFont.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AlpBrandColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _ActionButton(
              label: isEnglish ? 'Now' : 'இப்போது',
              onTap: () => widget.onEventChanged(DateTime.now()),
            ),
            if (widget.onShare != null) ...[
              const SizedBox(width: 4),
              _ActionButton(
                label: isEnglish ? 'Share' : 'பகிர்',
                icon: Icons.share_rounded,
                onTap: widget.onShare!,
              ),
            ],
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(
                Icons.expand_more_rounded,
                size: 22,
                color: AlpBrandColors.homeGold,
              ),
              tooltip: isEnglish ? 'Expand controls' : 'அமைப்புகள் விரிவாக்கு',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: () => setState(() => _isExpanded = true),
            ),
          ],
        ),
      );
    }

    // 2. Full expanded controls view
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                isEnglish ? 'Birth & Event Settings' : 'பிறப்பு & நிகழ்வு அமைப்புகள்',
                style: labelFont.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AlpBrandColors.homeGold,
                ),
              ),
              const Spacer(),
              if (widget.onShare != null) ...[
                InkWell(
                  onTap: widget.onShare,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AlpBrandColors.homeGoldLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.8),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.share_rounded,
                          size: 13,
                          color: AlpBrandColors.homeGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isEnglish ? 'Share' : 'பகிர்',
                          style: labelFont.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.homeGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              InkWell(
                onTap: () => setState(() => _isExpanded = false),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isEnglish ? 'Compact' : 'சுருக்கு',
                        style: labelFont.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AlpBrandColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.expand_less_rounded,
                        size: 18,
                        color: AlpBrandColors.homeGold,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _ToolbarRow(
            label: isEnglish ? 'Birth Details:' : 'பிறப்பு விவரம்:',
            labelFont: labelFont,
            children: [
              Expanded(
                child: _ValueChip(
                  text: _birthDateFormat.format(birthDateTime),
                  style: _ChipStyle.birth,
                  onTap: birthTimeEditable
                      ? () => _pickBirthDate(context)
                      : null,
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
                  text: widget.birthDetails.city.toUpperCase(),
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
                  text: _eventDateFormat.format(widget.eventMoment),
                  style: _ChipStyle.transit,
                  onTap: () => _pickEventDate(context),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ValueChip(
                  text: _timeFormat.format(widget.eventMoment),
                  style: _ChipStyle.transit,
                  onTap: () => _pickEventTime(context),
                ),
              ),
              const SizedBox(width: 6),
              _ActionButton(
                label: isEnglish ? 'Now' : 'தற்போது',
                onTap: () => widget.onEventChanged(DateTime.now()),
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
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: context.alpFont(TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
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
