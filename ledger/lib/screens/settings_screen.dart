import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final salaryCtrl = TextEditingController(
    text: _num(LedgerStore.instance.settings.monthlySalary),
  );
  late final extraCtrl = TextEditingController(
    text: _num(LedgerStore.instance.settings.extraIncome),
  );
  bool saved = false;

  String _num(double v) => v == 0 ? '' : (v == v.roundToDouble() ? '${v.toInt()}' : '$v');

  @override
  void dispose() {
    salaryCtrl.dispose();
    extraCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await LedgerStore.instance.updateSettings(
      monthlySalary: double.tryParse(salaryCtrl.text) ?? 0,
      extraIncome: double.tryParse(extraCtrl.text) ?? 0,
    );
    setState(() => saved = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => saved = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        FadeSlideIn(
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Income',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Currency is INR (₹). Dates use India-friendly formatting.',
                  style: TextStyle(color: LedgerColors.muted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: salaryCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Monthly salary'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: extraCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Extra income'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _save,
                  child: Text(saved ? 'Saved' : 'Save income'),
                ),
                const SizedBox(height: 24),
                const Divider(color: LedgerColors.line),
                const SizedBox(height: 12),
                const Text(
                  'Privacy',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ledger stores everything locally on this device (Hive). '
                  'There is no account and no server sync. Uninstalling the app '
                  'or clearing app data removes your ledger.',
                  style: TextStyle(color: LedgerColors.muted, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
