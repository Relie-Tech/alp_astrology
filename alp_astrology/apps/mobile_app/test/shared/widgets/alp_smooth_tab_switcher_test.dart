import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/shared/widgets/alp_smooth_tab_switcher.dart';

void main() {
  testWidgets('AlpSmoothTabSwitcher renders child and animates between indices', (tester) async {
    int index = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () => setState(() => index = 1),
                    child: const Text('Next'),
                  ),
                  Expanded(
                    child: AlpSmoothTabSwitcher(
                      currentIndex: index,
                      child: Text('Tab content $index'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Tab content 0'), findsOneWidget);
    expect(find.text('Tab content 1'), findsNothing);

    // Tap next to switch tab
    await tester.tap(find.text('Next'));
    await tester.pump();

    // Mid-animation: both should be present during transition
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tab content 1'), findsOneWidget);

    // End animation
    await tester.pumpAndSettle();
    expect(find.text('Tab content 1'), findsOneWidget);
    expect(find.text('Tab content 0'), findsNothing);
  });
}
