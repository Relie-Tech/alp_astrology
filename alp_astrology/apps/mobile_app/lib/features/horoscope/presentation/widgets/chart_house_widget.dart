import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../mappers/astrology_display_mapper.dart';
import '../models/chart_display_style.dart';
import '../models/chart_house.dart';
import '../models/chart_planet.dart';
import 'chart_lagna_corner_marker.dart';
import 'chart_planet_widget.dart';

/// One fixed-sign house cell in the South Indian chart.
class ChartHouseWidget extends StatelessWidget {
  /// Creates [ChartHouseWidget].
  const ChartHouseWidget({
    required this.house,
    required this.useTamil,
    this.showPlanetDegrees = true,
    this.displayStyle = ChartDisplayStyle.standard,
    this.gradientPlanetName = 'ALP',
    super.key,
  });

  /// House data.
  final ChartHouse house;

  /// Whether Tamil abbreviations are shown.
  final bool useTamil;

  /// When false, sidereal degrees are hidden inside chart cells.
  final bool showPlanetDegrees;

  /// Standard mobile vs desktop compact layout.
  final ChartDisplayStyle displayStyle;

  /// Planet name that gets the theme gradient (e.g. `ALP` or `ARP`).
  final String gradientPlanetName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = displayStyle == ChartDisplayStyle.desktopCompact;
    final borderWidth = isDesktop ? 1.6 : 1.3;
    final Color cellBorderColor;
    final Color cellFill;
    if (house.highlightRed) {
      cellBorderColor = const Color(0xFFB71C1C);
      cellFill = const Color(0xFFD32F2F);
    } else if (house.highlightBlue) {
      // ALP's D9 sign — wins over soonya when both apply.
      cellBorderColor = const Color(0xFF64B5F6);
      cellFill = const Color(0xFFBBDEFB);
    } else if (house.highlightSoonya) {
      cellBorderColor = AlpBrandColors.soonyaRasiBorder;
      cellFill = AlpBrandColors.soonyaRasiFill;
    } else {
      cellBorderColor = AlpBrandColors.homeGold.withValues(alpha: 0.45);
      cellFill = isDesktop
          ? Colors.white
          : const Color(0xFFFDFBF7);
    }

    final alpMarker =
        house.planets.where((planet) => planet.name == 'ALP').toList();
    final arpMarker =
        house.planets.where((planet) => planet.name == 'ARP').toList();
    final bodies = house.planets
        .where((planet) =>
            !planet.isLagna &&
            planet.name != 'ALP' &&
            planet.name != 'ARP')
        .toList();
    final hasPlanets =
        alpMarker.isNotEmpty || arpMarker.isNotEmpty || bodies.isNotEmpty;
    final lightPlanetText = house.highlightRed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: cellFill,
            border: Border.all(color: cellBorderColor, width: borderWidth),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(4, isDesktop ? 8 : 6, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isDesktop) ...[
                  Text(
                    AstrologyDisplayMapper.sign(
                      house.signName,
                      isEnglish: !useTamil,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.homeGold.withValues(alpha: 0.9),
                      fontSize: 10.5,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Expanded(
                  child: !hasPlanets
                      ? const SizedBox.shrink()
                      : isDesktop
                          ? _DesktopPlanetStack(
                              alpMarker: alpMarker,
                              arpMarker: arpMarker,
                              bodies: bodies,
                              useTamil: useTamil,
                              displayStyle: displayStyle,
                              lightPlanetText: lightPlanetText,
                              gradientPlanetName: gradientPlanetName,
                            )
                          : _ChartHousePlanets(
                              alpMarker: alpMarker,
                              arpMarker: arpMarker,
                              bodies: bodies,
                              useTamil: useTamil,
                              showPlanetDegrees: showPlanetDegrees,
                              displayStyle: displayStyle,
                              lightPlanetText: lightPlanetText,
                              gradientPlanetName: gradientPlanetName,
                            ),
                ),
              ],
            ),
          ),
        ),
        if (house.isLagnaHouse)
          Positioned(
            left: isDesktop ? 3 : 2,
            top: isDesktop ? 4 : 2,
            child: ChartLagnaCornerMarker(
              size: isDesktop ? 22 : 19,
              strokeWidth: isDesktop ? 2.4 : 2.2,
            ),
          ),
        if (house.bhavaNumber != null)
          Positioned(
            right: isDesktop ? 5 : 4,
            bottom: isDesktop ? 4 : 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
              decoration: BoxDecoration(
                color: AlpBrandColors.homeCream.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                '${house.bhavaNumber}',
                style: TextStyle(
                  fontSize: isDesktop ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: AlpBrandColors.homeGold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChartHousePlanets extends StatelessWidget {
  const _ChartHousePlanets({
    required this.alpMarker,
    required this.arpMarker,
    required this.bodies,
    required this.useTamil,
    required this.showPlanetDegrees,
    required this.displayStyle,
    required this.lightPlanetText,
    required this.gradientPlanetName,
  });

  final List<ChartPlanet> alpMarker;
  final List<ChartPlanet> arpMarker;
  final List<ChartPlanet> bodies;
  final bool useTamil;
  final bool showPlanetDegrees;
  final ChartDisplayStyle displayStyle;
  final bool lightPlanetText;
  final String gradientPlanetName;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (alpMarker.isNotEmpty)
            ChartPlanetWidget(
              planet: alpMarker.first,
              useTamil: useTamil,
              showDegrees: showPlanetDegrees,
              displayStyle: displayStyle,
              lightText: lightPlanetText,
              gradientPlanetName: gradientPlanetName,
            ),
          if (arpMarker.isNotEmpty) ...[
            if (alpMarker.isNotEmpty) const SizedBox(height: 2),
            ChartPlanetWidget(
              planet: arpMarker.first,
              useTamil: useTamil,
              showDegrees: showPlanetDegrees,
              displayStyle: displayStyle,
              lightText: lightPlanetText,
              gradientPlanetName: gradientPlanetName,
            ),
          ],
          if (bodies.isNotEmpty) ...[
            if (alpMarker.isNotEmpty || arpMarker.isNotEmpty)
              const SizedBox(height: 2),
            for (var i = 0; i < bodies.length; i++) ...[
              if (i > 0) const SizedBox(height: 2),
              ChartPlanetWidget(
                planet: bodies[i],
                useTamil: useTamil,
                showDegrees: showPlanetDegrees,
                displayStyle: displayStyle,
                lightText: lightPlanetText,
                gradientPlanetName: gradientPlanetName,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DesktopPlanetStack extends StatelessWidget {
  const _DesktopPlanetStack({
    required this.alpMarker,
    required this.arpMarker,
    required this.bodies,
    required this.useTamil,
    required this.displayStyle,
    required this.lightPlanetText,
    required this.gradientPlanetName,
  });

  final List<ChartPlanet> alpMarker;
  final List<ChartPlanet> arpMarker;
  final List<ChartPlanet> bodies;
  final bool useTamil;
  final ChartDisplayStyle displayStyle;
  final bool lightPlanetText;
  final String gradientPlanetName;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (alpMarker.isNotEmpty)
            ChartPlanetWidget(
              planet: alpMarker.first,
              useTamil: useTamil,
              showDegrees: false,
              displayStyle: displayStyle,
              lightText: lightPlanetText,
              gradientPlanetName: gradientPlanetName,
            ),
          if (arpMarker.isNotEmpty) ...[
            if (alpMarker.isNotEmpty) const SizedBox(height: 2),
            ChartPlanetWidget(
              planet: arpMarker.first,
              useTamil: useTamil,
              showDegrees: false,
              displayStyle: displayStyle,
              lightText: lightPlanetText,
              gradientPlanetName: gradientPlanetName,
            ),
          ],
          if (bodies.isNotEmpty) ...[
            if (alpMarker.isNotEmpty || arpMarker.isNotEmpty)
              const SizedBox(height: 2),
            for (var i = 0; i < bodies.length; i++) ...[
              if (i > 0) const SizedBox(height: 2),
              ChartPlanetWidget(
                planet: bodies[i],
                useTamil: useTamil,
                showDegrees: false,
                displayStyle: displayStyle,
                lightText: lightPlanetText,
                gradientPlanetName: gradientPlanetName,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
