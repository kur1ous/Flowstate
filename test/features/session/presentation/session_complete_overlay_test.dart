import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flowstate/features/session/presentation/session_complete_overlay.dart';

void main() {
  testWidgets('completion overlay renders content when visible', (tester) async {
    var dismissTapped = false;
    var startTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SessionCompleteOverlay(
            visible: true,
            label: 'Deep Work',
            completedCount: 2,
            sessionsPerVessel: 4,
            onDismiss: () {
              dismissTapped = true;
            },
            onStartAnother: () {
              startTapped = true;
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Session Complete'), findsOneWidget);
    expect(find.text('Deep Work'), findsOneWidget);
    expect(find.text('2 of 4 sessions complete today.'), findsOneWidget);

    await tester.tap(find.text('Start another'));
    await tester.pump();
    expect(startTapped, true);

    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(dismissTapped, true);
  });

  testWidgets('completion overlay hides interactions when not visible', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SessionCompleteOverlay(
            visible: false,
            label: 'Deep Work',
            completedCount: 1,
            sessionsPerVessel: 4,
            onDismiss: _noop,
            onStartAnother: _noop,
          ),
        ),
      ),
    );

    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is IgnorePointer && widget.ignoring,
      ),
      findsWidgets,
    );
  });
}

void _noop() {}
