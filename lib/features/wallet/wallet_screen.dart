import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../wallet/expense_provider.dart';
import '../../models/expense_model.dart';
import '../wallet/widgets/add_expense_dialog.dart';
import '../dashboard/widgets/glass_card.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expenseProvider);
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00C853),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddExpenseDialog(),
          );
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 40, 24, 8),
            child: Text(
              'NHẬT KÝ THU CHI',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 4,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          _buildBalanceBanner(ref, fmt),

          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Text(
              'CÁC KHOẢN THU CHI',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                color: Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: expenses.isEmpty
                ? const Center(
                    child: Text(
                      'Chưa có ghi chép nào',
                      style: TextStyle(color: Colors.white24),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final expense = expenses[expenses.length - 1 - index];
                      return _buildTransactionItem(expense, fmt);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceBanner(WidgetRef ref, NumberFormat formatter) {
    final balance = ref.watch(unifiedBalanceProvider);
    final isPositive = balance >= 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SỐ DƯ HIỆN TẠI',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatter.format(balance),
                  style: TextStyle(
                    color: isPositive
                        ? const Color(0xFF00C853)
                        : Colors.redAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isPositive ? const Color(0xFF00C853) : Colors.redAccent)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isPositive
                    ? Icons.account_balance_wallet_rounded
                    : Icons.warning_amber_rounded,
                color: isPositive ? const Color(0xFF00C853) : Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(ExpenseModel expense, NumberFormat formatter) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                expense.isIncome
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: expense.isIncome
                    ? const Color(0xFF00C853)
                    : Colors.redAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        expense.category.displayName,
                        style: const TextStyle(
                          color: Color(0xFF00C853),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        ' • ',
                        style: TextStyle(color: Colors.white24, fontSize: 11),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(expense.date),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              '${expense.isIncome ? '+' : '-'}${formatter.format(expense.amount)}',
              style: TextStyle(
                color: expense.isIncome
                    ? const Color(0xFF00C853)
                    : Colors.redAccent,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
