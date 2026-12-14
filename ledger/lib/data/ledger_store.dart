import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/models.dart';
import '../services/formatters.dart';

class LedgerStore extends ChangeNotifier {
  LedgerStore._();
  static final LedgerStore instance = LedgerStore._();

  static const expensesBox = 'expenses';
  static const fixedBox = 'fixed';
  static const settingsBox = 'settings';

  late Box<Expense> _expenses;
  late Box<FixedExpense> _fixed;
  late Box<AppSettings> _settings;

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(FixedExpenseAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }

    _expenses = await Hive.openBox<Expense>(expensesBox);
    _fixed = await Hive.openBox<FixedExpense>(fixedBox);
    _settings = await Hive.openBox<AppSettings>(settingsBox);

    if (_settings.isEmpty) {
      await _settings.put('settings', AppSettings());
    }
  }

  AppSettings get settings => _settings.get('settings') ?? AppSettings();

  List<Expense> get expenses {
    final list = _expenses.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<FixedExpense> get fixed => _fixed.values.toList();

  bool get setupComplete => settings.setupComplete;

  double get fixedTotal =>
      fixed.fold<double>(0, (sum, f) => sum + f.amount);

  double get monthVariable => expenses
      .where((e) => isSameMonth(e.date, DateTime.now()))
      .fold<double>(0, (sum, e) => sum + e.amount);

  double get income => settings.totalIncome;

  double get remaining => income - fixedTotal - monthVariable;

  double get spentRatio =>
      income <= 0 ? 0 : ((fixedTotal + monthVariable) / income).clamp(0, 2);

  Future<void> updateSettings({
    double? monthlySalary,
    double? extraIncome,
    bool? setupComplete,
  }) async {
    final s = settings;
    if (monthlySalary != null) s.monthlySalary = monthlySalary;
    if (extraIncome != null) s.extraIncome = extraIncome;
    if (setupComplete != null) s.setupComplete = setupComplete;
    await _settings.put('settings', s);
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await _expenses.put(expense.id, expense);
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    expense.updatedAt = DateTime.now();
    await expense.save();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _expenses.delete(id);
    notifyListeners();
  }

  Future<int> importExpenses(List<Expense> items) async {
    for (final e in items) {
      await _expenses.put(e.id, e);
    }
    notifyListeners();
    return items.length;
  }

  Future<void> addFixed(String name, double amount) async {
    final item = FixedExpense(name: name, amount: amount);
    await _fixed.put(item.id, item);
    notifyListeners();
  }

  Future<void> deleteFixed(String id) async {
    await _fixed.delete(id);
    notifyListeners();
  }

  Future<void> completeSetup({
    required double salary,
    required double extra,
    required List<FixedExpense> fixedItems,
  }) async {
    for (final f in fixedItems) {
      await _fixed.put(f.id, f);
    }
    await updateSettings(
      monthlySalary: salary,
      extraIncome: extra,
      setupComplete: true,
    );
  }
}
