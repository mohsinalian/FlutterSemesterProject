import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/txn.dart';
import '../widgets/widgets.dart';

/// All transactions, with search by title and two filters.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.userId, required this.onOpen});
  final int userId;
  final void Function(Txn) onOpen;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _search = '', _type = '', _category = '';

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            decoration: const InputDecoration(
                hintText: 'Search by title', prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: '', label: Text('All')),
              ButtonSegment(value: 'income', label: Text('Income')),
              ButtonSegment(value: 'expense', label: Text('Expense')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              const DropdownMenuItem(value: '', child: Text('All categories')),
              for (final c in categories)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _category = v!),
          ),
        ]),
      ),
      Expanded(
        child: FutureBuilder<List<Txn>>(
          future: DbHelper.instance.getTxns(widget.userId,
              search: _search, type: _type, category: _category),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load transactions.'));
            }
            final list = snapshot.data;
            if (list == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (list.isEmpty) {
              return const Center(child: Text('No matching transactions.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: list.length,
              itemBuilder: (context, i) =>
                  TxnTile(list[i], onTap: () => widget.onOpen(list[i])),
            );
          },
        ),
      ),
    ]);
  }
}
