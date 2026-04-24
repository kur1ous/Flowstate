import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/application/settings_controller.dart';

class BootstrapScreen extends ConsumerStatefulWidget {
  const BootstrapScreen({super.key});

  @override
  ConsumerState<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends ConsumerState<BootstrapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsControllerProvider, (_, next) {
      _route();
    });

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  void _route() {
    final settingsState = ref.read(settingsControllerProvider);
    settingsState.whenOrNull(
      data: (settings) {
        if (!mounted) {
          return;
        }
        if (settings.onboardingComplete) {
          context.go('/session');
        } else {
          context.go('/onboarding');
        }
      },
    );
  }
}
