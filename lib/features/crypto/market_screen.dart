import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/api_service.dart';
import '../dashboard/widgets/glass_card.dart';
import '../crypto/widgets/add_crypto_dialog.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  List<dynamic> _allCoins = [];
  List<dynamic> _filteredCoins = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCoins();
  }

  Future<void> _fetchCoins() async {
    try {
      final coins = await ref.read(apiServiceProvider).getTopCoins();
      if (mounted) {
        setState(() {
          _allCoins = coins;
          _filteredCoins = coins;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterCoins(String query) {
    setState(() {
      _filteredCoins = _allCoins
          .where(
            (coin) =>
                coin['name'].toLowerCase().contains(query.toLowerCase()) ||
                coin['symbol'].toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  Future<void> _refresh() async {
    await _fetchCoins();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Search Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THỊ TRƯỜNG',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 4,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  borderRadius: 12,
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterCoins,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Tìm kiếm coin...',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: Color(0xFF00C853)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Market List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00C853)),
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    color: const Color(0xFF00C853),
                    backgroundColor: const Color(0xFF1E1E1E),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                      itemCount: _filteredCoins.length,
                      itemBuilder: (context, index) {
                        final coin = _filteredCoins[index];
                        return _buildCoinItem(coin, fmt);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinItem(dynamic coin, NumberFormat fmt) {
    final priceChange = coin['price_change_percentage_24h'] ?? 0.0;
    final isPositive = priceChange >= 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showCoinDetails(coin),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white10,
                backgroundImage: NetworkImage(coin['image']),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      coin['symbol'].toString().toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${coin['current_price']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    '${isPositive ? '+' : ''}${priceChange.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: isPositive
                          ? const Color(0xFF00C853)
                          : Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF00C853),
                  size: 20,
                ),
                onPressed: () => _quickAddAsset(coin),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _quickAddAsset(dynamic coin) {
    showDialog(
      context: context,
      builder: (_) => AddCryptoAssetDialog(initialCoinId: coin['id']),
    );
  }

  void _showCoinDetails(dynamic coin) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => _CoinDetailSheet(coin: coin),
    );
  }
}

class _CoinDetailSheet extends StatelessWidget {
  final dynamic coin;
  const _CoinDetailSheet({required this.coin});

  @override
  Widget build(BuildContext context) {
    final isPositive = (coin['price_change_percentage_24h'] ?? 0) >= 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white10,
                backgroundImage: NetworkImage(coin['image']),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      coin['symbol'].toString().toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Rank #${coin['market_cap_rank']}',
                style: const TextStyle(
                  color: Color(0xFF00C853),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const Text(
            'BIỂU ĐỒ 7 NGÀY',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: _buildSparkline(coin['sparkline_in_7d']?['price'] ?? []),
          ),
          const SizedBox(height: 32),
          const Text(
            'THÔNG SỐ THỊ TRƯỜNG',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          _buildStatRow('Giá hiện tại', '\$${coin['current_price']}'),
          _buildStatRow('Vốn hóa', '\$${_formatMarketCap(coin['market_cap'])}'),
          _buildStatRow(
            'Cao nhất 24h',
            '\$${coin['high_24h']}',
            color: const Color(0xFF00C853),
          ),
          _buildStatRow(
            'Thấp nhất 24h',
            '\$${coin['low_24h']}',
            color: Colors.redAccent,
          ),
          _buildStatRow(
            'Biến động 24h',
            '${coin['price_change_percentage_24h']?.toStringAsFixed(2)}%',
            color: isPositive ? const Color(0xFF00C853) : Colors.redAccent,
          ),

          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'ĐÓNG',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(
              color: color ?? Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  String _formatMarketCap(dynamic value) {
    if (value == null) return 'N/A';
    if (value >= 1e12) return '${(value / 1e12).toStringAsFixed(2)}T';
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(2)}B';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(2)}M';
    return value.toString();
  }

  Widget _buildSparkline(List<dynamic> prices) {
    if (prices.isEmpty)
      return Center(
        child: Text(
          'Không có dữ liệu',
          style: TextStyle(color: Colors.white24),
        ),
      );

    final List<FlSpot> spots = [];
    for (int i = 0; i < prices.length; i++) {
      spots.add(FlSpot(i.toDouble(), (prices[i] as num).toDouble()));
    }

    final isUp = prices.last >= prices.first;
    final color = isUp ? const Color(0xFF00C853) : Colors.redAccent;

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}
