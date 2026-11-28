import 'package:flutter/material.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('الصيانة'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _item('🔧', 'تصليح مكنة مصاري', 'في الانتظار', Colors.orange, '23/11'),
          _item('📱', 'تغيير شاشة موبايل', 'تم', Colors.green, '22/11'),
          _item('🖨️', 'صيانة طابعة', 'في الانتظار', Colors.orange, '21/11'),
        ],
      ),
    );
  }

  Widget _item(String emoji, String title, String status, Color c, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: c, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
