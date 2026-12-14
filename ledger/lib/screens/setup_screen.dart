import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int step = 0;
  final salaryCtrl = TextEditingController();
  final extraCtrl = TextEditingController();
  final fixed = <_FixedDraft>[
    _FixedDraft('PG / Rent'),
    _FixedDraft('Personal allowance'),
    _FixedDraft('SIPs / Investments'),
  ];
  bool saving = false;

  @override
  void dispose() {
    salaryCtrl.dispose();
    extraCtrl.dispose();
    for (final f in fixed) {
      f.nameCtrl.dispose();
      f.amountCtrl.dispose();
    }
    super.dispose();
  }

  Future<void> _finish() async {
    setState(() => saving = true);
    try {
      final items = fixed
          .where((f) =>
              f.nameCtrl.text.trim().isNotEmpty &&
              (double.tryParse(f.amountCtrl.text) ?? 0) > 0)
          .map(
            (f) => FixedExpense(
              name: f.nameCtrl.text.trim(),
              amount: double.parse(f.amountCtrl.text),
            ),
          )
          .toList();
      await LedgerStore.instance.completeSetup(
        salary: double.tryParse(salaryCtrl.text) ?? 0,
        extra: double.tryParse(extraCtrl.text) ?? 0,
        fixedItems: items,
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Your money, on this device only.',
      'What comes in each month?',
      'Fixed costs that always hit.',
    ];
    final subs = [
      'Track spends, imports, and savings offline. No accounts. No sync. Data stays on your phone.',
      'INR by default. You can tweak this later in Settings.',
      'PG rent, allowance, EMIs — anything that repeats every month.',
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: IgnorePointer(
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        LedgerColors.amber.withValues(alpha: 0.22),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: FadeSlideIn(
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BrandMark(size: 36),
                          const SizedBox(height: 14),
                          Text(
                            titles[step],
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subs[step],
                            style: const TextStyle(
                              color: LedgerColors.muted,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (step == 0)
                            FilledButton(
                              onPressed: () => setState(() => step = 1),
                              child: const Text('Start setup'),
                            ),
                          if (step == 1) ...[
                            TextField(
                              controller: salaryCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Monthly salary',
                                hintText: '75000',
                              ),
                              autofocus: true,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: extraCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Extra income (optional)',
                                hintText: '0',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: () => setState(() => step = 0),
                                  child: const Text('Back'),
                                ),
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: () => setState(() => step = 2),
                                  child: const Text('Continue'),
                                ),
                              ],
                            ),
                          ],
                          if (step == 2) ...[
                            ...fixed.map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        controller: f.nameCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Name',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 2,
                                      child: TextField(
                                        controller: f.amountCtrl,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: '₹',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(
                                  () => fixed.add(_FixedDraft(''))),
                              child: const Text('+ Add another'),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: () => setState(() => step = 1),
                                  child: const Text('Back'),
                                ),
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: saving ? null : _finish,
                                  child: Text(saving ? 'Saving…' : 'Open Ledger'),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final active = i == step;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 10 : 8,
                                height: active ? 10 : 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: active
                                      ? LedgerColors.amber
                                      : Colors.white24,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FixedDraft {
  _FixedDraft(String name)
      : nameCtrl = TextEditingController(text: name),
        amountCtrl = TextEditingController();

  final TextEditingController nameCtrl;
  final TextEditingController amountCtrl;
}
