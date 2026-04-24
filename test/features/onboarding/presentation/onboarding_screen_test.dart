import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flowstate/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets('onboarding renders first step and skip', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: OnboardingScreen()),
      ),
    );

    expect(find.text('Welcome to Flow'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Fill your vessel with focus'), findsOneWidget);
  });
}
