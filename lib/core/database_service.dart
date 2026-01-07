import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense_model.dart';
import '../models/crypto_asset_model.dart';

class DatabaseService {
  static const String expenseBoxName = 'expense_box';
  static const String cryptoBoxName = 'portfolio_box';
  static const String settingsBoxName = 'settings_box';

  static Future<void> init() async {
    // Initialize Hive for Flutter
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(ExpenseCategoryAdapter());
    Hive.registerAdapter(ExpenseModelAdapter());
    Hive.registerAdapter(CryptoAssetModelAdapter());

    // Open Boxes
    await Hive.openBox<ExpenseModel>(expenseBoxName);
    await Hive.openBox<CryptoAssetModel>(cryptoBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // Helper to get boxes
  static Box<ExpenseModel> getExpenseBox() =>
      Hive.box<ExpenseModel>(expenseBoxName);
  static Box<CryptoAssetModel> getCryptoBox() =>
      Hive.box<CryptoAssetModel>(cryptoBoxName);
  static Box getSettingsBox() => Hive.box(settingsBoxName);
}
