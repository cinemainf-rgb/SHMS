import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_data.dart';
import '../stock/stock_screen.dart';
import '../sales/sales_screen.dart';
import '../debts/debts_screen.dart';
import '../more/more_screen.dart';
import '../wallets/wallets_screen.dart';
import '../machines/machines_screen.dart';
import '../expenses/expenses_screen.dart';
import '../maintenance/maintenance_screen.dart';
import '../reports/reports_screen.dart';

class DashboardScreen extends StatefulWidget { 
  const DashboardScreen({super.key}); 
  @override State<DashboardScreen> createState() => _DashboardScreenState(); 
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  String search = ""; 
  bool loading = true;
  bool hasError = false; 
  
  Timer? _debounce;
  late AnimationController _shimmerController;
  final TextEditingController _searchController = TextEditingController();

  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  @override 
  void initState() { 
    super.initState(); 
    _shimmerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
    _initData(); 
  }

  Future<void> _initData() async {
    setState(() { loading = true; hasError = false; });
    try {
      await AppData.load();
      final prefs = await SharedPreferences.getInstance();
      AppData.hideBalances = prefs.getBool('hide_balances') ?? false;

      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (mounted) setState(() { loading = false; hasError = true; });
    }
  }

  Future<void> _toggleHideBalances() async {
    HapticFeedback.lightImpact();
    setState(() => AppData.hideBalances = !AppData.hideBalances);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hide_balances', AppData.hideBalances);
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => search = query.trim());
    });
  }

  @override 
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override 
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: loading 
            ? _buildSkeletonLoading() 
            : hasError 
                ? _buildErrorState() 
                : RefreshIndicator(
                    color: bgColor,
                    backgroundColor: gold,
                    onRefresh: _initData,
                    child: _buildMainContent(),
                  ),
      ),
    );
  }

  // ================= 1. ويدجت التحميل =================
  Widget _buildSkeletonLoading() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final color = Color.lerp(cardColor.withOpacity(0.3), cardColor.withOpacity(0.8), _shimmerController.value)!;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Container(width: 120, height: 20, color: color), const Spacer(), Container(width: 60, height: 20, color: color)]),
              const SizedBox(height: 20),
              Container(width: double.infinity, height: 50, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12))),
              const SizedBox(height: 20),
              Container(width: double.infinity, height: 150, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(3, (index) => Container(width: 100, height: 100, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)))),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= 2. ويدجت الخطأ =================
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
          const SizedBox(height: 16),
          const Text('في مشكلة في تحميل البيانات', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: gold),
            onPressed: _initData,
            child: const Text('إعادة المحاولة', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  // ================= 3. المحتوى الأساسي (CustomScrollView للأداء) =================
  Widget _buildMainContent() {
    final query = search.toLowerCase();
    final ops = AppData.operations.where((op) {
      final matchTitle = op.title.toLowerCase().contains(query);
      final matchAmount = op.amount.toString().contains(query);
      return query.isEmpty || matchTitle || matchAmount; 
    }).toList();

    final now = DateTime.now();
    const days = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    final dateStr = '${days[now.weekday - 1]}، ${now.day} ${months[now.month - 1]}';

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        // الهيدر والبحث
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                const Text('FAZLAKA PAY', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)), 
                const Spacer(), 
                Text(dateStr, style: const TextStyle(color: Colors.white54, fontSize: 12)), 
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(AppData.hideBalances ? Icons.visibility_off : Icons.visibility, color: gold, size: 20), 
                  onPressed: _toggleHideBalances,
                ),
                IconButton(
                  icon: const Icon(Icons.lock_outline, color: Colors.redAccent, size: 20), 
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    Navigator.pushNamedAndRemoveUntil(context, '/lock', (route) => false);
                  }
                )
              ]
            )
          )
        ),
        
        // شريط البحث
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged, 
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ابحث: عميل / منتج / رقم عملية / دين', 
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Colors.white54), 
                suffixIcon: search.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white54, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged("");
                      },
                    ) 
                  : null,
                filled: true, 
                fillColor: cardColor, 
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
              )
            ),
          ),
        ),
        
        // كارت إجمالي الأصول
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity, 
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [gold.withOpacity(0.15), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold.withOpacity(0.3))
              ), 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  Row(
                    children: [
                      const Text('إجمالي الأصول', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)), 
                      const Spacer(), 
                      Flexible(child: FittedBox(child: Text(AppData.hideBalances ? '**** ج' : '${AppData.totalAssets.toInt()} ج', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900))))
                    ]
                  ), 
                  const SizedBox(height: 12), 
                  Divider(color: Colors.white.withOpacity(0.1)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _assetDetail('النقدية', AppData.cash),
                      _assetDetail('المحافظ', AppData.walletsBalance), 
                      _assetDetail('المخزون', AppData.stockValue),
                    ],
                  )
                ]
              )
            ),
          ),
        ),
        
        // الرسم البياني
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildDynamicChart(),
          ),
        ),
        
        // بانر التحذير
        if (AppData.lowStockCount > 0 || AppData.dueDebtsCount > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity, padding: const EdgeInsets.all(12), 
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.withOpacity(0.5))), 
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${AppData.lowStockCount > 0 ? "${AppData.lowStockCount} منتجات أوشكت على النفاد" : ""}${AppData.lowStockCount > 0 && AppData.dueDebtsCount > 0 ? " • " : ""}${AppData.dueDebtsCount > 0 ? "${AppData.dueDebtsCount} ديون مستحقة" : ""}', 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 13)
                      ),
                    ),
                  ],
                )
              ),
            ),
          ),
          
        // شبكة الأزرار
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(children: [Expanded(child: _menu(context, Icons.atm, 'المكن', const MachinesScreen())), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.credit_card, 'المحافظ', const WalletsScreen())), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.inventory_2, 'المخزون', const StockScreen(), badge: '${AppData.lowStockCount}'))]),
                const SizedBox(height: 12),
                Row(children: [Expanded(child: _menu(context, Icons.shopping_cart, 'المبيعات', const SalesScreen())), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.people, 'الديون', const DebtsScreen(), badge: '${AppData.dueDebtsCount}')), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.money_off, 'المصروفات', const ExpensesScreen()))]),
                const SizedBox(height: 12),
                Row(children: [Expanded(child: _menu(context, Icons.build, 'الصيانة', const MaintenanceScreen(), badge: '${AppData.maintenanceCount}')), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.bar_chart, 'التقارير', const ReportsScreen())), const SizedBox(width: 12), Expanded(child: _menu(context, Icons.more_horiz, 'المزيد', const MoreScreen()))]),
              ],
            ),
          ),
        ),
          
        // عنوان سجل العمليات
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('آخر الحركات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: gold)),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        
        // سجل العمليات (SliverList للأداء الفائق)
        if (ops.isEmpty) 
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity, padding: const EdgeInsets.all(20), 
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)), 
                child: const Text('مفيش عمليات لسه', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54))
              ),
            ),
          ) 
        else 
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final op = ops[index];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(12), 
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.05))), 
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: op.amount >= 0 ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1), shape: BoxShape.circle),
                          child: Icon(op.amount >= 0 ? Icons.arrow_downward : Icons.arrow_upward, color: op.amount >= 0 ? Colors.greenAccent : Colors.redAccent, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(op.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, overflow: TextOverflow.ellipsis)),
                              Text('${op.date} - ${op.time}', style: const TextStyle(color: Colors.white54, fontSize: 11)), 
                            ],
                          ),
                        ), 
                        const SizedBox(width: 8),
                        Text(AppData.hideBalances ? '****' : '${op.amount.toInt()} ج', style: TextStyle(color: op.amount >= 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold))
                      ]
                    )
                  ),
                );
              },
              childCount: ops.length,
            ),
          ),
          
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }

  // ================= 4. دالة الرسم البياني (10/10) =================
  Widget _buildDynamicChart() {
    final now = DateTime.now();
    final List<double> dailyTotals = List.filled(6, 0.0);
    final List<String> dayNames = [];

    // أسماء الأيام المختصرة
    const shortDays = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    
    for (int i = 5; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      dayNames.add(shortDays[d.weekday - 1]);
    }

    for (var op in AppData.operations) {
      try {
        List<String> parts = op.date.split('/');
        if (parts.length == 3) {
          DateTime opDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          DateTime today = DateTime(now.year, now.month, now.day);
          DateTime justDate = DateTime(opDate.year, opDate.month, opDate.day);
          
          int diff = today.difference(justDate).inDays;
          
          if (diff >= 0 && diff < 6) {
            dailyTotals[5 - diff] += op.amount.abs(); 
          }
        }
      } catch (e) {
        // تجاهل التواريخ الغلط
      }
    }

    double maxVal = dailyTotals.reduce((a, b) => a > b ? a : b);
    
    if (maxVal == 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
        child: const Center(child: Text('مفيش حركات كاش في آخر 6 أيام', style: TextStyle(color: Colors.white54, fontSize: 13))),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('حركة الكاش (آخر 6 أيام)', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(6, (index) {
                final barHeight = (dailyTotals[index] / maxVal) * 80; 
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 24,
                      height: barHeight < 4 ? 4 : barHeight, 
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [goldLight, gold], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6))
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(dayNames[index], style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _assetDetail(String title, double amount) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 4),
        Text(AppData.hideBalances ? '****' : '${amount.toInt()} ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _menu(BuildContext context, IconData icon, String label, Widget page, {String? badge}) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact(); 
        Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) => setState(() {}));
      },
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.05))),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, 
                  children: [
                    Icon(icon, color: goldLight, size: 28),
                    const SizedBox(height: 8), 
                    Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white))
                  ]
                )
              ),
              if (badge != null && badge != '0') 
                Positioned(
                  top: 8, left: 8, 
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)), child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))
                ),
            ],
          ),
        ),
      ),
    );
  }
}
