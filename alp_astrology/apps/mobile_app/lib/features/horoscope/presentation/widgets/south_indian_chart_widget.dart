import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../shared/widgets/alp_brand_text.dart';
import '../../../../shared/widgets/alp_chart_center_watermark.dart';
import '../models/chart_data.dart';
import '../models/chart_display_style.dart';
import 'chart_house_widget.dart';

/// Traditional South Indian astrology chart (4×4 grid, fixed signs).
class SouthIndianChartWidget extends StatelessWidget {
  /// Creates [SouthIndianChartWidget].
  const SouthIndianChartWidget({
    required this.data,
    this.useTamil = false,
    this.showPlanetDegrees = true,
    this.displayStyle = ChartDisplayStyle.standard,
    this.gradientPlanetName = 'ALP',
    super.key,
  });

  /// Chart payload.
  final ChartData data;

  /// When true, Tamil abbreviations are shown; otherwise English.
  final bool useTamil;

  /// When false, sidereal degrees are hidden inside chart cells.
  final bool showPlanetDegrees;

  /// Standard mobile vs desktop compact layout.
  final ChartDisplayStyle displayStyle;

  /// Planet name that gets the theme gradient (e.g. `ALP` or `ARP`).
  final String gradientPlanetName;

  static const List<({int row, int col})> _gridPositions = [
    (row: 0, col: 0),
    (row: 0, col: 1),
    (row: 0, col: 2),
    (row: 0, col: 3),
    (row: 1, col: 0),
    (row: 1, col: 3),
    (row: 2, col: 0),
    (row: 2, col: 3),
    (row: 3, col: 0),
    (row: 3, col: 1),
    (row: 3, col: 2),
    (row: 3, col: 3),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = displayStyle == ChartDisplayStyle.desktopCompact;
    final outerBorderWidth = isDesktop ? 2.2 : 2.0;
    final innerBorderWidth = isDesktop ? 2.0 : 1.8;
    final frameRadius = isDesktop ? 8.0 : 6.0;
    // Crisp, darker prominent border for sharp visibility during screen sharing & video
    const frameBorderColor = Color(0xFF5C3818);
    const gridBorderColor = Color(0xFF6B4226);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SizedBox(
            width: constraints.maxWidth,
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(frameRadius),
                  border: Border.all(
                    color: frameBorderColor,
                    width: outerBorderWidth,
                  ),
                  boxShadow: isDesktop ? AlpBrandColors.homeCardShadow : null,
                ),
                clipBehavior: Clip.antiAlias,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final cellW = box.maxWidth / 4;
                    final cellH = box.maxHeight / 4;
                    // Compact watermark shifted up so ALP logo and bow remain unblocked
                    // while opening a wide writing space for online teaching stylus notes.
                    final centerLogoSize = (cellW < cellH ? cellW : cellH) * 2 * 0.44;

                    return Stack(
                      children: [
                        for (final position in _gridPositions)
                          if (data.houseAt(position.row, position.col) != null)
                            Positioned(
                              left: position.col * cellW,
                              top: position.row * cellH,
                              width: cellW,
                              height: cellH,
                              child: ChartHouseWidget(
                                house:
                                    data.houseAt(position.row, position.col)!,
                                useTamil: useTamil,
                                showPlanetDegrees: showPlanetDegrees,
                                displayStyle: displayStyle,
                                gradientPlanetName: gradientPlanetName,
                              ),
                            ),
                        Positioned(
                          left: cellW,
                          top: cellH,
                          width: cellW * 2,
                          height: cellH * 2,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AlpBrandColors.homeCream.withValues(alpha: 0.45),
                              border: Border.all(
                                color: gridBorderColor,
                                width: innerBorderWidth,
                              ),
                            ),
                            padding: EdgeInsets.all(box.maxWidth * 0.015),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AlpChartCenterWatermark(
                                  size: centerLogoSize,
                                  opacity: 0.14,
                                  alignment: const Alignment(0, -0.22),
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      bottom: (cellH * 2) * 0.03,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.90),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
                                          width: 1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AlpBrandColors.homeGold.withValues(alpha: 0.06),
                                            blurRadius: 4,
                                            offset: const Offset(0, 1.5),
                                          ),
                                        ],
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: data.centerTitleGradient
                                            ? AlpGradientText(
                                                text: data.centerTitle,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                style: theme.textTheme.titleMedium!.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: isDesktop ? 0.2 : 0.4,
                                                  fontSize: isDesktop ? 13.5 : 12,
                                                ),
                                              )
                                            : Text(
                                                data.centerTitle,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                style: theme.textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: isDesktop ? 0.2 : 0.4,
                                                  color: AlpBrandColors.homeGold,
                                                  fontSize: isDesktop ? 13.5 : 12,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
