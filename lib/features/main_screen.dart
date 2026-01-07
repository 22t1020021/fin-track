import 'dart:ui';
import 'package:flutter/material.dart';
import 'dashboard/dashboard_screen.dart';
import 'crypto/market_screen.dart';
import 'wallet/wallet_screen.dart';
import 'settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MarketScreen(),
    const WalletScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Scaffold(
          extendBody: true, // For bottom nav glass effect
          appBar: isMobile
              ? AppBar(
                  title: const Text(
                    'FIN TRACK',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      fontSize: 20,
                    ),
                  ),
                  centerTitle: true,
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  foregroundColor: const Color(0xFF00C853),
                )
              : null,
          body: Stack(
            children: [
              // Main Content
              Padding(
                padding: EdgeInsets.only(
                  left: isMobile ? 0 : 100, // Space for Custom Rail
                  bottom: isMobile ? 80 : 0, // Space for Bottom Nav
                ),
                child: _screens[_selectedIndex],
              ),

              // Floating Navigation Rail (Desktop)
              if (!isMobile)
                Positioned(
                  left: 20,
                  top: 20,
                  bottom: 20,
                  child: Container(
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        const Icon(
                          Icons.account_balance_wallet,
                          color: Color(0xFF00C853),
                          size: 32,
                        ),
                        const SizedBox(height: 50),
                        _buildRailItem(Icons.dashboard_rounded, 0, 'Tổng quan'),
                        _buildRailItem(
                          Icons.show_chart_rounded,
                          1,
                          'Thị trường',
                        ),
                        _buildRailItem(Icons.history_rounded, 2, 'Thu chi'),
                        _buildRailItem(Icons.settings_rounded, 3, 'Cài đặt'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: isMobile
              ? Container(
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildBottomNavItem(
                              Icons.dashboard_rounded,
                              0,
                              'Tổng quan',
                            ),
                            _buildBottomNavItem(
                              Icons.show_chart_rounded,
                              1,
                              'Thị trường',
                            ),
                            _buildBottomNavItem(
                              Icons.history_rounded,
                              2,
                              'Thu chi',
                            ),
                            _buildBottomNavItem(
                              Icons.settings_rounded,
                              3,
                              'Cài đặt',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildRailItem(IconData icon, int index, String label) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Tooltip(
        message: label,
        child: IconButton(
          icon: Icon(icon),
          color: isSelected ? const Color(0xFF00C853) : Colors.white54,
          iconSize: 28,
          onPressed: () => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, int index, String label) {
    final isSelected = _selectedIndex == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon),
          color: isSelected ? const Color(0xFF00C853) : Colors.white54,
          onPressed: () => setState(() => _selectedIndex = index),
        ),
      ],
    );
  }
}
