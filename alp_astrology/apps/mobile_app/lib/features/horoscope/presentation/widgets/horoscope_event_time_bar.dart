import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_time_with_seconds_picker.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Pick a date/time to explore kundali at the birth place (transit / event moment).
class HoroscopeEventTimeBar extends StatelessWidget {
  const HoroscopeEventTimeBar({
    required this.eventMoment,
    required this.birthMoment,
    required this.isEnglish,
    required this.onChanged,
    super.key,
  });

  final DateTime eventMoment;
  final DateTime birthMoment;
  final bool isEnglish;
  final ValueChanged<DateTime> onChanged;

  bool get _isBirthMoment {
    return eventMoment.year == birthMoment.year &&
        eventMoment.month == birthMoment.month &&
        eventMoment.day == birthMoment.day &&
        eventMoment.hour == birthMoment.hour &&
        eventMoment.minute == birthMoment.minute;
  }

  bool get _isNow {
    final now = DateTime.now();
    return eventMoment.difference(now).inMinutes.abs() < 1;
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: eventMoment,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: isEnglish ? 'Event date' : 'நிகழ்வு தேதி',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AlpBrandColors.primary,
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
    onChanged(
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

  Future<void> _pickTime(BuildContext context) async {
    final picked = await AlpTimeWithSecondsPicker.show(
      context,
      hour: eventMoment.hour,
      minute: eventMoment.minute,
      second: eventMoment.second,
      isEnglish: isEnglish,
      title: isEnglish ? 'Event time' : 'நிகழ்வு நேரம்',
    );
    if (picked == null) {
      return;
    }
    onChanged(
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

  void _shift({required int days, required int hours}) {
    onChanged(eventMoment.add(Duration(days: days, hours: hours)));
  }

  String _formatTime(DateTime time) {
    final isPm = time.hour >= 12;
    final hour24 = time.hour;
    final hour12 = hour24 == 0
        ? 12
        : hour24 > 12
            ? hour24 - 12
            : hour24;
    final period = isEnglish ? (isPm ? 'PM' : 'AM') : (isPm ? 'ம.ப.' : 'கா.ப.');
    final hour = hour12.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second $period';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AlpBrandColors.secondary.withValues(alpha: 0.5),
                  AlpBrandColors.primary.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _StepButton(
                      icon: Icons.keyboard_double_arrow_left_rounded,
                      tooltip: isEnglish ? 'Previous day' : 'முந்தைய நாள்',
                      onTap: () => _shift(days: -1, hours: 0),
                    ),
                    _StepButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: isEnglish ? 'Previous hour' : 'முந்தைய மணி',
                      onTap: () => _shift(days: 0, hours: -1),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _MomentChip(
                        icon: Icons.calendar_today_outlined,
                        value: DateFormat('dd/MM/yyyy').format(eventMoment),
                        onTap: () => _pickDate(context),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _MomentChip(
                        icon: Icons.access_time_rounded,
                        value: _formatTime(eventMoment),
                        onTap: () => _pickTime(context),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _StepButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: isEnglish ? 'Next hour' : 'அடுத்த மணி',
                      onTap: () => _shift(days: 0, hours: 1),
                    ),
                    _StepButton(
                      icon: Icons.keyboard_double_arrow_right_rounded,
                      tooltip: isEnglish ? 'Next day' : 'அடுத்த நாள்',
                      onTap: () => _shift(days: 1, hours: 0),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _QuickActionChip(
                      label: isEnglish ? 'Birth' : 'பிறப்பு',
                      selected: _isBirthMoment,
                      onTap: () => onChanged(birthMoment),
                    ),
                    const SizedBox(width: 6),
                    _QuickActionChip(
                      label: isEnglish ? 'Now' : 'தற்போது',
                      selected: _isNow,
                      onTap: () => onChanged(DateTime.now()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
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
      color: selected
          ? AlpBrandColors.primary.withValues(alpha: 0.12)
          : const Color(0xFFF5F6FA),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: selected
                  ? AlpBrandColors.primary
                  : AlpBrandColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 36,
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 20, color: AlpBrandColors.primary),
      ),
    );
  }
}

class _MomentChip extends StatelessWidget {
  const _MomentChip({
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAFAFA),
      borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 14, color: AlpBrandColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
