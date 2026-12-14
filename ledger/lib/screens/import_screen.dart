import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/ledger_store.dart';
import '../models/models.dart';
import '../services/csv_import.dart';
import '../services/formatters.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final pasteCtrl = TextEditingController();
  List<ImportCandidate> candidates = [];
  String? error;
  String? status;
  bool busy = false;

  @override
  void dispose() {
    pasteCtrl.dispose();
    super.dispose();
  }

  void _loadText(String text, String label) {
    setState(() {
      error = null;
      status = null;
      final rows = CsvImport.parse(text);
      if (rows.isEmpty) {
        candidates = [];
        error =
            'No debit/spend rows found in “$label”. Check it’s a CSV/statement export, not a screenshot.';
      } else {
        candidates = rows;
        status =
            'Parsed ${rows.length} row${rows.length == 1 ? '' : 's'} from $label. Review before saving.';
      }
    });
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt', 'tsv'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    try {
      final bytes = await file.readAsBytes();
      final text = utf8.decode(bytes, allowMalformed: true);
      _loadText(text, file.name);
    } catch (_) {
      setState(() => error = 'Could not read that file.');
    }
  }

  Future<void> _commit() async {
    final selected = candidates.where((c) => c.selected).toList();
    if (selected.isEmpty) return;
    setState(() => busy = true);
    try {
      final n = await LedgerStore.instance.importExpenses(
        selected
            .map(
              (c) => Expense(
                amount: c.amount,
                category: c.category,
                note: c.note,
                date: c.date,
                source: c.source,
              ),
            )
            .toList(),
      );
      setState(() {
        candidates = [];
        pasteCtrl.clear();
        status = 'Saved $n expense${n == 1 ? '' : 's'} locally.';
      });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = candidates.where((c) => c.selected).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        FadeSlideIn(
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Import from export files',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  importHelpBody,
                  style: TextStyle(color: LedgerColors.muted, height: 1.4),
                ),
                const SizedBox(height: 12),
                ...importTips.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 7),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: LedgerColors.amber,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t,
                            style: const TextStyle(
                              color: LedgerColors.muted,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _pickFile,
                  child: const Text('Choose export file'),
                ),
                const SizedBox(height: 6),
                const Text(
                  'On iPhone: Files / Downloads, or Share → Save to Files, then pick the CSV here. On Android: Downloads or any folder.',
                  style: TextStyle(color: LedgerColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: pasteCtrl,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Or paste rows',
                    alignLabelWithHint: true,
                    hintText: '14/12/2025 Swiggy 420\n15/12/2025 Uber 180',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    if (pasteCtrl.text.trim().isEmpty) return;
                    _loadText(pasteCtrl.text, 'clipboard / paste');
                  },
                  child: const Text('Parse pasted text'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  _Banner(error!, isError: true),
                ],
                if (status != null) ...[
                  const SizedBox(height: 12),
                  _Banner(status!, isError: false),
                ],
              ],
            ),
          ),
        ),
        if (candidates.isNotEmpty) ...[
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Review before save',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final allOn =
                            candidates.every((c) => c.selected);
                        setState(() {
                          for (final c in candidates) {
                            c.selected = !allOn;
                          }
                        });
                      },
                      child: const Text('Toggle all'),
                    ),
                  ],
                ),
                ...candidates.map((c) {
                  return Opacity(
                    opacity: c.selected ? 1 : 0.45,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Checkbox(
                              value: c.selected,
                              onChanged: (v) => setState(
                                  () => c.selected = v ?? false),
                              activeColor: LedgerColors.amber,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      formatInr(c.amount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      formatDateIn(c.date),
                                      style: const TextStyle(
                                        color: LedgerColors.muted,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(c.note),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<ExpenseCategory>(
                                  // ignore: deprecated_member_use
                                  value: c.category,
                                  decoration: const InputDecoration(
                                    labelText: 'Category',
                                    isDense: true,
                                  ),
                                  items: ExpenseCategory.values
                                      .map(
                                        (cat) => DropdownMenuItem(
                                          value: cat,
                                          child: Text(cat.label),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => c.category = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: 6),
                                Chip(
                                  label: Text(c.source),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.06),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: busy || selectedCount == 0 ? null : _commit,
                  child: Text(
                    busy
                        ? 'Saving…'
                        : 'Save $selectedCount selected',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text, {required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError
            ? LedgerColors.danger.withValues(alpha: 0.12)
            : LedgerColors.mint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError
              ? LedgerColors.danger.withValues(alpha: 0.35)
              : LedgerColors.mint.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isError ? const Color(0xFFFFC4C7) : const Color(0xFFB8F5E0),
        ),
      ),
    );
  }
}
