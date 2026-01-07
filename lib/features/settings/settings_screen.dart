import 'package:flutter/material.dart';
import '../dashboard/widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
        children: [
          const Text(
            'CÀI ĐẶT',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 4,
              color: Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),

          // Profile Card
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00C853),
                      width: 2,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white10,
                    child: Icon(
                      Icons.person_rounded,
                      color: Color(0xFF00C853),
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lê Phú Bách',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Standard Account',
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white54,
                    size: 20,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          const Text(
            'TÀI KHOẢN & HỆ THỐNG',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),

          _buildSettingsGroup([
            _SettingModel(
              Icons.currency_exchange_rounded,
              'Đơn vị tiền tệ',
              'VND (₫)',
            ),
            _SettingModel(Icons.dark_mode_rounded, 'Chế độ tối', 'Bật'),
            _SettingModel(
              Icons.notifications_active_outlined,
              'Thông báo',
              'Bật',
            ),
          ]),

          const SizedBox(height: 32),
          const Text(
            'HỖ TRỢ',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),

          _buildSettingsGroup([
            _SettingModel(Icons.info_outline_rounded, 'Về chúng tôi', ''),
            _SettingModel(Icons.help_outline_rounded, 'Hỗ trợ kỹ thuật', ''),
            _SettingModel(Icons.lock_outline_rounded, 'Quyền riêng tư', ''),
          ]),

          const SizedBox(height: 48),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            label: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.redAccent),
            ),
            style: TextButton.styleFrom(padding: const EdgeInsets.all(16)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(List<_SettingModel> items) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                leading: Icon(
                  item.icon,
                  color: const Color(0xFF00C853),
                  size: 22,
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.value.isNotEmpty)
                      Text(
                        item.value,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                      ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white24,
                    ),
                  ],
                ),
                onTap: () {},
              ),
              if (index < items.length - 1)
                const Divider(height: 1, color: Colors.white10, indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SettingModel {
  final IconData icon;
  final String title;
  final String value;
  _SettingModel(this.icon, this.title, this.value);
}
