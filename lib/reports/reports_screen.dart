import 'package:flutter/material.dart';
import '../data/app_data.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

// لفلترة التقارير
enum ReportPeriod { today, thisMonth, allTime }

class _ReportsScreenState extends State<ReportsScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  ReportPeriod _period = ReportPeriod.today;

  // دالة للتحقق إذا كان التاريخ داخل الفترة المحددة
  bool _isDateInPeriod(String dateStr) {
    if (_period == ReportPeriod.allTime) return true;
    
    try {
      List<String> parts = dateStr.split('/');
      if (parts.length != 3) return false;
      
      int d = int.parse(parts[0]);
      int m = int.parse(parts[1]);
      int y = int.parse(parts[2]);
      
      DateTime date = DateTime(y, m, d);
      DateTime now = DateTime.now();

      if (_period == ReportPeriod.today) {
        return date.year == now.year && date.month == now.month && date.day == now.day;
      } else if (_period == ReportPeriod.thisMonth) {
        return date.year == now.year && date.month == now.month;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('التقارير والإحصائيات', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterChips(),
            const SizedBox(height: 20),
            _buildFinancialSummary(),
            const SizedBox(height: 24),
            const Text('أرصدة حالية', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildCurrentBalances(),
            const SizedBox(height: 24),
            _buildTopProducts(),
            const SizedBox(height: 24),
            _buildTopExpenses(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ================= 1. أزرار الفلترة =================
  Widget _buildFilterChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _filterChip('النهاردة', ReportPeriod.today),
        _filterChip('الشهر ده', ReportPeriod.thisMonth),
        _filterChip('الكل', ReportPeriod.allTime),
      ],
    );
  }

  Widget _filterChip(String label, ReportPeriod period) {
    bool isSelected = _period == period;
    return GestureDetector(
      onTap: () => setState(() => _period = period),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? gold : cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? gold : Colors.white.withOpacity(0.1)),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? bgColor : Colors.white70, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ================= 2. الملخص المالي =================
  Widget _buildFinancialSummary() {
    double revenue = 0;
    double profit = 0;
    double expenses = 0;

    // حساب الإيرادات والأرباح من المبيعات
    for (var s in AppData.sales) {
      if (_isDateInPeriod(s.date)) {
        revenue += s.total;
        profit += s.profit;
      }
    }

    // حساب الإيرادات والأرباح من المكن
    for (var m in AppData.machineOps) {
      if (_isDateInPeriod(m.date)) {
        revenue += m.total;
        profit += m.commission;
      }
    }

    // حساب الإيرادات من الصيانة
    for (var m in AppData.maintenances) {
      if (_isDateInPeriod(m.date)) {
        revenue += m.paid;
        // ممكن نضيف ربح الصيانة لو حابب، بس هنا بنحسب المدفوع كإيراد
      }
    }

    // حساب المصروفات
    for (var e in AppData.expenses) {
      if (_isDateInPeriod(e.date)) {
        expenses += e.amount;
      }
    }

    // صافي الربح = الأرباح - المصروفات
    double netIncome = profit - expenses;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gold.withOpacity(0.15), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem('إجمالي الإيرادات', revenue, Colors.white, Icons.trending_up),
              _statItem('إجمالي المصروفات', expenses, Colors.redAccent, Icons.trending_down),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem('الأرباح (من المبيعات والعمولات)', profit, Colors.blueAccent, Icons.savings),
              _statItem('صافي الدخل', netIncome, netIncome >= 0 ? Colors.greenAccent : Colors.redAccent, Icons.account_balance_wallet),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String title, double value, Color color, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11))),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppData.hideBalances ? '**** ج' : '${value.toInt()} ج',
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  // ================= 3. الأرصدة الحالية =================
  Widget _buildCurrentBalances() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _balanceItem('الخزنة (كاش)', AppData.cash, Icons.money),
          _balanceItem('المحافظ', AppData.walletsBalance, Icons.account_balance_wallet),
          _balanceItem('المخزون', AppData.stockValue, Icons.inventory_2),
        ],
      ),
    );
  }

  Widget _balanceItem(String title, double value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: gold, size: 20),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 4),
        Text(AppData.hideBalances ? '****' : '${value.toInt()}', style: const TextStyle(color: goldLight, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ================= 4. أكتر المنتجات مبيعاً =================
  Widget _buildTopProducts() {
    // تجميع الكميات لكل منتج
    Map<String, int> productSales = {};
    for (var s in AppData.sales) {
      if (_isDateInPeriod(s.date) && !s.isFloating) {
        productSales[s.productName] = (productSales[s.productName] ?? 0) + s.qty;
      }
    }

    // ترتيبهم من الأكبر للأصغر
    var sortedProducts = productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    // خد أول 5 بس
    var top5 = sortedProducts.take(5).toList();

    if (top5.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الأكثر مبيعاً', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...top5.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              const Icon(Icons.star, color: Colors.orangeAccent, size: 18),
              const SizedBox(width: 12),
              Expanded(child: Text(e.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              Text('${e.value} قطعة', style: const TextStyle(color: goldLight, fontWeight: FontWeight.bold)),
            ],
          ),
        )),
      ],
    );
  }

  // ================= 5. أكتر حاجات بتصرف عليها =================
  Widget _buildTopExpenses() {
    // تجميع المبالغ لكل نوع مصروف
    Map<String, double> expenseTypes = {};
    for (var e in AppData.expenses) {
      if (_isDateInPeriod(e.date)) {
        expenseTypes[e.type] = (expenseTypes[e.type] ?? 0) + e.amount;
      }
    }

    var sortedExpenses = expenseTypes.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    var top5 = sortedExpenses.take(5).toList();

    if (top5.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('أعلى بنود المصروفات', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...top5.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              const Icon(Icons.money_off, color: Colors.redAccent, size: 18),
              const SizedBox(width: 12),
              Expanded(child: Text(e.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              Text(AppData.hideBalances ? '****' : '${e.value.toInt()} ج', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ],
          ),
        )),
      ],
    );
  }
}
