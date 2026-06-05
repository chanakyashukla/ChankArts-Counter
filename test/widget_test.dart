import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chankarts_counter/main.dart';

void main() {
  testWidgets('counter flow, tabs, and reset work', (WidgetTester tester) async {
    await tester.pumpWidget(const ChankartsCounterApp());

    expect(find.text('0000000'), findsOneWidget);
    expect(find.text('TAP ANYWHERE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('counter_tap_surface')));
    await tester.pump();

    expect(find.text('0000001'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('SESSION TAPS'), findsOneWidget);

    await tester.tap(find.text('Counter'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('RESET'));
    await tester.tap(find.text('RESET'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Counter?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(find.text('0000000'), findsOneWidget);
  });
}
