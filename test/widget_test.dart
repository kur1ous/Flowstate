import 'package:flutter_test/flutter_test.dart';

import 'package:flowstate/core/utils/duration_utils.dart';

void main() {
  test('formatAsClock formats duration', () {
    expect(formatAsClock(1500), '25:00');
    expect(formatAsClock(65), '01:05');
  });
}
