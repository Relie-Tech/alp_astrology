import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../models/home_menu_item.dart';
import 'alp_home_layout_metrics.dart';
import 'alp_menu_card.dart';

/// Responsive home menu grid (2 / 3 / 4 columns, uniform row heights).
class AlpHomeMenuGrid extends StatelessWidget {
  const AlpHomeMenuGrid({
    required this.items,
    required this.selectedId,
    required this.onItemTap,
    required this.languageCode,
    super.key,
  });

  final List<HomeMenuItem> items;
  final String? selectedId;
  final Future<void> Function(HomeMenuItem) onItemTap;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final isEnglish = languageCode == 'en';
    final metrics = AlpHomeLayoutMetrics.of(context, isEnglish: isEnglish);

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            AlpResponsive.gridColumnCountForWidth(constraints.maxWidth);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: metrics.gridSpacing,
            mainAxisSpacing: metrics.gridSpacing,
            mainAxisExtent: metrics.cardHeight,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return AlpMenuCard(
              title: item.gridTitleFor(languageCode),
              icon: item.icon,
              accentColor: item.accentColor,
              metrics: metrics,
              isSelected: item.id == selectedId,
              isEnglish: isEnglish,
              onTap: () => onItemTap(item),
            );
          },

        );
      },
    );
  }
}
