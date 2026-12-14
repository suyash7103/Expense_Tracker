import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../models/models.dart';
import '../services/formatters.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  void _openEditor({Expense? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LedgerColors.elevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
          ),
          child: ExpenseForm(
            initial: existing,
            onSaved: () {
              Navigator.pop(ctx);
              setState(() {});
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = LedgerStore.instance;
    final items = store.expenses;

    final list = Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Expenses',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _openEditor(),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
                style: FilledButton.styleFrom(
                  backgroundColor: LedgerColors.amber.withValues(alpha: 0.18),
                  foregroundColor: LedgerColors.amber,
                  minimumSize: const Size(48, 44),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No expenses yet. Add one or import a statement.',
                style: TextStyle(color: LedgerColors.muted),
              ),
            )
          else
            ...items.map((e) => _ExpenseTile(
                  expense: e,
                  onEdit: () => _openEditor(existing: e),
                  onDelete: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete expense?'),
                        content: Text(e.note),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await store.deleteExpense(e.id);
                      setState(() {});
                    }
                  },
                )),
        ],
      ),
    );

    if (widget.embedded) return list;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [FadeSlideIn(child: list)],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.note,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    formatDateIn(expense.date),
                    expense.category.label,
                    if (expense.source != null) expense.source!,
                  ].join(' · '),
                  style: const TextStyle(
                    color: LedgerColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatInr(expense.amount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(onPressed: onEdit, child: const Text('Edit')),
                  TextButton(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: LedgerColors.danger,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key, this.initial, required this.onSaved});

  final Expense? initial;
  final VoidCallback onSaved;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  late final amountCtrl =
      TextEditingController(text: widget.initial?.amount.toString() ?? '');
  late final noteCtrl =
      TextEditingController(text: widget.initial?.note ?? '');
  late final sourceCtrl =
      TextEditingController(text: widget.initial?.source ?? '');
  late DateTime date = widget.initial?.date ?? DateTime.now();
  late ExpenseCategory category =
      widget.initial?.category ?? ExpenseCategory.food;
  bool busy = false;

  @override
  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
    sourceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(amountCtrl.text);
    if (amount == null || amount <= 0) return;
    setState(() => busy = true);
    try {
      final store = LedgerStore.instance;
      if (widget.initial != null) {
        final e = widget.initial!;
        e.amount = amount;
        e.category = category;
        e.note = noteCtrl.text.trim().isEmpty
            ? category.label
            : noteCtrl.text.trim();
        e.date = date;
        e.source =
            sourceCtrl.text.trim().isEmpty ? null : sourceCtrl.text.trim();
        await store.updateExpense(e);
      } else {
        await store.addExpense(
          Expense(
            amount: amount,
            category: category,
            note: noteCtrl.text.trim().isEmpty
                ? category.label
                : noteCtrl.text.trim(),
            date: date,
            source: sourceCtrl.text.trim().isEmpty
                ? null
                : sourceCtrl.text.trim(),
          ),
        );
      }
      widget.onSaved();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.initial == null ? 'Add expense' : 'Edit expense',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: amountCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount (₹)'),
            autofocus: widget.initial == null,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date'),
            subtitle: Text(formatDateIn(date)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2018),
                lastDate: DateTime.now().add(const Duration(days: 1)),
              );
              if (picked != null) setState(() => date = picked);
            },
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<ExpenseCategory>(
            // ignore: deprecated_member_use
            value: category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: ExpenseCategory.values
                .map(
                  (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => category = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteCtrl,
            decoration: const InputDecoration(labelText: 'Note'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: sourceCtrl,
            decoration: const InputDecoration(
              labelText: 'Source (optional)',
              hintText: 'UPI, card, cash…',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : _save,
            child: Text(busy
                ? 'Saving…'
                : widget.initial == null
                    ? 'Add expense'
                    : 'Update'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
