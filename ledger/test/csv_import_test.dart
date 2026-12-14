import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/services/csv_import.dart';

void main() {
  test('parses bank-style CSV debit rows', () {
    const csv = '''
Date,Narration,Debit,Credit
14/12/2025,UPI-SWIGGY,420.00,
14/12/2025,SALARY,,75000
15/12/2025,UBER TRIP,180.50,
''';
    final rows = CsvImport.parse(csv);
    expect(rows.length, 2);
    expect(rows.first.amount, 420);
    expect(rows.first.source, anyOf('Bank', 'UPI'));
    expect(rows.any((r) => r.amount == 75000), isFalse);
  });

  test('parses freeform paste lines', () {
    const text = '''
14/12/2025 Swiggy 420
15 Dec 2025 Uber ₹180
''';
    final rows = CsvImport.parse(text);
    expect(rows.length, 2);
    expect(rows.first.amount, 420);
    expect(rows[1].amount, 180);
  });

  test('parseFlexibleDate handles India formats', () {
    expect(CsvImport.parseFlexibleDate('14/12/2025')?.day, 14);
    expect(CsvImport.parseFlexibleDate('2025-12-14')?.month, 12);
    expect(CsvImport.parseFlexibleDate('14 Dec 2025')?.year, 2025);
  });
}
