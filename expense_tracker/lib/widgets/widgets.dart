import 'package:flutter/material.dart';
import '../models/txn.dart';

const categoryIcons = {
  'Food': Icons.restaurant,
  'Transport': Icons.directions_bus,
  'Shopping': Icons.shopping_bag,
  'Education': Icons.school,
  'Bills': Icons.receipt_long,
  'Health': Icons.favorite,
  'Entertainment': Icons.movie,
  'Salary': Icons.payments,
  'Other': Icons.category,
};

const months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(DateTime d) => '${d.day} ${months[d.month - 1]} ${d.year}';

/// Formats 12500 as "Rs. 12,500".
String money(num value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  final paisa = parts[1] == '00' ? '' : '.${parts[1]}';
  return '${value < 0 ? '-' : ''}Rs. $whole$paisa';
}

class AmountCard extends StatelessWidget {
  const AmountCard(this.label, this.amount, this.color, {super.key});
  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(money(amount),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
          ]),
        ),
      );
}

class TxnTile extends StatelessWidget {
  const TxnTile(this.txn, {super.key, required this.onTap});
  final Txn txn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = txn.isIncome ? const Color(0xFF0B7A4B) : Colors.red.shade700;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(categoryIcons[txn.category], color: color),
        ),
        title: Text(txn.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${txn.category}, ${formatDate(txn.date)}'),
        trailing: Text('${txn.isIncome ? '+' : '-'} ${money(txn.amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
