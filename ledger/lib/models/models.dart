import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

enum ExpenseCategory {
  food,
  transport,
  shopping,
  bills,
  entertainment,
  health,
  education,
  travel,
  upi,
  other;

  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.entertainment => 'Entertainment',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.education => 'Education',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.upi => 'UPI / Transfers',
        ExpenseCategory.other => 'Other',
      };

  static ExpenseCategory fromName(String raw) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class Expense extends HiveObject {
  Expense({
    String? id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    this.source,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String id;
  double amount;
  ExpenseCategory category;
  String note;
  DateTime date;
  String? source;
  DateTime createdAt;
  DateTime updatedAt;
}

class FixedExpense extends HiveObject {
  FixedExpense({
    String? id,
    required this.name,
    required this.amount,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  String id;
  String name;
  double amount;
  DateTime createdAt;
}

class AppSettings extends HiveObject {
  AppSettings({
    this.monthlySalary = 0,
    this.extraIncome = 0,
    this.setupComplete = false,
    this.currencyCode = 'INR',
  });

  double monthlySalary;
  double extraIncome;
  bool setupComplete;
  String currencyCode;

  double get totalIncome => monthlySalary + extraIncome;
}

class ExpenseAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 1;

  @override
  Expense read(BinaryReader reader) {
    return Expense(
      id: reader.readString(),
      amount: reader.readDouble(),
      category: ExpenseCategory.fromName(reader.readString()),
      note: reader.readString(),
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      source: reader.readBool() ? reader.readString() : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer
      ..writeString(obj.id)
      ..writeDouble(obj.amount)
      ..writeString(obj.category.name)
      ..writeString(obj.note)
      ..writeInt(obj.date.millisecondsSinceEpoch)
      ..writeBool(obj.source != null);
    if (obj.source != null) writer.writeString(obj.source!);
    writer
      ..writeInt(obj.createdAt.millisecondsSinceEpoch)
      ..writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}

class FixedExpenseAdapter extends TypeAdapter<FixedExpense> {
  @override
  final int typeId = 2;

  @override
  FixedExpense read(BinaryReader reader) {
    return FixedExpense(
      id: reader.readString(),
      name: reader.readString(),
      amount: reader.readDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, FixedExpense obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeDouble(obj.amount)
      ..writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 3;

  @override
  AppSettings read(BinaryReader reader) {
    return AppSettings(
      monthlySalary: reader.readDouble(),
      extraIncome: reader.readDouble(),
      setupComplete: reader.readBool(),
      currencyCode: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeDouble(obj.monthlySalary)
      ..writeDouble(obj.extraIncome)
      ..writeBool(obj.setupComplete)
      ..writeString(obj.currencyCode);
  }
}
