import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../stock/stock_screen.dart';
import '../sales/sales_screen.dart';
import '../debts/debts_screen.dart';
import '../more/more_screen.dart';
import '../wallets/wallets_screen.dart';
import '../machines/machines_screen.dart';
import '../expenses/expenses_screen.dart';
import '../maintenance/maintenance_screen.dart';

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

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String search = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    AppData.load().then((_) {
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final ops = AppData.operations.where((op) {
      if (search.isEmpty) return true;
      return op.title.contains(search);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'FAZLAKA PAY',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F3D3A),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    '23/11/2026',
                    style: TextStyle(color: Colors.grey),
                  ),
                  IconButton(
                    icon: Icon(AppData.hideBalances
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () => setState(
                        () => AppData.hideBalances = !AppData.hideBalances),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: InputDecoration(
                  hintText: 'ابحث: عميل / منتج / فاتورة / دين',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F3D3A),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'إجمالي الأصول',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const Spacer(),
                        Text(
                          AppData.hideBalances
                              ? '**** ج'
                              : '${AppData.totalAssets} ج',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppData.hideBalances
                          ? 'النقدية: ****'
                          : 'النقدية: ${AppData.cash} ج',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'آخر تحديث: 11:04 م',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '⚠️ ${AppData.lowStockCount} منتجات أوشكت على النفاد  •  ${AppData.dueDebtsCount} ديون مستحقة',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F3D3A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final r = AppData.closeDay(AppData.cash);
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('تقفيل اليوم'),
                        content: Text(
                          'المتوقعة: ${r['expected']} ج\nالفعلية: ${r['actual']} ج\nالفرق: ${r['diff']} ج',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('تمام'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'تقفيل اليوم 📅',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.0,
                children: [
                  _menu(context, '🏧', 'المكن', MachinesScreen()),
                  _menu(context, '💳', 'المحافظ', WalletsScreen()),
                  _menu(context, '📦', 'المخزون', StockScreen(),
                      badge: '${AppData.lowStockCount}'),
                  _menu(context, '🛒', 'المبيعات', SalesScreen()),
                  _menu(context, '👥', 'الديون', DebtsScreen(),
                      badge: '${AppData.dueDebtsCount}'),
                  _menu(context, '💸', 'المصروفات', ExpensesScreen()),
                  _menu(context, '🔧', 'الصيانة', MaintenanceScreen(),
                      badge: '${AppData.maintenanceCount}'),
                  _menu(context, '📊', 'التقارير', TempScreen('التقارير')),
                  _menu(context, '⋯', 'المزيد', MoreScreen()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'سجل العمليات',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: const Text('عرض كل العمليات →'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (ops.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'مفيش عمليات النهاردة - ابدأ ببيع أول منتج من المبيعات',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ...ops.map(
                  (op) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          op.time,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(op.title)),
                        Text(
                          '${op.amount} ج',
                          style: TextStyle(
                            color: op.amount >= 0 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String emoji, String label, Widget page,
      {String? badge}) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (badge != null && badge != '0')
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
