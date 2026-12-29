import 'dart:math';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/txn.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(
      {super.key,
      required this.user,
      required this.isEmpty,
      required this.onChanged});
  final User user;
  final bool isEmpty;
  final Future<void> Function() onChanged;

  /// Adds example records, useful for screenshots.
  Future<void> _addSamples() async {
    const samples = [
      ('Monthly salary', 65000.0, 'Salary', 'income', 0, 1),
      ('Grocery shopping', 8500.0, 'Food', 'expense', 0, 2),
      ('Electricity bill', 6200.0, 'Bills', 'expense', 0, 3),
      ('University fee', 15000.0, 'Education', 'expense', 0, 4),
      ('Bus fare', 1200.0, 'Transport', 'expense', 0, 5),
      ('Medicines', 1850.0, 'Health', 'expense', 1, 12),
      ('Cinema tickets', 1600.0, 'Entertainment', 'expense', 1, 20),
    ];
    final now = DateTime.now();
    for (final (title, amount, category, type, monthsAgo, day) in samples) {
      await DbHelper.instance.saveTxn(Txn(
        userId: user.id,
        title: title,
        amount: amount,
        category: category,
        type: type,
        // Never date a sample in the future.
        date: DateTime(now.year, now.month - monthsAgo,
            monthsAgo == 0 ? min(day, now.day) : day),
      ));
    }
    await onChanged();
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title,
            [String? subtitle, VoidCallback? onTap]) =>
        Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            subtitle: subtitle == null ? null : Text(subtitle),
            onTap: onTap,
          ),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      item(Icons.person, user.name, user.email),
      item(Icons.currency_exchange, 'Currency', 'Pakistani Rupee (PKR, Rs.)'),
      if (isEmpty)
        item(Icons.playlist_add, 'Load sample data', null, _addSamples),
      item(Icons.info_outline, 'App information', 'Version 1.0.0', () {
        showAboutDialog(
          context: context,
          applicationName: 'Expense Tracker',
          applicationVersion: '1.0.0',
          children: const [
            Text('Mobile Application Development project\n'
                'Syed Mohsin Ali, Roll No. 2302\nBSIT 7th Semester'),
          ],
        );
      }),
      item(Icons.logout, 'Log out', null, () => _logout(context)),
    ]);
  }
}
