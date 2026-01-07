import 'package:hive/hive.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 0)
enum ExpenseCategory {
  @HiveField(0)
  food,
  @HiveField(1)
  salary,
  @HiveField(2)
  shopping,
  @HiveField(3)
  transport,
  @HiveField(4)
  entertainment,
  @HiveField(5)
  investment,
  @HiveField(6)
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.food:
        return 'Ăn uống';
      case ExpenseCategory.salary:
        return 'Lương';
      case ExpenseCategory.shopping:
        return 'Mua sắm';
      case ExpenseCategory.transport:
        return 'Di chuyển';
      case ExpenseCategory.entertainment:
        return 'Giải trí';
      case ExpenseCategory.investment:
        return 'Đầu tư';
      case ExpenseCategory.other:
        return 'Khác';
    }
  }
}

@HiveType(typeId: 1)
class ExpenseModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final ExpenseCategory category;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final bool isIncome;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });
}
