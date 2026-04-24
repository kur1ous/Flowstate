abstract class FocusLockService {
  Future<void> startMonitoring();
  Future<void> stopMonitoring();
}

class NoOpFocusLockService implements FocusLockService {
  @override
  Future<void> startMonitoring() async {}

  @override
  Future<void> stopMonitoring() async {}
}
