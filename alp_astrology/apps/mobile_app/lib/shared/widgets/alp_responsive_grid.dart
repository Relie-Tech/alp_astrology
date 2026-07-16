import 'package:flutter/material.dart';

import '../layout/alp_responsive.dart';

/// Wrap-based responsive grid: 2 / 3 / 4 columns by viewport width.
class AlpResponsiveGrid extends StatelessWidget {
  const AlpResponsiveGrid({
    required this.itemCount,
    required this.itemBuilder,
    this.spacing,
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = spacing ?? AlpResponsive.gridSpacing(context);
        final columns =
            AlpResponsive.gridColumnCountForWidth(constraints.maxWidth);
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < itemCount; i++)
              SizedBox(
                width: itemWidth,
                child: itemBuilder(context, i),
              ),
          ],
        );
      },
    );
  }
}
