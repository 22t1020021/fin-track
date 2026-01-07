// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crypto_asset_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CryptoAssetModelAdapter extends TypeAdapter<CryptoAssetModel> {
  @override
  final int typeId = 2;

  @override
  CryptoAssetModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CryptoAssetModel(
      coinId: fields[0] as String,
      symbol: fields[1] as String,
      amount: fields[2] as double,
      avgBuyPrice: fields[3] as double,
    );
  }

  @override
  void write(BinaryWriter writer, CryptoAssetModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.coinId)
      ..writeByte(1)
      ..write(obj.symbol)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.avgBuyPrice);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CryptoAssetModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
