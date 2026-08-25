import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/services/auth_service.dart';
import 'package:untitled/providers/user_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Sozlamalar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSettingsTile(
            context: context,
            icon: Icons.person_outline,
            title: 'Akkaunt ma\'lumotlari',
            onTap: () {},
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.notifications_none,
            title: 'Bildirishnomalar',
            onTap: () {},
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.language,
            title: 'Tilni tanlash',
            onTap: () {},
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.security,
            title: 'Xavfsizlik',
            onTap: () {},
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.help_outline,
            title: 'Yordam markazi',
            onTap: () {},
          ),
          const SizedBox(height: 30),
          _buildSettingsTile(
            context: context,
            icon: Icons.logout,
            title: 'Chiqish',
            color: Colors.orange,
            onTap: () => _showLogoutDialog(context, authService),
          ),
          _buildSettingsTile(
            context: context,
            icon: Icons.delete_forever,
            title: 'Profilni o\'chirish',
            color: Colors.red,
            onTap: () => _showDeleteAccountDialog(context, authService),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F26),
        title: const Text('Chiqish', style: TextStyle(color: Colors.white)),
        content: const Text('Haqiqatan ham akkauntdan chiqmoqchimisiz?', style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
          TextButton(
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.pop(context); // Dialog-ni yopish
                Navigator.pop(context); // Settings-dan chiqish
              }
            },
            child: const Text('Chiqish', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F26),
        title: const Text('Profilni o\'chirish', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Diqqat! Profilingizni o\'chirsangiz, barcha ma\'lumotlaringiz bazadan butunlay o\'chib ketadi. Buni qaytarib bo\'lmaydi.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
          TextButton(
            onPressed: () async {
              try {
                // 1. Avval bazadagi ma'lumotlarni o'chiramiz
                await context.read<UserProvider>().deleteUserData();
                // 2. Keyin Auth-dan o'chiramiz
                await authService.deleteAccount();
                
                if (context.mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Xatolik yuz berdi: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('O\'chirish', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    Color color = Colors.white,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
        onTap: onTap,
      ),
    );
  }
}
