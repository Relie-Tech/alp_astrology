import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/models/chart_data.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/widgets/south_indian_chart_widget.dart';
import 'package:alp_mobile_app/shared/widgets/alp_chart_center_watermark.dart';

void main() {
  testWidgets('SouthIndianChartWidget renders watermark unblocked and title at bottom', (tester) async {
    const data = ChartData(
      type: ChartType.rasi,
      centerTitle: 'Rasi Chart',
      houses: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: SouthIndianChartWidget(
                data: data,
                useTamil: false,
              ),
            ),
          ),
        ),
      ),
    );

    // 1. Watermark exists and is positioned with top/center bias to stay clear of writing space & title
    final watermarkFinder = find.byType(AlpChartCenterWatermark);
    expect(watermarkFinder, findsOneWidget);

    final watermarkWidget = tester.widget<AlpChartCenterWatermark>(watermarkFinder);
    expect(watermarkWidget.alignment, const Alignment(0, -0.22));
    expect(watermarkWidget.opacity, 0.14);

    // 2. The title 'Rasi Chart' is present at the bottom of the center box
    final titleTextFinder = find.text('Rasi Chart');
    expect(titleTextFinder, findsOneWidget);

    // Verify Align widget with bottomCenter is ancestor of title
    final bottomAlignFinder = find.ancestor(
      of: titleTextFinder,
      matching: find.byWidgetPredicate(
        (widget) => widget is Align && widget.alignment == Alignment.bottomCenter,
      ),
    );
    expect(bottomAlignFinder, findsOneWidget);

    // 3. Title Y position is strictly lower than watermark center Y
    final watermarkOffset = tester.getCenter(watermarkFinder);
    final titleOffset = tester.getCenter(titleTextFinder);
    expect(titleOffset.dy > watermarkOffset.dy, isTrue);
  });
}
