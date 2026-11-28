import 'package:flutter/material.dart';
import '../data/app_data.dart';
class ReportsScreen extends StatefulWidget { const ReportsScreen({super.key}); @override State<ReportsScreen> createState() => _ReportsScreenState(); }
class _ReportsScreenState extends State<ReportsScreen> {
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('التقارير'), backgroundColor: const Color(0xFF0F3D3A), foregroundColor: Colors.white), backgroundColor: const Color(0xFFE8F5F2), body: ListView(padding: const EdgeInsets.all(12), children: [
      _card('إجمالي الأصول', '${AppData.totalAssets.toInt()} ج'), _card('الكاش', '${AppData.cash.toInt()} ج'), _card('المحافظ', '${AppData.walletsBalance.toInt()} ج'), _card('المخزون', '${AppData.stockValue.toInt()} ج'), _card('مبيعات اليوم', '${AppData.todaySales.toInt()} ج'), _card('مصروف اليوم', '${AppData.todayExpenses.toInt()} ج'), _card('الديون المتبقية', '${AppData.totalDebts.toInt()} ج'), _card('إجمالي الأرباح (مبيعات + عمولات)', '${AppData.totalProfit.toInt()} ج'),
      const SizedBox(height: 12), const Text('المحافظ بالتفصيل', style: TextStyle(fontWeight: FontWeight.bold)),
      ...AppData.wallets.map((w) => _card('${w.type} ${w.phone}', 'رصيد ${w.balance.toInt()} - ${w.hasLimit ? "متبقي ليمت ${w.remaining.toInt()}" : "بدون ليمت"}')),
    ]));
  }
  Widget _card(String t, String v) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Row(children: [Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold))), Text(v, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F3D3A)))]));
}
