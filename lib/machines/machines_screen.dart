import 'package:flutter/material.dart';

class MachinesScreen extends StatelessWidget {
  const MachinesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('المكن'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _item('🏧', 'مكنة فوري', 'شغالة', Colors.green),
          _item('🏧', 'مكنة أمان', 'شغالة', Colors.green),
          _item('🏧', 'مكنة مصاري', 'صيانة', Colors.orange),
          _item('🏧', 'مكنة بي', 'واقفة', Colors.red),
        ],
      ),
    );
  }

  Widget _item(String emoji, String title, String status, Color c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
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
