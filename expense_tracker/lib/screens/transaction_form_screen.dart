import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/txn.dart';
import '../widgets/widgets.dart';

/// Add a new transaction, or edit/delete an existing one.
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key, required this.userId, this.txn});
  final int userId;
  final Txn? txn;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.txn?.title);
  late final _amount = TextEditingController(text: _amountText());
  late final _note = TextEditingController(text: widget.txn?.description);
  late String _type = widget.txn?.type ?? 'expense';
  late String _category = widget.txn?.category ?? 'Food';
  late DateTime _date = widget.txn?.date ?? DateTime.now();
  bool _busy = false;

  String? _amountText() {
    final a = widget.txn?.amount;
    if (a == null) return null;
    return a.toStringAsFixed(a == a.truncateToDouble() ? 0 : 2);
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Runs a database action, then closes the screen.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Please try again.')));
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    _run(() => DbHelper.instance.saveTxn(Txn(
          id: widget.txn?.id,
          userId: widget.userId,
          title: _title.text.trim(),
          amount: double.parse(_amount.text.trim()),
          category: _category,
          type: _type,
          date: _date,
          description: _note.text.trim(),
        )));
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) {
      await _run(() =>
          DbHelper.instance.deleteTxn(widget.txn!.id!, widget.userId));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));
    if (picked != null && mounted) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final editing = widget.txn != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit transaction' : 'Add transaction'),
        actions: [
          if (editing)
            IconButton(
                tooltip: 'Delete',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'expense', label: Text('Expense')),
                    ButtonSegment(value: 'income', label: Text('Income')),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
                gap,
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => v!.trim().isEmpty ? 'Enter a title' : null,
                ),
                gap,
                TextFormField(
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Amount', prefixText: 'Rs. '),
                  validator: (v) {
                    final n = double.tryParse(v!.trim());
                    return n == null || !n.isFinite || n <= 0
                        ? 'Enter an amount above 0, without commas'
                        : null;
                  },
                ),
                gap,
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => _category = v!,
                ),
                gap,
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                        labelText: 'Date',
                        suffixIcon: Icon(Icons.calendar_today)),
                    child: Text(formatDate(_date)),
                  ),
                ),
                gap,
                TextFormField(
                  controller: _note,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Description (optional)'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(editing ? 'Save changes' : 'Add')),
                ),
              ]),
        ),
      ),
    );
  }
}
