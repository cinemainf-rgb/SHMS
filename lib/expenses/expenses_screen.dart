import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});
  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String search = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // فلترة المصروفات حسب البحث (بالنوع أو الملاحظات)
    final expenses = AppData.expenses.where((e) {
      final q = search.toLowerCase();
      return e.type.toLowerCase().contains(q) || e.note.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('المصروفات', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          _buildSearchBar(),
          Expanded(
            child: expenses.isEmpty
                ? const Center(child: Text('مفيش مصروفات مسجلة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      return _buildExpenseCard(expenses[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showAddExpenseSheet(context),
      ),
    );
  }

  // ================= 1. كارت الملخص العلوي =================
  Widget _buildSummaryCard() {
    // حساب مصروفات النهاردة
    double todayExp = AppData.todayExpenses;
    // حساب إجمالي المصروفات كلها
    double totalExp = AppData.expenses.fold(0.0, (s, e) => s + e.amount);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.redAccent.withOpacity(0.15), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('مصروفات النهاردة', style: TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                AppData.hideBalances ? '**** ج' : '${todayExp.toInt()} ج',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('إجمالي المصروفات', style: TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                AppData.hideBalances ? '**** ج' : '${totalExp.toInt()} ج',
                style: const TextStyle(color: Colors.redAccent, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= 2. شريط البحث =================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => search = v),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ابحث بنوع المصروف أو الملاحظات...',
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: search.isNotEmpty 
              ? IconButton(icon: const Icon(Icons.clear, color: Colors.white54), onPressed: () { _searchController.clear(); setState(() => search = ""); }) 
              : null,
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  // ================= 3. كارت المصروف =================
  Widget _buildExpenseCard(Expense expense) {
    // معرفة اسم المصدر اللي اتدفع منه
    String payFromName = expense.payFrom == 'CASH' ? 'الخزنة (كاش)' : AppData.wallets.firstWhere((w) => w.id == expense.payFrom, orElse: () => Wallet(id: '', name: 'محفظة محذوفة', type: '', phone: '', balance: 0, limit: 0, used: 0, monthKey: '')).name;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // أيقونة المصروف
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.money_off, color: Colors.redAccent, size: 24),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.type, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                if (expense.note.isNotEmpty)
                  Text(expense.note, style: const TextStyle(color: Colors.white54, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('من: $payFromName', style: const TextStyle(color: goldLight, fontSize: 11)),
                Text('${expense.date} - ${expense.time}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
              ],
            ),
          ),

          // المبلغ
          Text(
            AppData.hideBalances ? '****' : '- ${expense.amount.toInt()} ج',
            style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  // ================= 4. نافذة إضافة مصروف جديد =================
  void _showAddExpenseSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final typeCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    
    String selectedPayFrom = 'CASH'; 

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إضافة مصروف جديد', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: typeCtrl, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'نوع المصروف (مثلاً: كهرباء، بوفيه)', labelStyle: TextStyle(color: gold)),
                      validator: (val) => val == null || val.isEmpty ? 'نوع المصروف مطلوب' : null,
                    ),
                    
                    TextFormField(
                      controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'المبلغ', labelStyle: TextStyle(color: gold)),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'المبلغ مطلوب';
                        if (double.tryParse(val) == null || double.parse(val) <= 0) return 'مبلغ غير صحيح';
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    const Text('الدفع من:', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedPayFrom, isExpanded: true, dropdownColor: cardColor, style: const TextStyle(color: Colors.white), icon: const Icon(Icons.keyboard_arrow_down, color: gold),
                          items: [
                            const DropdownMenuItem(value: 'CASH', child: Text('الخزنة (كاش)')),
                            ...AppData.wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))),
                          ],
                          onChanged: (v) => setModalState(() => selectedPayFrom = v!),
                        ),
                      ),
                    ),
                    
                    TextFormField(
                      controller: noteCtrl, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)', labelStyle: TextStyle(color: gold)),
                    ),
                    
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;

                          String? error = AppData.addExpense(typeCtrl.text, double.parse(amountCtrl.text), selectedPayFrom, noteCtrl.text);
                          
                          if (error != null) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
                          } else {
                            if (context.mounted) Navigator.pop(context);
                            setState(() {});
                            HapticFeedback.heavyImpact();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل المصروف ✅'), backgroundColor: Colors.green));
                          }
                        },
                        child: const Text('حفظ المصروف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }
}
