import 'package:flutter/material.dart';
import '../data/app_data.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('التقارير'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF0F3D3A), borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تقرير اليوم 23/11', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text('إجمالي الأصول: ${AppData.totalAssets} ج', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('النقدية: ${AppData.cash} ج', style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 6),
                Text('المحافظ: ${AppData.walletsBalance} ج', style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _item('🛒', 'المبيعات', '${AppData.operations.length} عملية'),
          _item('👥', 'الديون', '${AppData.dueDebtsCount} ديون مستحقة'),
          _item('📦', 'المخزون', '${AppData.lowStockCount} منتجات ناقصة'),
          _item('🔧', 'الصيانة', '${AppData.maintenanceCount} طلب صيانة'),
        ],
      ),
    );
  }

  Widget _item(String emoji, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
