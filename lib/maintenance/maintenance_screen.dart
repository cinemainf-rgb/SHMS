import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});
  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String search = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // فلترة الصيانة حسب البحث (بالجهاز أو اسم العميل)
    final items = AppData.maintenances.where((e) {
      final q = search.toLowerCase();
      return e.device.toLowerCase().contains(q) || e.owner.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('الصيانة', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          _buildSearchBar(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('مفيش أجهزة في الصيانة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildMaintenanceCard(items[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showAddMaintenanceSheet(context),
      ),
    );
  }

  // ================= 1. كارت الملخص =================
  Widget _buildSummaryCard() {
    int totalDevices = AppData.maintenances.length;
    int pendingDevices = AppData.maintenanceCount;
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gold.withOpacity(0.15), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('إجمالي الأجهزة', style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 8),
              Text('$totalDevices', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('في الانتظار', style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 8),
              Text('$pendingDevices', style: TextStyle(color: pendingDevices > 0 ? Colors.orangeAccent : Colors.greenAccent, fontSize: 26, fontWeight: FontWeight.w900)),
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
          hintText: 'ابحث بالجهاز أو اسم العميل...',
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

  // ================= 3. كارت الصيانة =================
  Widget _buildMaintenanceCard(MaintenanceItem item) {
    bool isDone = item.status == 'تم';
    double progress = item.cost == 0 ? 0 : (item.paid / item.cost).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDone ? Colors.greenAccent.withOpacity(0.3) : Colors.orangeAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: isDone ? Colors.greenAccent.withOpacity(0.1) : Colors.orangeAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.build, color: isDone ? Colors.greenAccent : Colors.orangeAccent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.device, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    if (item.owner.isNotEmpty)
                      Text('العميل: ${item.owner}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    Text('المشكلة: ${item.problem}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              // حالة الصيانة
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: isDone ? Colors.greenAccent.withOpacity(0.2) : Colors.orangeAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Text(item.status, style: TextStyle(color: isDone ? Colors.greenAccent : Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          // شريط تقدم الدفع
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: AlwaysStoppedAnimation<Color>(isDone ? Colors.greenAccent : gold),
              minHeight: 6,
            ),
          ),
          
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amountText('التكلفة', item.cost, Colors.white54),
              _amountText('المدفوع', item.paid, Colors.greenAccent),
              _amountText('المتبقي', item.remaining, Colors.redAccent),
            ],
          ),

          const SizedBox(height: 16),
          // أزرار التحكم
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (item.remaining > 0)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(side: BorderSide(color: gold.withOpacity(0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () => _showPaySheet(context, item),
                  child: const Text('تسجيل دفعة', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(width: 8),
              if (!isDone)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () async {
                    item.status = 'تم';
                    await AppData.save();
                    setState(() {});
                    HapticFeedback.heavyImpact();
                  },
                  child: const Text('إنهاء الصيانة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                )
            ],
          )
        ],
      ),
    );
  }

  Widget _amountText(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          AppData.hideBalances ? '****' : '${amount.toInt()} ج',
          style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ================= 4. نافذة إضافة صيانة جديدة =================
  void _showAddMaintenanceSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final deviceCtrl = TextEditingController();
    final ownerCtrl = TextEditingController();
    final problemCtrl = TextEditingController();
    final costCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('استلام جهاز للصيانة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                TextFormField(controller: deviceCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم الجهاز (مكنة، موبايل...)', labelStyle: TextStyle(color: gold)), validator: (val) => val == null || val.isEmpty ? 'اسم الجهاز مطلوب' : null),
                TextFormField(controller: ownerCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم العميل (اختياري)', labelStyle: TextStyle(color: gold))),
                TextFormField(controller: problemCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'العطل / المشكلة', labelStyle: TextStyle(color: gold)), validator: (val) => val == null || val.isEmpty ? 'وصف المشكلة مطلوب' : null),
                TextFormField(
                  controller: costCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'تكلفة الصيانة', labelStyle: TextStyle(color: gold)),
                  validator: (val) => val == null || val.isEmpty ? 'التكلفة مطلوبة' : null,
                ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;

                      await AppData.addMaintenance(deviceCtrl.text, ownerCtrl.text, problemCtrl.text, double.parse(costCtrl.text));
                      
                      if (context.mounted) Navigator.pop(context);
                      setState(() {});
                      HapticFeedback.mediumImpact();
                    },
                    child: const Text('حفظ الاستلام', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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

  // ================= 5. نافذة الدفع =================
  void _showPaySheet(BuildContext context, MaintenanceItem item) {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController(text: item.remaining.toInt().toString());
    String selectedPayTo = 'CASH';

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
                    Text('سداد صيانة - ${item.device}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('المتبقي: ${item.remaining.toInt()} ج', style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: amountCtrl, keyboardType: TextInputType.number, autofocus: true, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'المبلغ المدفوع', labelStyle: TextStyle(color: gold)),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'اكتب المبلغ';
                        final amt = double.tryParse(val);
                        if (amt == null || amt <= 0) return 'مبلغ غير صحيح';
                        if (amt > item.remaining) return 'المبلغ أكبر من المتبقي!';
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

                          await AppData.payMaintenance(item.id, double.parse(amountCtrl.text), selectedPayTo);
                          
                          if (context.mounted) Navigator.pop(context);
                          setState(() {});
                          HapticFeedback.heavyImpact();
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الدفعة بنجاح ✅'), backgroundColor: Colors.green));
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
