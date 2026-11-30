import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class MachinesScreen extends StatefulWidget {
  const MachinesScreen({super.key});
  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  double get totalMachinesBalance => AppData.machines.fold(0.0, (s, m) => s + m.balance);
  double get totalCommissions => AppData.machineOps.fold(0.0, (s, op) => s + op.commission);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text('المكن', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true, iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          Expanded(
            child: AppData.machines.isEmpty
                ? const Center(child: Text('مفيش مكن مضافة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16), itemCount: AppData.machines.length,
                    itemBuilder: (context, index) => _buildMachineCard(AppData.machines[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold, child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showAddMachineSheet(context),
      ),
    );
  }

  Widget _buildSummaryCard() {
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
            const Text('إجمالي أرصدة المكن', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 8),
            Text(AppData.hideBalances ? '**** ج' : '${totalMachinesBalance.toInt()} ج', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('إجمالي العمولات', style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 8),
            Text(AppData.hideBalances ? '**** ج' : '${totalCommissions.toInt()} ج', style: const TextStyle(color: Colors.greenAccent, fontSize: 22, fontWeight: FontWeight.w900)),
          ]),
        ],
      ),
    );
  }

  Widget _buildMachineCard(Machine machine) {
    IconData icon = Icons.point_of_sale;
    if (machine.name.contains('فوري')) icon = Icons.storefront;
    if (machine.name.contains('أمان')) icon = Icons.security;
    if (machine.name.contains('مصاري')) icon = Icons.monetization_on;
    if (machine.name.contains('بي')) icon = Icons.phone_android;

    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: gold.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: gold, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // الاسم + زرار التعديل
                  Row(
                    children: [
                      Text(machine.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showEditMachineSheet(context, machine),
                        child: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 16),
                      )
                    ],
                  ),
                  Text('العمولات: ${AppData.hideBalances ? "****" : machine.totalCommission.toInt()} ج', style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('الرصيد', style: TextStyle(color: Colors.white54, fontSize: 10)),
                Text(AppData.hideBalances ? '****' : '${machine.balance.toInt()} ج', style: const TextStyle(color: goldLight, fontSize: 18, fontWeight: FontWeight.w900)),
              ]),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.1), height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _actionButton(Icons.bolt, 'عملية', Colors.greenAccent, () => _showOperationSheet(context, machine)),
              _actionButton(Icons.add_card, 'شحن رصيد', Colors.blueAccent, () => _showRechargeSheet(context, machine)),
              _actionButton(Icons.receipt_long, 'كشف حساب', Colors.white70, () => _showStatementSheet(context, machine)),
            ],
          )
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: () { HapticFeedback.lightImpact(); onTap(); },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 22)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  // نافذة تعديل المكنة (ضفناها هنا)
  void _showEditMachineSheet(BuildContext context, Machine machine) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: machine.name);
    final balanceCtrl = TextEditingController(text: machine.balance.toInt().toString());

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
                const Text('تعديل بيانات المكنة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم المكنة', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'الاسم مطلوب' : null),
                TextFormField(controller: balanceCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الرصيد', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'الرصيد مطلوب' : null),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;
                      machine.name = nameCtrl.text;
                      machine.balance = double.tryParse(balanceCtrl.text) ?? machine.balance;
                      await AppData.save();
                      if (context.mounted) Navigator.pop(context);
                      setState(() {});
                    },
                    child: const Text('حفظ التعديلات', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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

  // باقي الدوال (إضافة عملية، شحن، كشف حساب، إضافة ماكينة) زي ما هي ...
  void _showOperationSheet(BuildContext context, Machine machine) {
    final formKey = GlobalKey<FormState>();
    final serviceCtrl = TextEditingController(text: 'سحب');
    final amountCtrl = TextEditingController();
    final commissionCtrl = TextEditingController();
    final numberCtrl = TextEditingController();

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
                Text('عملية جديدة - ${machine.name}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: serviceCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الخدمة (سحب، إيداع...)', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                TextFormField(controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'المبلغ', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                TextFormField(controller: commissionCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'العمولة', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                TextFormField(controller: numberCtrl, keyboardType: TextInputType.phone, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'رقم العميل (اختياري)', labelStyle: TextStyle(color: gold))),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;
                      String? error = AppData.addMachineOp(machine.id, serviceCtrl.text, double.tryParse(amountCtrl.text) ?? 0, double.tryParse(commissionCtrl.text) ?? 0, numberCtrl.text);
                      if (error != null) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
                      } else {
                        if (context.mounted) Navigator.pop(context);
                        setState(() {});
                        HapticFeedback.mediumImpact();
                      }
                    },
                    child: const Text('حفظ العملية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  void _showRechargeSheet(BuildContext context, Machine machine) {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    String selectedPayFrom = 'CASH';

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
                    Text('شحن رصيد - ${machine.name}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'المبلغ المطلوب شحنه', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                    const SizedBox(height: 16),
                    const Text('الشحن من:', style: TextStyle(color: Colors.white70, fontSize: 14)),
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
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;
                          String? error = AppData.rechargeMachine(machine.id, double.tryParse(amountCtrl.text) ?? 0, selectedPayFrom);
                          if (error != null) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
                          } else {
                            if (context.mounted) Navigator.pop(context);
                            setState(() {});
                            HapticFeedback.heavyImpact();
                          }
                        },
                        child: const Text('تأكيد الشحن', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  void _showStatementSheet(BuildContext context, Machine machine) {
    final ops = AppData.machineOps.where((op) => op.machineId == machine.id).toList();
    showModalBottomSheet(
      context: context, backgroundColor: cardColor, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75, padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('كشف حساب: ${machine.name}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ops.isEmpty
                    ? const Center(child: Text('مفيش عمليات مسجلة', style: TextStyle(color: Colors.white54)))
                    : ListView.separated(
                        itemCount: ops.length,
                        separatorBuilder: (_, __) => Divider(color: Colors.white.withOpacity(0.05)),
                        itemBuilder: (context, index) {
                          final op = ops[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(backgroundColor: Colors.greenAccent.withOpacity(0.1), child: const Icon(Icons.bolt, color: Colors.greenAccent, size: 20)),
                            title: Text('${op.service} ${op.number.isNotEmpty ? "(${op.number})" : ""}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text('${op.date} • ${op.time} • #${op.opNumber}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${op.amount.toInt()} ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                Text('عمولة: ${op.commission.toInt()}', style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddMachineSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();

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
                const Text('إضافة ماكينة جديدة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم الماكينة', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                TextFormField(controller: balanceCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي', labelStyle: TextStyle(color: gold)), validator: (val) => val!.isEmpty ? 'مطلوب' : null),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;
                      AppData.machines.add(Machine(id: DateTime.now().millisecondsSinceEpoch.toString(), name: nameCtrl.text, balance: double.tryParse(balanceCtrl.text) ?? 0, totalCommission: 0));
                      await AppData.save();
                      if (context.mounted) Navigator.pop(context);
                      setState(() {});
                    },
                    child: const Text('حفظ الماكينة', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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
}
