import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';
import '../../theme/alp_typography.dart';

/// Picks hour, minute, and second (24-hour clock) in a centered dialog.
abstract final class AlpTimeWithSecondsPicker {
  /// Shows a dialog wheel picker; returns `null` when dismissed.
  static Future<({int hour, int minute, int second})?> show(
    BuildContext context, {
    required int hour,
    required int minute,
    required int second,
    required bool isEnglish,
    String? title,
  }) {
    return showDialog<({int hour, int minute, int second})>(
      context: context,
      builder: (context) {
        return _AlpTimeWithSecondsDialog(
          initialHour: hour,
          initialMinute: minute,
          initialSecond: second,
          isEnglish: isEnglish,
          title: title,
        );
      },
    );
  }
}

class _AlpTimeWithSecondsDialog extends StatefulWidget {
  const _AlpTimeWithSecondsDialog({
    required this.initialHour,
    required this.initialMinute,
    required this.initialSecond,
    required this.isEnglish,
    this.title,
  });

  final int initialHour;
  final int initialMinute;
  final int initialSecond;
  final bool isEnglish;
  final String? title;

  @override
  State<_AlpTimeWithSecondsDialog> createState() =>
      _AlpTimeWithSecondsDialogState();
}

class _AlpTimeWithSecondsDialogState extends State<_AlpTimeWithSecondsDialog> {
  static const _itemExtent = 40.0;
  static const _visibleRows = 5;
  static const _pickerHeight = _itemExtent * _visibleRows;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _secondController;

  late int _hour;
  late int _minute;
  late int _second;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialHour;
    _minute = widget.initialMinute;
    _second = widget.initialSecond;
    _hourController = FixedExtentScrollController(initialItem: _hour);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
    _secondController = FixedExtentScrollController(initialItem: _second);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  void _syncSelection() {
    setState(() {
      _hour = _hourController.selectedItem;
      _minute = _minuteController.selectedItem;
      // Looping seconds wheel — selectedItem can exceed 0..59.
      _second = _secondController.selectedItem % 60;
    });
  }

  void _confirm() {
    Navigator.of(context).pop((
      hour: _hour,
      minute: _minute,
      second: _second,
    ));
  }

  String get _previewTime {
    return '${_hour.toString().padLeft(2, '0')}:'
        '${_minute.toString().padLeft(2, '0')}:'
        '${_second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final textFont = AlpTypography.forLanguage(isEnglish: widget.isEnglish);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      backgroundColor: AlpBrandColors.homeCream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _previewTime,
                style: textFont.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  color: AlpBrandColors.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: _pickerHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      children: [
                        _wheel(
                          controller: _hourController,
                          count: 24,
                          looping: false,
                          onChanged: _syncSelection,
                        ),
                        _wheel(
                          controller: _minuteController,
                          count: 60,
                          looping: false,
                          onChanged: _syncSelection,
                        ),
                        _wheel(
                          controller: _secondController,
                          count: 60,
                          // Allow scrolling back past 00 → 59, 58, …
                          looping: true,
                          onChanged: _syncSelection,
                        ),
                      ],
                    ),
                    IgnorePointer(
                      child: Container(
                        height: _itemExtent,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: Colors.black.withValues(alpha: 0.18),
                            ),
                            bottom: BorderSide(
                              color: Colors.black.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          widget.isEnglish ? 'CANCEL' : 'ரத்து',
                          style: textFont.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AlpBrandColors.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _confirm,
                        child: Text(
                          widget.isEnglish ? 'SET TIME' : 'நேரம் சேர்க்க',
                          style: textFont.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AlpBrandColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required bool looping,
    required VoidCallback onChanged,
  }) {
    return Expanded(
      child: CupertinoPicker(
        scrollController: controller,
        itemExtent: _itemExtent,
        magnification: 1.08,
        squeeze: 1.05,
        useMagnifier: true,
        looping: looping,
        onSelectedItemChanged: (_) => onChanged(),
        selectionOverlay: const SizedBox.shrink(),
        children: List.generate(
          count,
          (index) => Center(
            child: Text(
              index.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontSize: 20,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
