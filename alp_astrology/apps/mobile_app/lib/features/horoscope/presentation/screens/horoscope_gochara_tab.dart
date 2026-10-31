import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/gochara_analysis.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/astrology_display_mapper.dart';
import '../providers/gochara_analysis_provider.dart';
import '../widgets/south_indian_chart_widget.dart';

/// Gocharam (Transit) tab — Vedic Navatara, Murthi Nirnaya, Vedha, Latta,
/// Dual V1 Rashi Chart (Natal + Transit in parens), and DMS comparison table.
class HoroscopeGocharaTab extends ConsumerWidget {
  const HoroscopeGocharaTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;

  static String _formatDms(double? longitude) {
    if (longitude == null) return '—';
    final total = (longitude % 360.0 + 360.0) % 360.0;
    final signIndex = (total / 30.0).floor();
    final degInSign = total % 30.0;
    final deg = degInSign.floor();
    final remMin = (degInSign - deg) * 60.0;
    final min = remMin.floor();
    final sec = ((remMin - min) * 60.0).round();

    final sStr = signIndex.toString().padLeft(2, '0');
    final dStr = deg.toString().padLeft(2, '0');
    final mStr = min.toString().padLeft(2, '0');
    final secStr = sec.toString().padLeft(2, '0');

    return '${sStr}s $dStr° $mStr\' $secStr"';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final query = GocharaQuery(
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        );

        final asyncAnalysis = ref.watch(gocharaAnalysisProvider(query));

        return asyncAnalysis.when(
          loading: () => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AlpBrandColors.homeGold),
                const SizedBox(height: 16),
                Text(
                  isEnglish
                      ? 'Calculating Gocharam (Transit) ephemeris…'
                      : 'கோட்சாரக் கணிதம் கணக்கிடப்படுகிறது…',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish),
                ),
              ],
            ),
          ),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEnglish
                    ? 'Unable to calculate Gocharam: $error'
                    : 'கோட்சாரம் கணக்கிட முடியவில்லை: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AlpBrandColors.textSecondary),
              ),
            ),
          ),
          data: (analysis) => _GocharaTabContent(
            analysis: analysis,
            birthDetails: birthDetails,
            isEnglish: isEnglish,
          ),
        );
      },
    );
  }
}

class _GocharaTabContent extends StatelessWidget {
  const _GocharaTabContent({
    required this.analysis,
    required this.birthDetails,
    required this.isEnglish,
  });

  final GocharaAnalysis analysis;
  final BirthDetails birthDetails;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final hPadding = AlpResponsive.pageHorizontalPadding(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(hPadding, 12, hPadding, AlpFormLayout.sectionGap),
      children: [
        // 1. Executive Sub-Lords Strip (ALP & Dasha hierarchy)
        _buildSubLordsBanner(context),
        const SizedBox(height: 16),

        // 2. Gochara Navatara & Murthi Analysis Table Card
        _buildGocharaAnalysisCard(context),
        const SizedBox(height: 20),

        // 3. V1 Dual Rashi Chart (Natal + Transit overlay)
        _buildDualChartCard(context),
        const SizedBox(height: 20),

        // 4. Natal vs Transit Detailed DMS Longitudes Table
        _buildComparisonTableCard(context),
      ],
    );
  }

  /// Section 1: ALP & Dasha micro sub-lords banner matching app luxury theme.
  Widget _buildSubLordsBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ALP Micro-lords
          _LordPathRow(
            badgeLabel: 'ALP',
            badgeGradient: AlpBrandColors.homeGoldGradient,
            pathText: analysis.alpLordPath,
            tooltip: isEnglish ? 'ALP Micro Sub-Lords' : 'அட்சய லக்ன உப-அதிபதிகள்',
          ),
          const Divider(height: 16, thickness: 0.8, color: Color(0xFFF1E6D3)),
          // Dasha Micro-lords
          _LordPathRow(
            badgeLabel: isEnglish ? 'Dasha' : 'தசா',
            badgeGradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
            ),
            pathText: analysis.dashaLordPath,
            tooltip: isEnglish ? 'Active Vimshottari Hierarchy' : 'தற்போதைய தசா-புக்தி படிநிலை',
          ),
        ],
      ),
    );
  }

  /// Section 2: Gochara Vedic Analysis Table (Tara, Murthi, Vedha, Latta).
  Widget _buildGocharaAnalysisCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF8EE),
              border: Border(
                bottom: BorderSide(color: Color(0xFFEADBCE), width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_graph_rounded,
                  size: 18,
                  color: AlpBrandColors.homeGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish
                        ? 'Gochara Transit Analysis (Vedic Criteria)'
                        : 'கோட்சார பலன் நிர்ணய அட்டவணை (நவதாரா & மூர்த்தி)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 44,
                columnSpacing: 18,
                horizontalMargin: 16,
                headingRowColor: WidgetStateProperty.all(const Color(0xFFFAF6EE)),
                columns: [
                  DataColumn(
                    label: Text(
                      isEnglish ? 'Criteria / கிரகங்கள்' : 'அளவீடுகள்',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: AlpBrandColors.homeGold,
                      ),
                    ),
                  ),
                  for (final p in analysis.planets)
                    DataColumn(
                      label: Text(
                        isEnglish ? p.name : p.tamilName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AlpBrandColors.textPrimary,
                        ),
                      ),
                    ),
                ],
                rows: [
                  // Row 1: Star from birth star
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Star from Birth Star' : 'பிறந்த நட்சத்திரத்திலிருந்து',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          Text(
                            isEnglish
                                ? '${p.starFromBirthStar} Star'
                                : '${p.starFromBirthStar} நட்சத்திரம்',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                ],
                  ),
                  // Row 2: Tara Balam
                  DataRow(
                    color: WidgetStateProperty.all(const Color(0xFFFDFBF7)),
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Tara (நவதாரா)' : 'தாரா பலம்',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          _buildTaraBadge(p.tara),
                        ),
                    ],
                  ),
                  // Row 3: Murthi Nirnaya
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Murthi Nirnaya' : 'மூர்த்தி நிர்ணயம்',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          _buildMurthiBadge(p.murthi),
                        ),
                    ],
                  ),
                  // Row 4: Vedha
                  DataRow(
                    color: WidgetStateProperty.all(const Color(0xFFFDFBF7)),
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Vedha' : 'வேதை',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          Text(
                            p.vedha,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.vedha != '-' ? Colors.red.shade700 : Colors.grey.shade600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  // Row 5: Vipareeta Vedha
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Vipareeta Vedha' : 'விபரீத வேதை',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          Text(
                            p.vipareetaVedha,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.vipareetaVedha != '-' ? Colors.green.shade700 : Colors.grey.shade600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  // Row 6: Latta
                  DataRow(
                    color: WidgetStateProperty.all(const Color(0xFFFDFBF7)),
                    cells: [
                      DataCell(
                        Text(
                          isEnglish ? 'Latta ?' : 'லட்டா தோஷம்',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final p in analysis.planets)
                        DataCell(
                          Text(
                            p.hasLatta
                                ? (isEnglish ? 'Yes' : 'உண்டு')
                                : (isEnglish ? 'No' : 'இல்லை'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.hasLatta ? Colors.red.shade700 : const Color(0xFF059669),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaraBadge(TaraBalam tara) {
    final label = tara.label(isEnglish: isEnglish);
    final isGood = tara.isAuspicious;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isGood ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isGood ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: isGood ? const Color(0xFF065F46) : const Color(0xFF991B1B),
        ),
      ),
    );
  }

  Widget _buildMurthiBadge(MurthiNirnaya murthi) {
    final label = murthi.label(isEnglish: isEnglish);
    final Color bg;
    final Color text;
    final Color border;

    switch (murthi) {
      case MurthiNirnaya.swarna:
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        border = const Color(0xFFFDE68A);
        break;
      case MurthiNirnaya.rajatha:
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF334155);
        border = const Color(0xFFCBD5E1);
        break;
      case MurthiNirnaya.thamra:
        bg = const Color(0xFFFFEDD5);
        text = const Color(0xFF9A3412);
        border = const Color(0xFFFED7AA);
        break;
      case MurthiNirnaya.loha:
        bg = const Color(0xFFF3F4F6);
        text = const Color(0xFF374151);
        border = const Color(0xFFD1D5DB);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  /// Section 3: Dual V1 Rashi Chart (Natal + Transit).
  Widget _buildDualChartCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.hub_outlined,
                size: 18,
                color: AlpBrandColors.homeGold,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'V1 Dual Rashi Chart (Natal & Transit)'
                      : 'V1 ராசிச் சக்கரம் (பிறப்பு + கோட்சாரம்)',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isEnglish
                ? 'Black: Natal Grahas · Red in Parens (...): Transit Grahas · * Vakram · + Combust'
                : 'கருப்பு: பிறப்பு கிரகங்கள் · சிவப்பு அடைப்புக்குறி (...): கோட்சார கிரகங்கள் · * வக்ரம் · + அஸ்தமனம்',
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          SouthIndianChartWidget(
            data: analysis.dualChartData,
            useTamil: !isEnglish,
            showPlanetDegrees: true,
          ),
        ],
      ),
    );
  }

  /// Section 4: Natal vs Gochara detailed table.
  Widget _buildComparisonTableCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF8EE),
              border: Border(
                bottom: BorderSide(color: Color(0xFFEADBCE), width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.table_chart_outlined,
                  size: 18,
                  color: AlpBrandColors.homeGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish
                        ? 'Natal vs Gochara Coordinates & Stars'
                        : 'பிறப்பு vs கோட்சார பாகை & நட்சத்திர விவரம்',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowMinHeight: 32,
              dataRowMaxHeight: 36,
              columnSpacing: 20,
              horizontalMargin: 16,
              headingRowColor: WidgetStateProperty.all(const Color(0xFFFAF6EE)),
              columns: [
                DataColumn(
                  label: Text(
                    isEnglish ? 'Point / கிரகம்' : 'பெயர்',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    isEnglish ? 'Status' : 'நிலை',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    isEnglish ? 'Longitude' : 'பாகை (DMS)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    isEnglish ? 'Pada' : 'பாதம்',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ),
              ],
              rows: [
                // Lagna
                _buildDualRow(
                  name: isEnglish ? 'Lagna' : 'லக்னம்',
                  natalLongitude: analysis.natalLagnamLongitude,
                  natalNakshatra: analysis.natalLagnamNakshatra,
                  natalPada: analysis.natalLagnamPada,
                  transitLongitude: analysis.transitLagnamLongitude,
                  transitNakshatra: analysis.transitLagnamNakshatra,
                  transitPada: analysis.transitLagnamPada,
                  isEven: false,
                )[0],
                _buildDualRow(
                  name: isEnglish ? 'Lagna' : 'லக்னம்',
                  natalLongitude: analysis.natalLagnamLongitude,
                  natalNakshatra: analysis.natalLagnamNakshatra,
                  natalPada: analysis.natalLagnamPada,
                  transitLongitude: analysis.transitLagnamLongitude,
                  transitNakshatra: analysis.transitLagnamNakshatra,
                  transitPada: analysis.transitLagnamPada,
                  isEven: false,
                )[1],

                // 9 Grahas
                for (var i = 0; i < analysis.planets.length; i++) ...[
                  _buildDualRow(
                    name: isEnglish
                        ? analysis.planets[i].name
                        : analysis.planets[i].tamilName,
                    natalLongitude: analysis.planets[i].natalLongitude,
                    natalNakshatra: analysis.planets[i].natalNakshatra,
                    natalPada: analysis.planets[i].natalPada,
                    transitLongitude: analysis.planets[i].transitLongitude,
                    transitNakshatra: analysis.planets[i].transitNakshatra,
                    transitPada: analysis.planets[i].transitPada,
                    isEven: i % 2 == 1,
                  )[0],
                  _buildDualRow(
                    name: isEnglish
                        ? analysis.planets[i].name
                        : analysis.planets[i].tamilName,
                    natalLongitude: analysis.planets[i].natalLongitude,
                    natalNakshatra: analysis.planets[i].natalNakshatra,
                    natalPada: analysis.planets[i].natalPada,
                    transitLongitude: analysis.planets[i].transitLongitude,
                    transitNakshatra: analysis.planets[i].transitNakshatra,
                    transitPada: analysis.planets[i].transitPada,
                    isEven: i % 2 == 1,
                  )[1],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<DataRow> _buildDualRow({
    required String name,
    required double? natalLongitude,
    required String natalNakshatra,
    required int? natalPada,
    required double transitLongitude,
    required String transitNakshatra,
    required int transitPada,
    required bool isEven,
  }) {
    final rowBg = isEven ? const Color(0xFFFDFBF7) : Colors.white;

    return [
      DataRow(
        color: WidgetStateProperty.all(rowBg),
        cells: [
          DataCell(
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          DataCell(
            Text(
              isEnglish ? 'Natal' : 'பிறப்பு',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          DataCell(
            Text(
              HoroscopeGocharaTab._formatDms(natalLongitude),
              style: const TextStyle(
                fontSize: 11.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          DataCell(
            Text(
              AstrologyDisplayMapper.nakshatra(natalNakshatra, isEnglish: isEnglish),
              style: const TextStyle(fontSize: 11.5),
            ),
          ),
          DataCell(
            Text(
              natalPada?.toString() ?? '—',
              style: const TextStyle(fontSize: 11.5),
            ),
          ),
        ],
      ),
      DataRow(
        color: WidgetStateProperty.all(rowBg),
        cells: [
          const DataCell(SizedBox.shrink()),
          DataCell(
            Text(
              isEnglish ? 'Transit' : 'கோட்ச',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB91C1C),
              ),
            ),
          ),
          DataCell(
            Text(
              HoroscopeGocharaTab._formatDms(transitLongitude),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB91C1C),
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          DataCell(
            Text(
              AstrologyDisplayMapper.nakshatra(transitNakshatra, isEnglish: isEnglish),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB91C1C),
              ),
            ),
          ),
          DataCell(
            Text(
              transitPada.toString(),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB91C1C),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}

class _LordPathRow extends StatelessWidget {
  const _LordPathRow({
    required this.badgeLabel,
    required this.badgeGradient,
    required this.pathText,
    required this.tooltip,
  });

  final String badgeLabel;
  final Gradient badgeGradient;
  final String pathText;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        Clipboard.setData(ClipboardData(text: pathText));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$badgeLabel: $pathText'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                gradient: badgeGradient,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Text(
                badgeLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Tooltip(
                message: tooltip,
                child: Text(
                  pathText,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            Icon(Icons.copy_rounded, size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

