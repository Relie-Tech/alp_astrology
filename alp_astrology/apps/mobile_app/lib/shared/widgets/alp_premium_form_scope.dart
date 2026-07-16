import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';

/// When present, form fields use the home-screen premium cream + gold styling.
class AlpPremiumFormScope extends InheritedWidget {
  const AlpPremiumFormScope({
    required super.child,
    this.enabled = true,
    super.key,
  });

  final bool enabled;

  static bool isPremium(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AlpPremiumFormScope>()
            ?.enabled ??
        false;
  }

  static Color fieldFill(BuildContext context) =>
      isPremium(context) ? AlpBrandColors.homeCream : const Color(0xFFFAFAFA);

  static Color fieldFillDisabled(BuildContext context) =>
      isPremium(context) ? AlpBrandColors.homeCream : const Color(0xFFF0F0F0);

  static Color borderColor(BuildContext context) => isPremium(context)
      ? AlpBrandColors.homeGoldBorder
      : Colors.black.withValues(alpha: 0.1);

  static Color focusColor(BuildContext context) =>
      isPremium(context) ? AlpBrandColors.homeGold : AlpBrandColors.primary;

  static Color iconColor(BuildContext context) => isPremium(context)
      ? AlpBrandColors.homeGold
      : AlpBrandColors.textSecondary;

  static Color labelColor(BuildContext context) => isPremium(context)
      ? AlpBrandColors.homeGold
      : AlpBrandColors.textSecondary;

  @override
  bool updateShouldNotify(AlpPremiumFormScope oldWidget) =>
      enabled != oldWidget.enabled;
}
