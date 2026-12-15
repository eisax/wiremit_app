import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  testWidgets('WmButton renders label and handles tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: WmTheme.light(),
        home: Scaffold(
          body: WmButton(
            label: 'Submit',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Submit'), findsOneWidget);
    await tester.tap(find.text('Submit'));
    expect(tapped, isTrue);
  });

  testWidgets('WmStatusChip renders in dark mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: WmTheme.dark(),
        home: const Scaffold(
          body: WmStatusChip(label: 'Pending', kind: WmStatusKind.pending),
        ),
      ),
    );

    expect(find.text('Pending'), findsOneWidget);
  });
}
