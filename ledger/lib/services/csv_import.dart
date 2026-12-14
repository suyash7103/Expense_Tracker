import '../models/models.dart';
import 'formatters.dart';

class ImportCandidate {
  ImportCandidate({
    required this.amount,
    required this.date,
    required this.note,
    required this.source,
    required this.category,
    this.selected = true,
  });

  double amount;
  DateTime date;
  String note;
  String source;
  ExpenseCategory category;
  bool selected;
}

const importHelpBody =
    'Ledger cannot open Paytm, GPay, Slice, or bank apps directly — those apps '
    'do not offer a public local API, and this app will not fake a login.\n\n'
    'Export a CSV or statement from your payment app or bank, then pick that '
    'file with the system file picker (Files / Downloads / Share → Save to Files). '
    'Everything stays on your device.';

const importTips = [
  'Paytm / PhonePe / GPay: look for “Download statement” or “Export transactions” (CSV/Excel).',
  'Slice / banks: download account statement CSV for the period you need.',
  'Paste works for one expense per line (amount + optional date + note) or tab-separated rows.',
  'Review every row before saving — imports are never auto-committed.',
];

class CsvImport {
  static List<ImportCandidate> parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return [];

    if (!trimmed.contains(',') && !trimmed.contains('\t')) {
      return _parseFreeform(trimmed);
    }

    final List<List<String>> rows;
    if (trimmed.contains('\t')) {
      rows = trimmed
          .split(RegExp(r'\r?\n'))
          .where((l) => l.trim().isNotEmpty)
          .map((l) => l.split('\t').map((c) => c.trim()).toList())
          .toList();
    } else {
      rows = _parseCsv(trimmed);
    }

    if (rows.length < 2) return _parseFreeform(trimmed);

    final headers = rows.first;
    final cols = _mapColumns(headers);
    if (cols.date == null || (cols.amount == null && cols.debit == null)) {
      return _parseFreeform(trimmed);
    }

    final source = _detectSource(
      headers,
      rows.take(5).expand((e) => e).join(' '),
    );
    final out = <ImportCandidate>[];

    for (final row in rows.skip(1)) {
      if (row.every((c) => c.trim().isEmpty)) continue;
      final dateRaw = cols.date! < row.length ? row[cols.date!] : '';
      final date = parseFlexibleDate(dateRaw);
      if (date == null) continue;

      double? amount;
      if (cols.debit != null && cols.debit! < row.length) {
        amount = _parseAmount(row[cols.debit!]);
      }
      if ((amount == null || amount == 0) &&
          cols.amount != null &&
          cols.amount! < row.length) {
        amount = _parseAmount(row[cols.amount!]);
      }
      if (amount == null || amount <= 0) continue;
      if (!_isDebit(row, cols)) continue;

      final note = (cols.note != null && cols.note! < row.length)
          ? row[cols.note!]
          : 'Imported expense';
      final cleanNote =
          note.trim().isEmpty ? 'Imported expense' : note.trim();

      out.add(
        ImportCandidate(
          amount: amount,
          date: date,
          note: cleanNote.length > 200
              ? cleanNote.substring(0, 200)
              : cleanNote,
          source: source,
          category: guessCategory(cleanNote),
        ),
      );
    }
    return out;
  }

  static List<List<String>> _parseCsv(String text) {
    return text
        .replaceAll('\uFEFF', '')
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map(_parseCsvLine)
        .toList();
  }

  static List<String> _parseCsvLine(String line) {
    final result = <String>[];
    var current = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString().trim());
        current = StringBuffer();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString().trim());
    return result;
  }

  static String _normalize(String h) =>
      h.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static _ColMap _mapColumns(List<String> headers) {
    final norms = headers.map(_normalize).toList();
    int? find(List<String> keys) {
      for (final k in keys) {
        final i = norms.indexWhere((h) => h == k || h.contains(k));
        if (i >= 0) return i;
      }
      return null;
    }

    return _ColMap(
      date: find(
          ['date', 'transactiondate', 'txndate', 'valuedate', 'datetime', 'time']),
      amount: find([
        'amount',
        'txnamount',
        'transactionamount',
        'paidamount',
        'debitamount',
      ]),
      debit: find(['debit', 'withdrawal', 'dr']),
      credit: find(['credit', 'deposit', 'cr']),
      note: find([
        'narration',
        'description',
        'particulars',
        'remarks',
        'note',
        'details',
        'merchant',
        'payee',
        'name',
        'comment',
      ]),
      type: find(
          ['type', 'drcr', 'transactiontype', 'creditdebit', 'status']),
    );
  }

  static double? _parseAmount(String raw) {
    if (raw.trim().isEmpty) return null;
    var s = raw
        .replaceAll('₹', '')
        .replaceAll(RegExp(r'rs\.?', caseSensitive: false), '')
        .replaceAll(',', '')
        .replaceAll(' ', '');
    final paren = RegExp(r'^\((.+)\)$').firstMatch(s);
    if (paren != null) s = paren.group(1)!;
    final n = double.tryParse(s);
    if (n == null || n == 0 || !n.isFinite) return null;
    return n.abs();
  }

  static DateTime? parseFlexibleDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
    if (iso != null) {
      return DateTime(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    final dmy = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})').firstMatch(s);
    if (dmy != null) {
      var y = int.parse(dmy.group(3)!);
      if (y < 100) y += 2000;
      return DateTime(y, int.parse(dmy.group(2)!), int.parse(dmy.group(1)!));
    }

    final months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };
    final named =
        RegExp(r'^(\d{1,2})[\s\-]+([A-Za-z]{3,9})[\s\-]+(\d{2,4})').firstMatch(s);
    if (named != null) {
      final mo = months[named.group(2)!.toLowerCase()];
      if (mo != null) {
        var y = int.parse(named.group(3)!);
        if (y < 100) y += 2000;
        return DateTime(y, mo, int.parse(named.group(1)!));
      }
    }
    return null;
  }

  static bool _isDebit(List<String> row, _ColMap cols) {
    if (cols.debit != null && cols.debit! < row.length) {
      final d = _parseAmount(row[cols.debit!]);
      if (d != null && d > 0) return true;
      if (cols.credit != null && cols.credit! < row.length) {
        final c = _parseAmount(row[cols.credit!]);
        if (c != null && c > 0) return false;
      }
    }
    if (cols.type != null && cols.type! < row.length) {
      final t = row[cols.type!].toLowerCase();
      if (t.contains('credit') ||
          t == 'cr' ||
          t.contains('received') ||
          t.contains('refund')) {
        return false;
      }
      if (t.contains('debit') ||
          t == 'dr' ||
          t.contains('paid') ||
          t.contains('sent')) {
        return true;
      }
    }
    return true;
  }

  static String _detectSource(List<String> headers, String sample) {
    final blob = '${headers.join(' ')} $sample'.toLowerCase();
    if (blob.contains('paytm')) return 'Paytm';
    if (blob.contains('google pay') || blob.contains('gpay')) return 'GPay';
    if (blob.contains('slice')) return 'Slice';
    if (blob.contains('phonepe')) return 'PhonePe';
    if (blob.contains('upi')) return 'UPI';
    if (blob.contains('debit') || blob.contains('narration')) return 'Bank';
    return 'Import';
  }

  static ExpenseCategory guessCategory(String note) {
    final n = note.toLowerCase();
    if (RegExp(
            r'swiggy|zomato|restaurant|cafe|food|dominos|blinkit|zepto|instamart')
        .hasMatch(n)) {
      return ExpenseCategory.food;
    }
    if (RegExp(r'uber|ola|rapido|metro|petrol|fuel|irctc|redbus|fastag')
        .hasMatch(n)) {
      return ExpenseCategory.transport;
    }
    if (RegExp(r'amazon|flipkart|myntra|ajio|meesho|nykaa').hasMatch(n)) {
      return ExpenseCategory.shopping;
    }
    if (RegExp(
            r'electricity|airtel|jio|vodafone|broadband|wifi|rent|pg |emi|insurance|gas')
        .hasMatch(n)) {
      return ExpenseCategory.bills;
    }
    if (RegExp(r'netflix|spotify|prime|hotstar|bookmyshow|pvr').hasMatch(n)) {
      return ExpenseCategory.entertainment;
    }
    if (RegExp(r'pharmacy|apollo|1mg|hospital|clinic|doctor').hasMatch(n)) {
      return ExpenseCategory.health;
    }
    if (RegExp(r'upi|paytm|gpay|phonepe|bhim').hasMatch(n)) {
      return ExpenseCategory.upi;
    }
    return ExpenseCategory.other;
  }

  static List<ImportCandidate> _parseFreeform(String text) {
    final out = <ImportCandidate>[];
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final l = line.trim();
      if (l.isEmpty || l.toLowerCase().startsWith('date')) continue;

      // Strip dates first so day/month numbers are not mistaken for amounts.
      DateTime? date;
      var withoutDate = l;
      for (final pattern in [
        RegExp(r'\b(\d{4}-\d{2}-\d{2})\b'),
        RegExp(r'\b(\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4})\b'),
        RegExp(r'\b(\d{1,2}\s+[A-Za-z]{3,9}\s+\d{2,4})\b'),
      ]) {
        final m = pattern.firstMatch(withoutDate);
        if (m != null) {
          date = parseFlexibleDate(m.group(1)!);
          if (date != null) {
            withoutDate = withoutDate.replaceFirst(m.group(0)!, ' ');
            break;
          }
        }
      }
      date ??= dateOnly(DateTime.now());

      // Prefer ₹ / Rs amounts; otherwise take the last number on the line.
      final currency = RegExp(
        r'(?:₹|rs\.?\s*)(-?[\d,]+\.?\d*)',
        caseSensitive: false,
      ).firstMatch(withoutDate);
      final allNums = RegExp(r'-?[\d,]+\.?\d*').allMatches(withoutDate).toList();
      final amountMatch = currency ?? (allNums.isEmpty ? null : allNums.last);
      if (amountMatch == null) continue;
      final amount = _parseAmount(amountMatch.group(0)!);
      if (amount == null) continue;

      var note = withoutDate.replaceFirst(amountMatch.group(0)!, '');
      note = note.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (note.isEmpty) note = 'Pasted expense';

      out.add(
        ImportCandidate(
          amount: amount,
          date: date,
          note: note.length > 200 ? note.substring(0, 200) : note,
          source: 'Paste',
          category: guessCategory(note),
        ),
      );
    }
    return out;
  }
}

class _ColMap {
  _ColMap({
    this.date,
    this.amount,
    this.debit,
    this.credit,
    this.note,
    this.type,
  });

  final int? date;
  final int? amount;
  final int? debit;
  final int? credit;
  final int? note;
  final int? type;
}
