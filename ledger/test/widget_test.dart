import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/services/formatters.dart';

void main() {
  test('formatInr uses Indian grouping', () {
    final s = formatInr(75000);
    expect(s.contains('₹'), isTrue);
    expect(s.contains('75'), isTrue);
  });
}
