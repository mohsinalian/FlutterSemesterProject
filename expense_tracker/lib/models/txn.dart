const categories = [
  'Food', 'Transport', 'Shopping', 'Education', 'Bills',
  'Health', 'Entertainment', 'Salary', 'Other',
];

/// One income or expense record (a row of the transactions table).
class Txn {
  const Txn({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.description = '',
  });

  final int? id;
  final int userId;
  final String title, category, type, description;
  final double amount;
  final DateTime date;

  bool get isIncome => type == 'income';

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'amount': amount,
        'category': category,
        'type': type,
        'date': date.toIso8601String().substring(0, 10), // yyyy-MM-dd
        'description': description,
      };

  factory Txn.fromMap(Map<String, Object?> map) => Txn(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        type: map['type'] as String,
        date: DateTime.parse(map['date'] as String),
        description: map['description'] as String? ?? '',
      );
}

/// Adds up the income or the expenses in a list.
double total(Iterable<Txn> list, {required bool income}) => list
    .where((t) => t.isIncome == income)
    .fold(0.0, (sum, t) => sum + t.amount);
