import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/crypto_asset_model.dart';
import '../crypto_provider.dart';
import '../../../core/api_service.dart';

class AddCryptoAssetDialog extends ConsumerStatefulWidget {
  final String? initialCoinId;
  const AddCryptoAssetDialog({super.key, this.initialCoinId});

  @override
  ConsumerState<AddCryptoAssetDialog> createState() =>
      _AddCryptoAssetDialogState();
}

class _AddCryptoAssetDialogState extends ConsumerState<AddCryptoAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _coinIdController = TextEditingController();
  final _symbolController = TextEditingController();
  final _amountController = TextEditingController();
  final _priceController = TextEditingController();

  List<dynamic> _popularCoins = [];
  bool _isLoadingCoins = true;
  String? _selectedCoinId;
  String? _selectedCoinImage;

  @override
  void initState() {
    super.initState();
    _selectedCoinId = widget.initialCoinId;
    _fetchPopularCoins();
  }

  Future<void> _fetchPopularCoins() async {
    try {
      final coins = await ref.read(apiServiceProvider).getTopCoins(perPage: 50);
      if (mounted) {
        setState(() {
          _popularCoins = coins;
          _isLoadingCoins = false;

          // Auto-fill if initialCoinId was provided
          if (_selectedCoinId != null) {
            try {
              final coin = _popularCoins.firstWhere(
                (c) => c['id'] == _selectedCoinId,
              );
              _coinIdController.text = coin['id'];
              _symbolController.text = coin['symbol'].toString().toUpperCase();
              _priceController.text = coin['current_price'].toString();
              _selectedCoinImage = coin['image'];
            } catch (_) {}
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingCoins = false);
    }
  }

  @override
  void dispose() {
    _coinIdController.dispose();
    _symbolController.dispose();
    _amountController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm tài sản Crypto'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isLoadingCoins)
                const CircularProgressIndicator()
              else
                DropdownButtonFormField<String>(
                  value: _selectedCoinId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Chọn đồng Coin',
                    hintText: 'Tìm kiếm hoặc chọn từ danh sách',
                  ),
                  items: _popularCoins.map((coin) {
                    return DropdownMenuItem<String>(
                      value: coin['id'],
                      child: Row(
                        children: [
                          Image.network(coin['image'], width: 20, height: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${coin['name']} (${coin['symbol'].toString().toUpperCase()})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      final coin = _popularCoins.firstWhere(
                        (c) => c['id'] == value,
                      );
                      setState(() {
                        _selectedCoinId = value;
                        _coinIdController.text = coin['id'];
                        _symbolController.text = coin['symbol']
                            .toString()
                            .toUpperCase();
                        _priceController.text = coin['current_price']
                            .toString();
                        _selectedCoinImage = coin['image'];
                      });
                    }
                  },
                  validator: (value) =>
                      value == null ? 'Vui lòng chọn coin' : null,
                ),
              const SizedBox(height: 16),
              // Hidden or Read-only fields if selected
              if (_selectedCoinId == null) ...[
                TextFormField(
                  controller: _coinIdController,
                  decoration: const InputDecoration(
                    labelText: 'Coin ID (nếu không có trong danh sách)',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _symbolController,
                  decoration: const InputDecoration(
                    labelText: 'Ký hiệu (Symbol)',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Số lượng sở hữu'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Vui lòng nhập số lượng';
                  if (double.tryParse(value) == null)
                    return 'Vui lòng nhập số hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Giá mua trung bình (USD)',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Vui lòng nhập giá';
                  if (double.tryParse(value) == null)
                    return 'Vui lòng nhập số hợp lệ';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final asset = CryptoAssetModel(
                coinId: _coinIdController.text.toLowerCase().trim(),
                symbol: _symbolController.text.toUpperCase().trim(),
                amount: double.parse(_amountController.text),
                avgBuyPrice: double.parse(_priceController.text),
                imageUrl: _selectedCoinImage,
              );
              await ref.read(cryptoProvider.notifier).addAsset(asset);
              if (mounted) Navigator.pop(context);
            }
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
