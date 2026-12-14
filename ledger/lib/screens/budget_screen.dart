import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../services/formatters.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final nameCtrl = TextEditingController();
  final amountCtrl = TextEditingController();

  @override
  void dispose() {
    nameCtrl.dispose();
    amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = LedgerStore.instance;
    final remaining = store.remaining;
    final over = remaining < 0;
    final hint = over
        ? 'You\'re ${formatInr(remaining.abs())} over income — trim variable spend or revisit fixed costs.'
        : 'You can aim to save about ${formatInr(remaining)} this month.';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        FadeSlideIn(
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This month',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Salary − fixed − variable → room to save',
                  style: TextStyle(color: LedgerColors.muted),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  children: [
                    _Stat('Income', formatInr(store.income)),
                    _Stat('Fixed', formatInr(store.fixedTotal)),
                    _Stat('Variable', formatInr(store.monthVariable)),
                    _Stat(
                      over ? 'Over budget' : 'To save',
                      formatInr(remaining.abs()),
                      tone: over ? _StatTone.warn : _StatTone.good,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ProgressTrack(
                  value: store.spentRatio,
                  over: store.spentRatio > 1,
                ),
                const SizedBox(height: 12),
                Text(
                  hint,
                  style: const TextStyle(color: LedgerColors.muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fixed monthly',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (store.fixed.isEmpty)
                const Text(
                  'No fixed costs yet.',
                  style: TextStyle(color: LedgerColors.muted),
                )
              else
                ...store.fixed.map(
                  (f) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(f.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatInr(f.amount),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextButton(
                          onPressed: () async {
                            await store.deleteFixed(f.id);
                            setState(() {});
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: LedgerColors.danger,
                          ),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'PG rent',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: '₹'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  final amount = double.tryParse(amountCtrl.text);
                  if (nameCtrl.text.trim().isEmpty ||
                      amount == null ||
                      amount <= 0) {
                    return;
                  }
                  await store.addFixed(nameCtrl.text.trim(), amount);
                  nameCtrl.clear();
                  amountCtrl.clear();
                  setState(() {});
                },
                child: const Text('Add fixed cost'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _StatTone { normal, good, warn }

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.tone = _StatTone.normal});

  final String label;
  final String value;
  final _StatTone tone;

  @override
  Widget build(BuildContext context) {
    final Color border;
    final Color bg;
    switch (tone) {
      case _StatTone.good:
        border = LedgerColors.mint.withValues(alpha: 0.35);
        bg = LedgerColors.mint.withValues(alpha: 0.14);
      case _StatTone.warn:
        border = LedgerColors.danger.withValues(alpha: 0.35);
        bg = LedgerColors.danger.withValues(alpha: 0.12);
      case _StatTone.normal:
        border = LedgerColors.line;
        bg = Colors.black.withValues(alpha: 0.22);
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(color: LedgerColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
