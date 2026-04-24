import 'package:flutter/widgets.dart';

class LifecycleService with WidgetsBindingObserver {
  LifecycleService({required this.onBackgrounded, required this.onForegrounded});

  final VoidCallback onBackgrounded;
  final VoidCallback onForegrounded;

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      onBackgrounded();
    }
    if (state == AppLifecycleState.resumed) {
      onForegrounded();
    }
  }
}
