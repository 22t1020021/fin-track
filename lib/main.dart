import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database_service.dart';
import 'features/main_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/crypto/market_screen.dart';
import 'features/wallet/wallet_screen.dart';
import 'features/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await DatabaseService.init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fin Track',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C853),
          brightness: Brightness.dark,
          primary: const Color(0xFF00C853),
          surface: const Color(0xFF1E1E1E),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/market': (context) => const MarketScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
