import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/widgets/alp_brand_text.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../mappers/astrology_display_mapper.dart';
import '../models/planet_detail_row.dart';
import '../utils/sidereal_longitude_formatter.dart';

/// Compact graha / nakshatra / pada / longitude table between Rasi and Navamsa.
class ChartGrahaSummaryTable extends StatelessWidget {
  const ChartGrahaSummaryTable({
    required this.rows,
    required this.isEnglish,
    this.useDesktopStyle = false,
    this.seamlessTop = false,
    this.gradientPlanetName = 'ALP',
    super.key,
  });

  final List<PlanetDetailRow> rows;
  final bool isEnglish;
  final bool useDesktopStyle;

  /// When true, omits the top border so the table sits flush under the meta panel.
  final bool seamlessTop;

  /// Planet name that gets the theme gradient (e.g. `ALP` or `ARP`).
  final String gradientPlanetName;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    final cellStyle = (useDesktopStyle
            ? AlpTypography.forLanguage(isEnglish: isEnglish)
            : GoogleFonts.inter())
        .copyWith(
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: AlpBrandColors.textPrimary,
      height: 1.25,
    );

    final longitudeStyle = cellStyle.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 13.0,
      fontWeight: FontWeight.w600,
    );

    final headerStyle = cellStyle.copyWith(
      fontWeight: FontWeight.w800,
      fontSize: 13.0,
      color: AlpBrandColors.homeGold,
      letterSpacing: 0.2,
    );

    final edgeColor =
        useDesktopStyle ? Colors.black.withValues(alpha: 0.18) : Colors.black;
    final edgeWidth = useDesktopStyle ? 2.0 : 1.0;

    final tableBorder = seamlessTop
        ? Border(
            left: BorderSide(color: edgeColor, width: edgeWidth),
            right: BorderSide(color: edgeColor, width: edgeWidth),
            bottom: BorderSide(color: edgeColor, width: edgeWidth),
          )
        : Border.all(color: edgeColor, width: edgeWidth);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: tableBorder,
      ),
      child: Table(
        border: TableBorder(
          left: BorderSide(color: edgeColor, width: 1),
          right: BorderSide(color: edgeColor, width: 1),
          bottom: BorderSide(color: edgeColor, width: 1),
          horizontalInside: BorderSide(color: edgeColor, width: 1),
          verticalInside: BorderSide(color: edgeColor, width: 1),
          top: seamlessTop ? BorderSide.none : BorderSide(color: edgeColor, width: 1),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: FlexColumnWidth(1.1),
          1: FlexColumnWidth(1.4),
          2: FixedColumnWidth(34),
          3: FlexColumnWidth(1.8),
        },
        children: [
          if (useDesktopStyle)
            TableRow(
              decoration: BoxDecoration(
                color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.12),
                border: Border(
                  bottom: BorderSide(
                    color: AlpBrandColors.homeGoldBorder,
                  ),
                ),
              ),
              children: [
                _cell(
                  'Name',
                  headerStyle,
                  align: TextAlign.center,
                ),
                _cell(
                  isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
                  headerStyle,
                  align: TextAlign.center,
                ),
                _cell(
                  isEnglish ? 'Pada' : 'பாத',
                  headerStyle,
                  align: TextAlign.center,
                ),
                _cell(
                  'Longitude',
                  headerStyle,
                  align: TextAlign.center,
                ),
              ],
            ),
          for (final row in rows)
            TableRow(
              children: [
                _nameCell(
                  planetName: row.planetName,
                  style: cellStyle,
                  isEnglish: isEnglish,
                ),
                _cell(
                  row.nakshatra == '—'
                      ? '—'
                      : AstrologyDisplayMapper.nakshatra(
                          row.nakshatra,
                          isEnglish: isEnglish,
                        ),
                  cellStyle,
                ),
                _cell(
                  row.padaLabel,
                  cellStyle,
                  align: TextAlign.center,
                ),
                _cell(
                  row.longitude == null
                      ? '—'
                      : SiderealLongitudeFormatter.format(row.longitude!),
                  longitudeStyle,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _nameCell({
    required String planetName,
    required TextStyle style,
    required bool isEnglish,
  }) {
    final label = AstrologyDisplayMapper.compactPlanet(
      planetName,
      isEnglish: isEnglish,
    );

    if (planetName == gradientPlanetName) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Center(
          child: AlpGradientText(
            text: label,
            style: style.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      );
    }

    if (planetName == 'ALP' ||
        planetName == 'AB' ||
        planetName == 'ARP') {
      return _cell(
        label,
        style.copyWith(fontWeight: FontWeight.w800),
        align: TextAlign.center,
      );
    }

    return _cell(label, style, align: TextAlign.center);
  }

  Widget _cell(
    String text,
    TextStyle style, {
    TextAlign align = TextAlign.left,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Text(
        text,
        textAlign: align,
        style: style,
      ),
    );
  }
}
