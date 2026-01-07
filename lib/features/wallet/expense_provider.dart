import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/expense_model.dart';
import '../../core/database_service.dart';
import '../crypto/crypto_provider.dart';

final unifiedBalanceProvider = Provider<double>((ref) {
  final cash = ref.watch(totalBalanceProvider);
  final crypto = ref.watch(portfolioValueProvider);
  return cash + crypto;
});

class ExpenseNotifier extends StateNotifier<List<ExpenseModel>> {
  ExpenseNotifier() : super([]) {
    loadExpenses();
  }

  void loadExpenses() {
    final box = DatabaseService.getExpenseBox();
    state = box.values.toList();
  }

  Future<void> addExpense(ExpenseModel expense) async {
    final box = DatabaseService.getExpenseBox();
    await box.put(expense.id, expense);
    state = [...state, expense];
  }

  Future<void> deleteExpense(String id) async {
    final box = DatabaseService.getExpenseBox();
    await box.delete(id);
    state = state.where((e) => e.id != id).toList();
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    final box = DatabaseService.getExpenseBox();
    await box.put(expense.id, expense);
    state = [
      for (final e in state)
        if (e.id == expense.id) expense else e,
    ];
  }
}

final expenseProvider =
    StateNotifierProvider<ExpenseNotifier, List<ExpenseModel>>((ref) {
      return ExpenseNotifier();
    });

final totalBalanceProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseProvider);
  return expenses.fold(0.0, (previousValue, element) {
    if (element.isIncome) {
      return previousValue + element.amount;
    } else {
      return previousValue - element.amount;
    }
  });
});

final totalIncomeProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseProvider);
  return expenses
      .where((e) => e.isIncome)
      .fold(0.0, (previousValue, element) => previousValue + element.amount);
});

final totalExpenseProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseProvider);
  return expenses
      .where((e) => !e.isIncome)
      .fold(0.0, (previousValue, element) => previousValue + element.amount);
});
