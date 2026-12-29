import 'package:flutter/material.dart';
import '../models/txn.dart';
import '../widgets/widgets.dart';

/// Totals, category breakdown and monthly expenses.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.txns});
  final List<Txn> txns;

  @override
  Widget build(BuildContext context) {
    final expense = total(txns, income: false);
    final byCategory = <String, double>{};
    final byMonth = <String, double>{};
    // txns is newest first, so months are added newest first too.
    for (final t in txns.where((t) => !t.isIncome)) {
      byCategory.update(t.category, (v) => v + t.amount,
          ifAbsent: () => t.amount);
      byMonth.update('${months[t.date.month - 1]} ${t.date.year}',
          (v) => v + t.amount,
          ifAbsent: () => t.amount);
    }
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final heading = Theme.of(context).textTheme.titleMedium;

    Widget bar(String label, double value, double max) => Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$label: ${money(value)}'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                  value: value / max,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8)),
            ]),
          ),
        );
    final highestMonth =
        byMonth.values.fold(0.0, (m, v) => v > m ? v : m);

    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(
            child: AmountCard('Total income', total(txns, income: true),
                Theme.of(context).colorScheme.primary)),
        const SizedBox(width: 10),
        Expanded(
            child:
                AmountCard('Total expenses', expense, Colors.red.shade700)),
      ]),
      if (byCategory.isEmpty)
        const Text('Add an expense to see your charts.')
      else ...[
        Text('Expenses by category', style: heading),
        const SizedBox(height: 10),
        for (final e in sorted)
          bar('${e.key} (${(e.value * 100 / expense).round()}%)', e.value,
              expense),
        const SizedBox(height: 8),
        Text('Monthly expenses', style: heading),
        const SizedBox(height: 10),
        for (final e in byMonth.entries) bar(e.key, e.value, highestMonth),
      ],
    ]);
  }
}
