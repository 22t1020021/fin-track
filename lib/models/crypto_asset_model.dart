import 'package:hive/hive.dart';

part 'crypto_asset_model.g.dart';

@HiveType(typeId: 2)
class CryptoAssetModel extends HiveObject {
  @HiveField(0)
  final String coinId;

  @HiveField(1)
  final String symbol;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final double avgBuyPrice;

  @HiveField(4)
  final String? imageUrl;

  CryptoAssetModel({
    required this.coinId,
    required this.symbol,
    required this.amount,
    required this.avgBuyPrice,
    this.imageUrl,
  });
}
