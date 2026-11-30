import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});
  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String search = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final debts = AppData.debts.where((e) => e.name.toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text('الديون', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true, iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          _buildSearchBar(),
          Expanded(
            child: debts.isEmpty
                ? const Center(child: Text('مفيش ديون مسجلة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16), itemCount: debts.length,
                    itemBuilder: (context, index) => _buildDebtCard(debts[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold, child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showAddDebtSheet(context),
      ),
    );
  }

  Widget _buildSummaryCard() {
    double totalRemaining = AppData.totalDebts;
    int activeDebts = AppData.dueDebtsCount;

    return Container(
      width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gold.withOpacity(0.15), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('إجمالي الديون المتبقية', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 8),
            Text(AppData.hideBalances ? '**** ج' : '${totalRemaining.toInt()} ج', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Icon(Icons.people_alt_rounded, color: gold, size: 32),
            const SizedBox(height: 4),
            Text('$activeDebts عميل', style: const TextStyle(color: goldLight, fontSize: 14, fontWeight: FontWeight.bold)),
          ])
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController, onChanged: (v) => setState(() => search = v), style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ابحث باسم العميل...', hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: search.isNotEmpty 
              ? IconButton(icon: const Icon(Icons.clear, color: Colors.white54), onPressed: () { _searchController.clear(); setState(() => search = ""); }) : null,
          filled: true, fillColor: cardColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildDebtCard(Debt debt) {
    double progress = debt.total == 0 ? 0 : (debt.paid / debt.total).clamp(0.0, 1.0);
    bool isOverdue = false;
    
    try {
      List<String> parts = debt.dueDate.split('/');
      if (parts.length == 3) {
        DateTime due = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        if (DateTime.now().isAfter(due) && !debt.isPaid) isOverdue = true;
      }
    } catch (e) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: debt.isPaid ? Colors.greenAccent.withOpacity(0.3) : (isOverdue ? Colors.redAccent.withOpacity(0.5) : Colors.white.withOpacity(0.05))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: debt.isPaid ? Colors.greenAccent.withOpacity(0.1) : (isOverdue ? Colors.redAccent.withOpacity(0.1) : gold.withOpacity(0.1)),
                child: Text(debt.name.substring(0, 1).toUpperCase(), style: TextStyle(color: debt.isPaid ? Colors.greenAccent : (isOverdue ? Colors.redAccent : gold), fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    children: [
                      Text(debt.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      // زرار تعديل اسم المديون
                      InkWell(
                        onTap: () => _showEditDebtNameSheet(context, debt),
                        child: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 16),
                      )
                    ],
                  ),
                  Text('تاريخ: ${debt.date}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
              ),
              if (debt.isPaid) const Text('تم السداد ✅', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12))
              else if (isOverdue) const Text('متأخر ⚠️', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12))
              else Text('يستحق: ${debt.dueDate}', style: const TextStyle(color: goldLight, fontSize: 11)),
            ],
          ),
          
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress, backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: AlwaysStoppedAnimation<Color>(debt.isPaid ? Colors.greenAccent : (isOverdue ? Colors.redAccent : gold)), minHeight: 6,
            ),
          ),
          
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amountText('الكلي', debt.total, Colors.white54),
              _amountText('المدفوع', debt.paid, Colors.greenAccent),
              _amountText('المتبقي', debt.remaining, Colors.redAccent),
            ],
          ),

          if (!debt.isPaid) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 40,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(side: BorderSide(color: gold.withOpacity(0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () => _showPayDebtSheet(context, debt),
                child: const Text('تسجيل دفعة (سداد)', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _amountText(String label, double amount, Color color) {
    return Column(children: [
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      const SizedBox(height: 4),
      Text(AppData.hideBalances ? '****' : '${amount.toInt()} ج', style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
    ]);
  }

  // نافذة تعديل اسم المديون
  void _showEditDebtNameSheet(BuildContext context, Debt debt) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: debt.name);

    showModalBottomSheet(
      context: context, backgroundColor: cardColor, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تعديل اسم العميل', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم العميل', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'الاسم مطلوب' : null),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;
                      debt.name = nameCtrl.text;
                      await AppData.save();
                      if (context.mounted) Navigator.pop(context);
                      setState(() {});
                    },
                    child: const Text('حفظ', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  // باقي دوال الإضافة والسداد زي ما هي من الكود القديم ...
  void _showAddDebtSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context, backgroundColor: cardColor, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إضافة دين جديد', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم العميل', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                    TextFormField(controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'مبلغ الدين', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 365)));
                        if (picked != null) setModalState(() => selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('تاريخ الاستحقاق: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(color: Colors.white)),
                          const Icon(Icons.calendar_month, color: gold),
                        ]),
                      ),
                    ),
                    TextFormField(controller: noteCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)', labelStyle: TextStyle(color: gold))),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;
                          String dueDateStr = '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
                          await AppData.addDebt(nameCtrl.text, double.parse(amountCtrl.text), dueDateStr, noteCtrl.text);
                          if (context.mounted) Navigator.pop(context);
                          setState(() {});
                        },
                        child: const Text('حفظ الدين', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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

  void _showPayDebtSheet(BuildContext context, Debt debt) {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController(text: debt.remaining.toInt().toString());
    String selectedPayTo = 'CASH'; 

    showModalBottomSheet(
      context: context, backgroundColor: cardColor, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('سداد دفعة لـ ${debt.name}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('المتبقي عليه: ${debt.remaining.toInt()} ج', style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: amountCtrl, keyboardType: TextInputType.number, autofocus: true, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'المبلغ المدفوع', labelStyle: TextStyle(color: gold)),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'اكتب المبلغ';
                        final amt = double.tryParse(val);
                        if (amt == null || amt <= 0) return 'مبلغ غير صحيح';
                        if (amt > debt.remaining) return 'المبلغ أكبر من المتبقي!';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('الفلوس هتتحط فين؟', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedPayTo, isExpanded: true, dropdownColor: cardColor, style: const TextStyle(color: Colors.white), icon: const Icon(Icons.keyboard_arrow_down, color: gold),
                          items: [
                            const DropdownMenuItem(value: 'CASH', child: Text('الخزنة (كاش)')),
                            ...AppData.wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))),
                          ],
                          onChanged: (v) => setModalState(() => selectedPayTo = v!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;
                          String? error = AppData.payDebt(debt.id, double.parse(amountCtrl.text), selectedPayTo);
                          if (error != null) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
                          } else {
                            if (context.mounted) Navigator.pop(context);
                            setState(() {});
                            HapticFeedback.heavyImpact();
                          }
                        },
                        child: const Text('تأكيد السداد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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
