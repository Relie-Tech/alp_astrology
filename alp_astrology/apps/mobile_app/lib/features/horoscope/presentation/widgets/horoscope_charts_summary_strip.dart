import 'package:flutter/material.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/horoscope_charts_summary_mapper.dart';

/// Centered identity and ALP lagna block above the Rasi chart matching Image 3.
class HoroscopeChartsSummaryStrip extends StatelessWidget {
  const HoroscopeChartsSummaryStrip({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.showDurationRanges = true,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool showDurationRanges;

  @override
  Widget build(BuildContext context) {
    final data = HoroscopeChartsSummaryMapper.getData(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
    );

    const bodyStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
      height: 1.42,
      letterSpacing: 0.1,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Line 1: Name  CLIENT_NAME, DATE TIME, PLACE
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: data.namePrefix,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    letterSpacing: 0.2,
                  ),
                ),
                TextSpan(
                  text: data.clientDetails,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0033CC), // Vibrant blue matching Image 3
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Line 2: Age: 54y 01m 10d,
          Text(
            data.ageLine,
            textAlign: TextAlign.center,
            style: bodyStyle,
          ),

          // Line 3: ALP lagna in சதயம் star, 4 pada from
          if (data.alpPadaTitle != null)
            Text(
              data.alpPadaTitle!,
              textAlign: TextAlign.center,
              style: bodyStyle,
            ),

          // Line 4: 07-FEB-2026 17:28:58 to 20-MAR-2027 13:22:53,
          if (showDurationRanges && data.alpPadaRange != null)
            Text(
              data.alpPadaRange!,
              textAlign: TextAlign.center,
              style: bodyStyle,
            ),

          // Line 5: ALP lagna in கும்பம் sign, from
          if (data.alpSignTitle != null)
            Text(
              data.alpSignTitle!,
              textAlign: TextAlign.center,
              style: bodyStyle,
            ),

          // Line 6: 19-JUL-2020 13:59:26 to 20-JUL-2030 01:04:36
          if (showDurationRanges && data.alpSignRange != null)
            Text(
              data.alpSignRange!,
              textAlign: TextAlign.center,
              style: bodyStyle,
            ),
        ],
      ),
    );
  }
}
