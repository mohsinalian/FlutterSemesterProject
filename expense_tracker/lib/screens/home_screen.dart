import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/txn.dart';
import '../services/auth_service.dart';
import '../widgets/widgets.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'transaction_form_screen.dart';

/// Holds the bottom navigation bar and the dashboard.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});
  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  List<Txn> _all = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await DbHelper.instance.getTxns(widget.user.id);
      if (mounted) setState(() => _all = list);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not load transactions. Reopen the app.')));
      }
    }
  }

  Future<void> _openForm([Txn? txn]) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) =>
            TransactionFormScreen(userId: widget.user.id, txn: txn)));
    if (changed == true) await _load();
  }

  Widget _dashboard() {
    final now = DateTime.now();
    final month = _all.where(
        (t) => t.date.year == now.year && t.date.month == now.month);
    final income = total(_all, income: true);
    final expense = total(_all, income: false);
    final green = Theme.of(context).colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      children: [
        Text('Assalam-o-Alaikum, ${widget.user.name}'),
        const SizedBox(height: 10),
        Card(
          color: green,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total balance',
                  style: TextStyle(color: Colors.white70)),
              FittedBox(
                child: Text(money(income - expense),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 10),
              Text(
                  '${months[now.month - 1]} ${now.year}: '
                  '${money(total(month, income: true))} in, '
                  '${money(total(month, income: false))} out',
                  style: const TextStyle(color: Colors.white)),
            ]),
          ),
        ),
        Row(children: [
          Expanded(child: AmountCard('Total income', income, green)),
          const SizedBox(width: 10),
          Expanded(
              child: AmountCard(
                  'Total expenses', expense, Colors.red.shade700)),
        ]),
        const SizedBox(height: 10),
        Text('Recent transactions',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        if (_all.isEmpty)
          const Text('No transactions yet. Tap Add to record your first one.'),
        for (final t in _all.take(5)) TxnTile(t, onTap: () => _openForm(t)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Dashboard', 'History', 'Statistics', 'Settings'];
    final pages = [
      _dashboard,
      () => HistoryScreen(userId: widget.user.id, onOpen: _openForm),
      () => StatisticsScreen(txns: _all),
      () => SettingsScreen(
          user: widget.user, isEmpty: _all.isEmpty, onChanged: _load),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_tab])),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]()),
      ),
      floatingActionButton: _tab < 2
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              icon: const Icon(Icons.add),
              label: const Text('Add'))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
