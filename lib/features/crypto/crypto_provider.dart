import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/crypto_asset_model.dart';
import '../../core/database_service.dart';
import '../../core/api_service.dart';

class CryptoPortfolioState {
  final List<CryptoAssetModel> assets;
  final Map<String, double> currentPrices;
  final bool isLoading;
  final String? error;

  CryptoPortfolioState({
    required this.assets,
    required this.currentPrices,
    this.isLoading = false,
    this.error,
  });

  CryptoPortfolioState copyWith({
    List<CryptoAssetModel>? assets,
    Map<String, double>? currentPrices,
    bool? isLoading,
    String? error,
  }) {
    return CryptoPortfolioState(
      assets: assets ?? this.assets,
      currentPrices: currentPrices ?? this.currentPrices,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CryptoNotifier extends StateNotifier<CryptoPortfolioState> {
  final ApiService _apiService;

  CryptoNotifier(this._apiService)
    : super(CryptoPortfolioState(assets: [], currentPrices: {})) {
    loadPortfolio();
  }

  void loadPortfolio() {
    final box = DatabaseService.getCryptoBox();
    state = state.copyWith(assets: box.values.toList());
    updatePrices();
  }

  Future<void> addAsset(CryptoAssetModel asset) async {
    final box = DatabaseService.getCryptoBox();
    await box.put(asset.coinId, asset);
    state = state.copyWith(assets: [...state.assets, asset]);
    updatePrices();
  }

  Future<void> deleteAsset(String coinId) async {
    final box = DatabaseService.getCryptoBox();
    await box.delete(coinId);
    state = state.copyWith(
      assets: state.assets.where((a) => a.coinId != coinId).toList(),
    );
  }

  Future<void> updatePrices() async {
    if (state.assets.isEmpty) return;

    state = state.copyWith(isLoading: true);
    try {
      final ids = state.assets.map((a) => a.coinId).join(',');
      final pricesResponse = await _apiService.getCoinPrice(
        ids,
        vsCurrency: 'vnd',
      );

      final Map<String, double> newPrices = {};
      pricesResponse.forEach((key, value) {
        newPrices[key] = (value['vnd'] as num).toDouble();
      });

      state = state.copyWith(currentPrices: newPrices, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final cryptoProvider =
    StateNotifierProvider<CryptoNotifier, CryptoPortfolioState>((ref) {
      final apiService = ref.watch(apiServiceProvider);
      return CryptoNotifier(apiService);
    });

final portfolioValueProvider = Provider<double>((ref) {
  final portfolio = ref.watch(cryptoProvider);
  double total = 0;
  for (var asset in portfolio.assets) {
    final price = portfolio.currentPrices[asset.coinId] ?? 0;
    total += asset.amount * price;
  }
  return total;
});

final portfolioPLProvider = Provider<double>((ref) {
  final portfolio = ref.watch(cryptoProvider);
  double totalPL = 0;
  for (var asset in portfolio.assets) {
    final currentPrice = portfolio.currentPrices[asset.coinId] ?? 0;
    if (currentPrice > 0) {
      final costBasis = asset.amount * asset.avgBuyPrice;
      final currentValue = asset.amount * currentPrice;
      totalPL += (currentValue - costBasis);
    }
  }
  return totalPL;
});
