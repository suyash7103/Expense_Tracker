import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        FadeSlideIn(
          child: Panel(
            glow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(
                  'This month',
                  subtitle: 'Salary − fixed − variable → room to save',
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.65,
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
                const SizedBox(height: 14),
                ProgressTrack(
                  value: store.spentRatio,
                  over: store.spentRatio > 1,
                ),
                const SizedBox(height: 12),
                Text(
                  hint,
                  style: GoogleFonts.manrope(
                    color: LedgerColors.muted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 90),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(
                  'Fixed monthly',
                  subtitle: 'Rent, SIPs, and other recurring hits',
                ),
                const SizedBox(height: 10),
                if (store.fixed.isEmpty)
                  Text(
                    'No fixed costs yet.',
                    style: GoogleFonts.manrope(color: LedgerColors.muted),
                  )
                else
                  ...store.fixed.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              f.name,
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            formatInr(f.amount),
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                            ),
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
                const SizedBox(height: 10),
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
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: '₹'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
    final List<Color> bg;
    switch (tone) {
      case _StatTone.good:
        border = LedgerColors.mint.withValues(alpha: 0.35);
        bg = [
          LedgerColors.mint.withValues(alpha: 0.16),
          LedgerColors.mint.withValues(alpha: 0.06),
        ];
      case _StatTone.warn:
        border = LedgerColors.danger.withValues(alpha: 0.35);
        bg = [
          LedgerColors.danger.withValues(alpha: 0.14),
          LedgerColors.danger.withValues(alpha: 0.05),
        ];
      case _StatTone.normal:
        border = LedgerColors.line;
        bg = [
          LedgerColors.voidBlack.withValues(alpha: 0.4),
          LedgerColors.elevated.withValues(alpha: 0.4),
        ];
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bg,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              color: LedgerColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
