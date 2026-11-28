import 'package:flutter/material.dart';
import '../security/lock_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('المزيد'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _item('💾', 'النسخ الاحتياطي', 'تصدير / استيراد بياناتك'),
          _item('⚙️', 'الإعدادات', 'الوضع الليلي - اللغة - الحساب'),
          const SizedBox(height: 16),
          ListTile(
            tileColor: const Color(0xFF0F3D3A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Text('🔒', style: TextStyle(fontSize: 24)),
            title: const Text('قفل البرنامج', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LockScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _item(String emoji, String title, String sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 24)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
