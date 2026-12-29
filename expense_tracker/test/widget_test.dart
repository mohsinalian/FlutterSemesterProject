import 'package:expense_tracker/models/txn.dart';
import 'package:expense_tracker/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money is formatted in rupees', () {
    expect(money(1250000), 'Rs. 1,250,000');
    expect(money(-99.5), '-Rs. 99.50');
  });

  test('transaction survives a map round trip', () {
    final t = Txn(
        userId: 1, title: 'Tea', amount: 80, category: 'Food',
        type: 'expense', date: DateTime(2026, 12, 29));
    final copy = Txn.fromMap(t.toMap());
    expect(copy.date, t.date);
    expect(total([copy], income: false), 80);
  });
}
