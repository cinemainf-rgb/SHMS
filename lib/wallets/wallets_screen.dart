import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('المحافظ', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildTotalBalanceCard(),
          Expanded(
            child: AppData.wallets.isEmpty
                ? const Center(child: Text('مفيش محافظ مضافة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: AppData.wallets.length,
                    itemBuilder: (context, index) {
                      return _buildWalletCard(AppData.wallets[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showAddWalletSheet(context),
      ),
    );
  }

  // ================= 1. كارت إجمالي المحافظ =================
  Widget _buildTotalBalanceCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gold.withOpacity(0.2), cardColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('إجمالي أرصدة المحافظ', style: TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppData.hideBalances ? '**** ج' : '${AppData.walletsBalance.toInt()} ج',
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              Text(
                '${AppData.wallets.length} محافظ',
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              )
            ],
          ),
        ],
      ),
    );
  }

  // ================= 2. كارت المحفظة =================
  Widget _buildWalletCard(Wallet wallet) {
    IconData icon = Icons.account_balance_wallet;
    if (wallet.type.contains('فودافون')) icon = Icons.phone_android;
    if (wallet.type.contains('انستا')) icon = Icons.account_balance;

    // حساب الليمت
    double limitRatio = wallet.hasLimit ? (wallet.used / wallet.limit).clamp(0.0, 1.0) : 0.0;
    int remainingLimit = wallet.hasLimit ? wallet.remaining.toInt() : 0;
    
    // تحديد لون شريط الليمت
    Color limitColor = Colors.greenAccent;
    if (limitRatio > 0.8) limitColor = Colors.redAccent;
    else if (limitRatio > 0.5) limitColor = Colors.orangeAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الهيدر
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: gold.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: gold, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wallet.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    if (wallet.phone.isNotEmpty)
                      Text(wallet.phone, style: const TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1)),
                  ],
                ),
              ),
              // الرصيد
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('الرصيد', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text(
                    AppData.hideBalances ? '****' : '${wallet.balance.toInt()} ج',
                    style: const TextStyle(color: goldLight, fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ],
          ),

          // شريط الليمت
          if (wallet.hasLimit) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('المستخدم: ${AppData.hideBalances ? "****" : wallet.used.toInt()} ج', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                Text('المتبقي: ${AppData.hideBalances ? "****" : remainingLimit} ج', style: TextStyle(color: limitColor, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: limitRatio,
                backgroundColor: Colors.white.withOpacity(0.05),
                valueColor: AlwaysStoppedAnimation<Color>(limitColor),
                minHeight: 6,
              ),
            ),
          ],

          const SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.1), height: 1),
          const SizedBox(height: 12),

          // الأزرار
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _actionButton(Icons.arrow_downward, 'وارد', Colors.greenAccent, () => _showTransactionSheet(context, wallet, true)),
              _actionButton(Icons.arrow_upward, 'صادر', Colors.redAccent, () => _showTransactionSheet(context, wallet, false)),
              _actionButton(Icons.swap_horiz, 'تحويل', Colors.blueAccent, () => _showTransferSheet(context, wallet)),
              _actionButton(Icons.receipt_long, 'كشف حساب', Colors.white70, () => _showStatementSheet(context, wallet)),
              _actionButton(Icons.edit, 'تعديل', gold, () => _showEditWalletSheet(context, wallet)),
            ],
          )
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // ================= 3. نافذة وارد / صادر =================
  void _showTransactionSheet(BuildContext context, Wallet wallet, bool isIn) {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '0');
    final noteCtrl = TextEditingController();
    final targetCtrl = TextEditingController();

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
                Text(
                  isIn ? 'إضافة وارد (${wallet.name})' : 'إضافة صادر (${wallet.name})',
                  style: TextStyle(color: isIn ? Colors.greenAccent : Colors.redAccent, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'المبلغ', labelStyle: TextStyle(color: gold)),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'اكتب المبلغ';
                    final amt = double.tryParse(val);
                    if (amt == null || amt <= 0) return 'مبلغ غير صحيح';
                    return null;
                  },
                ),
                
                TextFormField(
                  controller: feeCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'العمولة (اختياري)', labelStyle: TextStyle(color: gold)),
                ),
                
                TextFormField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'رقم المحفظة/الهدف', labelStyle: TextStyle(color: gold)),
                ),
                
                TextFormField(
                  controller: noteCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'ملاحظات', labelStyle: TextStyle(color: gold)),
                ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isIn ? Colors.green : Colors.red, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    onPressed: () async {
                      FocusScope.of(context).unfocus(); // قفل الكيبورد
                      if (!formKey.currentState!.validate()) return;

                      double amount = double.parse(amountCtrl.text);
                      double fee = double.tryParse(feeCtrl.text) ?? 0;
                      
                      String? error = AppData.addOp(wallet.id, isIn, amount, fee, noteCtrl.text, targetCtrl.text);

                      if (error != null) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
                      } else {
                        if (context.mounted) Navigator.pop(context);
                        setState(() {});
                        HapticFeedback.mediumImpact();
                      }
                    },
                    child: const Text('تأكيد العملية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  // ================= 4. نافذة التحويل بين المحافظ =================
  void _showTransferSheet(BuildContext context, Wallet fromWallet) {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '0');
    Wallet? toWallet;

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
                    const Text('تحويل بين المحافظ', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('من: ${fromWallet.name}', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<Wallet>(
                      dropdownColor: cardColor,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'إلى محفظة', labelStyle: TextStyle(color: gold)),
                      items: AppData.wallets.where((w) => w.id != fromWallet.id).map((w) {
                        return DropdownMenuItem(value: w, child: Text('${w.name} ${w.phone.isNotEmpty ? "(${w.phone})" : ""}'));
                      }).toList(),
                      onChanged: (v) => setModalState(() => toWallet = v),
                      validator: (val) => val == null ? 'اختر محفظة' : null,
                    ),
                    const SizedBox(height: 8),
                    
                    TextFormField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'المبلغ', labelStyle: TextStyle(color: gold)),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'اكتب المبلغ';
                        final amt = double.tryParse(val);
                        if (amt == null || amt <= 0) return 'مبلغ غير صحيح';
                        return null;
                      },
                    ),
                    
                    TextFormField(
                      controller: feeCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'العمولة (اختياري)', labelStyle: TextStyle(color: gold)),
                    ),
                    
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;
                          
                          double amount = double.parse(amountCtrl.text);
                          double fee = double.tryParse(feeCtrl.text) ?? 0;
                          
                          // خصم من المحفظة الأولى
                          String? err1 = AppData.addOp(fromWallet.id, false, amount, fee, "تحويل إلى ${toWallet!.name}", toWallet!.phone);
                          if (err1 != null) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err1), backgroundColor: Colors.red));
                            return;
                          }

                          // إضافة للمحفظة التانية
                          AppData.addOp(toWallet!.id, true, amount, 0, "تحويل من ${fromWallet.name}", fromWallet.phone);

                          if (context.mounted) Navigator.pop(context);
                          setState(() {});
                          HapticFeedback.heavyImpact();
                        },
                        child: const Text('تأكيد التحويل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  // ================= 5. نافذة التعديل =================
  void _showEditWalletSheet(BuildContext context, Wallet wallet) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: wallet.name);
    final phoneCtrl = TextEditingController(text: wallet.phone);
    final limitCtrl = TextEditingController(text: wallet.limit.toInt().toString());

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
                const Text('تعديل المحفظة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: nameCtrl, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: const InputDecoration(labelText: 'اسم المحفظة', labelStyle: TextStyle(color: gold)),
                  validator: (val) => val!.isEmpty ? 'الاسم مطلوب' : null,
                ),
                
                TextFormField(
                  controller: phoneCtrl, 
                  keyboardType: TextInputType.phone, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: const InputDecoration(labelText: 'رقم المحفظة', labelStyle: TextStyle(color: gold))
                ),
                
                TextFormField(
                  controller: limitCtrl, 
                  keyboardType: TextInputType.number, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: const InputDecoration(labelText: 'الليمت الشهري', labelStyle: TextStyle(color: gold))
                ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;

                      wallet.name = nameCtrl.text;
                      wallet.phone = phoneCtrl.text;
                      wallet.limit = double.tryParse(limitCtrl.text) ?? wallet.limit;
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

  // ================= 6. نافذة كشف الحساب =================
  void _showStatementSheet(BuildContext context, Wallet wallet) {
    final ops = AppData.walletOps.where((op) => op.walletId == wallet.id).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('كشف حساب: ${wallet.name}', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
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
                            leading: CircleAvatar(
                              backgroundColor: op.isIn ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
                              child: Icon(op.isIn ? Icons.arrow_downward : Icons.arrow_upward, color: op.isIn ? Colors.greenAccent : Colors.redAccent, size: 20),
                            ),
                            title: Text(op.note.isEmpty ? (op.isIn ? 'وارد' : 'صادر') : op.note, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text('${op.date} • ${op.time} • #${op.opNumber}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  AppData.hideBalances ? '****' : '${op.isIn ? '+' : '-'}${op.total.toInt()} ج',
                                  style: TextStyle(color: op.isIn ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                if (op.fee > 0) Text('عمولة: ${op.fee.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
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

  // ================= 7. نافذة إضافة محفظة =================
  void _showAddWalletSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    String selectedType = 'فودافون كاش';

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
                  children: [
                    const Text('إضافة محفظة جديدة', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      dropdownColor: cardColor,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'نوع المحفظة', labelStyle: TextStyle(color: gold)),
                      items: ['فودافون كاش', 'انستا باي', 'فوري كاش أوت', 'ماي فوري'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setModalState(() => selectedType = v!),
                    ),
                    
                    TextFormField(
                      controller: nameCtrl, 
                      style: const TextStyle(color: Colors.white), 
                      decoration: const InputDecoration(labelText: 'اسم المحفظة (مثلاً: فودافون 1)', labelStyle: TextStyle(color: gold)),
                      validator: (val) => val!.isEmpty ? 'الاسم مطلوب' : null,
                    ),
                    
                    TextFormField(
                      controller: phoneCtrl, 
                      keyboardType: TextInputType.phone, 
                      style: const TextStyle(color: Colors.white), 
                      decoration: const InputDecoration(labelText: 'رقم المحفظة', labelStyle: TextStyle(color: gold))
                    ),
                    
                    TextFormField(
                      controller: balanceCtrl, 
                      keyboardType: TextInputType.number, 
                      style: const TextStyle(color: Colors.white), 
                      decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي', labelStyle: TextStyle(color: gold))
                    ),
                    
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: gold),
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;
                          
                          await AppData.addWallet(nameCtrl.text, selectedType, phoneCtrl.text, double.tryParse(balanceCtrl.text) ?? 0);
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
          }
        );
      },
    );
  }
}
