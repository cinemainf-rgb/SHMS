import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../security/lock_screen.dart';
import '../stock/stock_screen.dart';
import '../sales/sales_screen.dart';

class TempScreen extends StatelessWidget {
  final String title;
  const TempScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('FAZLAKA PAY', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F3D3A))),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  hintText: 'ابحث: عميل / منتج / فاتورة / دين',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF0F3D3A), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('إجمالي الأصول', style: TextStyle(color: Colors.white70)),
                        const Spacer(),
                        Text('${AppData.totalAssets} ج', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text('النقدية: ${AppData.cash} ج', style: const TextStyle(color: Colors.white))),
                        Expanded(child: Text('مبيعات اليوم: ${AppData.todaySales} ج', style: const TextStyle(color: Colors.white))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: .95,
                children: [
                  _menu(context, '🏧', 'المكن', const TempScreen('المكن')),
                  _menu(context, '💳', 'المحافظ', const TempScreen('المحافظ')),
                  _menu(context, '📦', 'المخزون', const StockScreen()),
                  _menu(context, '🛒', 'المبيعات', const SalesScreen()),
                  _menu(context, '👥', 'الديون', const TempScreen('الديون'), badge: '${AppData.dueDebtsCount}'),
                  _menu(context, '💸', 'المصروفات', const TempScreen('المصروفات')),
                  _menu(context, '🔧', 'الصيانة', const TempScreen('الصيانة'), badge: '${AppData.maintenanceCount}'),
                  _menu(context, '📊', 'التقارير', const TempScreen('التقارير')),
                  _menu(context, '💾', 'النسخ\nالاحتياطي', const TempScreen('النسخ الاحتياطي')),
                  _menu(context, '⚙️', 'الإعدادات', const TempScreen('الإعدادات')),
                  _menu(context, '🔒', 'قفل\nالبرنامج', const SizedBox(), isLock: true),
                ],
              ),
              const SizedBox(height: 16),
              const Text('سجل العمليات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...AppData.operations.map((op) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Text(op.date),
                        const SizedBox(width: 12),
                        Expanded(child: Text(op.title)),
                        Text('${op.amount} ج', style: TextStyle(color: op.amount >= 0 ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String emoji, String label, Widget page, {bool isLock = false, String? badge}) {
    return InkWell(
      onTap: () {
        if (isLock) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LockScreen()),
            (_) => false,
          );
          return;
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: isLock ? const Color(0xFF0F3D3A) : Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 6),
                Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isLock ? Colors.white : Colors.black)),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}
