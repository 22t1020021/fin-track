import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../wallet/expense_provider.dart';
import '../crypto/crypto_provider.dart';
import '../../models/expense_model.dart';
import '../wallet/widgets/add_expense_dialog.dart';
import '../crypto/widgets/add_crypto_dialog.dart';
import 'widgets/glass_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBalance = ref.watch(unifiedBalanceProvider);
    final cryptoPortfolio = ref.watch(cryptoProvider);
    final expenses = ref.watch(expenseProvider);
    final cryptoValue = ref.watch(portfolioValueProvider);
    final cashBalance = ref.watch(totalBalanceProvider);
    final totalProfitLoss = ref.watch(portfolioPLProvider);
    final totalIncome = ref.watch(totalIncomeProvider);
    final totalExpense = ref.watch(totalExpenseProvider);

    final currencyFormatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
    );

    return Scaffold(
      backgroundColor: Colors.transparent, // Nền đã có ở Scaffold cha
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showActionMenu(context),
        backgroundColor: const Color(0xFF00C853),
        child: const Icon(Icons.add, color: Colors.black, size: 32),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 700;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FIN TRACK',
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'BẢNG ĐIỀU KHIỂN',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),

                // Bento Grid Simulation
                isSmall
                    ? _buildMobileLayout(
                        ref,
                        totalBalance,
                        cashBalance,
                        expenses,
                        cryptoPortfolio,
                        cryptoValue,
                        totalProfitLoss,
                        totalIncome,
                        totalExpense,
                        currencyFormatter,
                      )
                    : _buildDesktopLayout(
                        ref,
                        totalBalance,
                        cashBalance,
                        expenses,
                        cryptoPortfolio,
                        cryptoValue,
                        totalProfitLoss,
                        totalIncome,
                        totalExpense,
                        currencyFormatter,
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(
    WidgetRef ref,
    double totalBalance,
    double cashBalance,
    List<ExpenseModel> expenses,
    CryptoPortfolioState portfolio,
    double cryptoValue,
    double profitLoss,
    double income,
    double expense,
    NumberFormat fmt,
  ) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2x1 Card: Total Balance
            Expanded(
              flex: 2,
              child: _buildTotalBalanceCard(
                totalBalance,
                expenses,
                profitLoss,
                income,
                expense,
              ),
            ),
            const SizedBox(width: 24),
            // 1x1 Card: Asset Allocation
            Expanded(
              flex: 1,
              child: _buildAssetAllocationCard(cashBalance, cryptoValue, fmt),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1x1 Card: Recent Transactions
            Expanded(
              flex: 1,
              child: _buildRecentTransactionsCard(expenses, fmt),
            ),
            const SizedBox(width: 24),
            // 2x1 Card: Market Insights (Placeholder for now)
            Expanded(flex: 2, child: _buildMarketInsightsCard(portfolio)),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    WidgetRef ref,
    double totalBalance,
    double cashBalance,
    List<ExpenseModel> expenses,
    CryptoPortfolioState portfolio,
    double cryptoValue,
    double profitLoss,
    double income,
    double expense,
    NumberFormat fmt,
  ) {
    return Column(
      children: [
        _buildTotalBalanceCard(
          totalBalance,
          expenses,
          profitLoss,
          income,
          expense,
        ),
        const SizedBox(height: 24),
        _buildAssetAllocationCard(cashBalance, cryptoValue, fmt),
        const SizedBox(height: 24),
        _buildRecentTransactionsCard(expenses, fmt),
        const SizedBox(height: 24),
        _buildMarketInsightsCard(portfolio),
      ],
    );
  }

  Widget _buildTotalBalanceCard(
    double balance,
    List<ExpenseModel> expenses,
    double profitLoss,
    double income,
    double expense,
  ) {
    // Generate data spots from actual expenses
    List<FlSpot> spots = [];
    if (expenses.isEmpty) {
      spots = [const FlSpot(0, 0), const FlSpot(1, 0)];
    } else {
      double runningBalance = 0;
      // Sort expenses by date to get a proper timeline
      final sortedExpenses = List<ExpenseModel>.from(expenses)
        ..sort((a, b) => a.date.compareTo(b.date));

      // We only take the last 10 points to keep the chart clean
      final lastExpenses = sortedExpenses.length > 10
          ? sortedExpenses.sublist(sortedExpenses.length - 10)
          : sortedExpenses;

      for (int i = 0; i < lastExpenses.length; i++) {
        final e = lastExpenses[i];
        runningBalance += e.isIncome ? e.amount : -e.amount;
        spots.add(FlSpot(i.toDouble(), runningBalance));
      }
    }

    final isUp = spots.length > 1 && spots.last.y >= spots.first.y;
    final chartColor = isUp ? const Color(0xFF00C853) : Colors.redAccent;

    // Determine practical status text
    String statusText = 'Tài chính ổn định';
    Color statusColor = const Color(0xFF00C853);

    if (balance < 0) {
      statusText = 'Cảnh báo thâm hụt';
      statusColor = Colors.redAccent;
    } else if (expense > income && income > 0) {
      statusText = 'Chi tiêu đang vượt thu nhập';
      statusColor = Colors.orangeAccent;
    } else if (profitLoss > 0) {
      statusText = '';
      statusColor = const Color(0xFF00C853);
    } else if (isUp) {
      statusText = 'Tài sản đang tăng trưởng';
      statusColor = const Color(0xFF00C853);
    }

    return GlassCard(
      height: 240,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Background Line Chart
          Positioned.fill(
            top: 100,
            child: Opacity(
              opacity: 0.3,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: chartColor,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            chartColor.withOpacity(0.3),
                            chartColor.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TỔNG SỐ DƯ',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    // Glow effect
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        width: 100,
                        height: 40,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: statusColor.withOpacity(0.2),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: '₫',
                      ).format(balance),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(
                      isUp ? Icons.trending_up : Icons.trending_down,
                      color: statusColor,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetAllocationCard(
    double balance,
    double cryptoValue,
    NumberFormat fmt,
  ) {
    final total = balance + cryptoValue;
    final cashPercent = total > 0 ? (balance / total) * 100 : 50.0;
    final cryptoPercent = total > 0 ? (cryptoValue / total) * 100 : 50.0;

    return GlassCard(
      height: 240,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PHÂN BỔ TÀI SẢN',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 100,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 35,
                sections: [
                  PieChartSectionData(
                    color: const Color(0xFF00C853),
                    value: cryptoPercent,
                    title: '',
                    radius: 18,
                  ),
                  PieChartSectionData(
                    color: const Color(0xFF00B0FF),
                    value: cashPercent,
                    title: '',
                    radius: 14,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          _buildAllocationDetail(
            'Tiền mặt',
            balance,
            const Color(0xFF00B0FF),
            fmt,
          ),
          const SizedBox(height: 8),
          _buildAllocationDetail(
            'Crypto',
            cryptoValue,
            const Color(0xFF00C853),
            fmt,
          ),
        ],
      ),
    );
  }

  Widget _buildAllocationDetail(
    String label,
    double value,
    Color color,
    NumberFormat fmt,
  ) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const Spacer(),
        Text(
          fmt.format(value),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsCard(
    List<ExpenseModel> expenses,
    NumberFormat fmt,
  ) {
    final recent = expenses.reversed.take(4).toList();
    return GlassCard(
      height: 340,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THU CHI GẦN ĐÂY',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          if (recent.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Chưa có ghi chép',
                  style: TextStyle(color: Colors.white24),
                ),
              ),
            ),
          ...recent.map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      e.isIncome
                          ? Icons.add_circle_outline
                          : Icons.remove_circle_outline,
                      color: e.isIncome
                          ? const Color(0xFF00C853)
                          : Colors.redAccent,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              e.category.displayName,
                              style: const TextStyle(
                                color: Color(0xFF00C853),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              ' • ',
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              DateFormat('dd/MM').format(e.date),
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    (e.isIncome ? '+' : '-') + fmt.format(e.amount),
                    style: TextStyle(
                      color: e.isIncome
                          ? const Color(0xFF00C853)
                          : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketInsightsCard(CryptoPortfolioState portfolio) {
    final nft = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return GlassCard(
      height: 340,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DANH MỤC CRYPTO',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          if (portfolio.assets.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Thêm tài sản để theo dõi',
                  style: TextStyle(color: Colors.white24),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: portfolio.assets.length > 3
                    ? 3
                    : portfolio.assets.length,
                itemBuilder: (context, index) {
                  final a = portfolio.assets[index];
                  final currentPrice = portfolio.currentPrices[a.coinId] ?? 0;
                  final totalValue = a.amount * currentPrice;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white10,
                          backgroundImage: a.imageUrl != null
                              ? NetworkImage(a.imageUrl!)
                              : null,
                          child: a.imageUrl == null
                              ? Text(
                                  a.symbol[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFF00C853),
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${a.amount} ${a.symbol.toUpperCase()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                nft.format(currentPrice),
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          nft.format(totalValue),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'XEM TẤT CẢ',
                style: TextStyle(color: Color(0xFF00C853), fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.receipt_long_rounded,
                color: Color(0xFF00C853),
              ),
              title: const Text('Ghi chép thu chi'),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (_) => const AddExpenseDialog(),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.currency_bitcoin_rounded,
                color: Color(0xFF00C853),
              ),
              title: const Text('Thêm tài sản Crypto'),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (_) => const AddCryptoAssetDialog(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
