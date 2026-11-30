import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/app_data.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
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
        title: const Text('المزيد', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProfileCard(),
          const SizedBox(height: 24),
          
          const Text('العمليات اليومية', style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildMenuTile(
            icon: Icons.point_of_sale, 
            title: 'إغلاق اليوم (تسوية الخزنة)', 
            subtitle: 'مقارنة الكاش الفعلي مع المتوقع',
            onTap: () => _showDailyClosingSheet(context),
          ),
          
          const SizedBox(height: 24),
          const Text('الإعدادات', style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          // إخفاء الأرقام
          _buildMenuTile(
            icon: AppData.hideBalances ? Icons.visibility_off : Icons.visibility,
            title: 'إخفاء الأرقام',
            subtitle: 'إخفاء جميع الأرصدة في التطبيق',
            trailing: Switch(
              value: AppData.hideBalances,
              activeColor: gold,
              onChanged: (val) async {
                setState(() => AppData.hideBalances = val);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('hide_balances', val);
              },
            ),
          ),
          
          // قفل التطبيق
          _buildMenuTile(
            icon: Icons.lock_outline,
            title: 'قفل التطبيق',
            subtitle: 'العودة لشاشة القفل (تسجيل خروج)',
            onTap: () {
              HapticFeedback.heavyImpact();
              Navigator.pushNamedAndRemoveUntil(context, '/lock', (route) => false);
            },
          ),
          
          const SizedBox(height: 24),
          const Text('عن التطبيق', style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildMenuTile(
            icon: Icons.info_outline,
            title: 'FAZLAKA PAY v1.0.0',
            subtitle: 'تطوير: م. شعبان محمد صادق',
            onTap: () {},
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ================= 1. كارت البروفايل =================
  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gold.withOpacity(0.2), cardColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [goldLight, gold, Color(0xFF9A7B4A)]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Center(child: Text('SMS', style: TextStyle(color: Color(0xFF0F3D3A), fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1))),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Text('م. شعبان محمد صادق', style: TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.bold)),
              Text('إدارة المحل والمحاسبة', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }

  // ================= 2. عنصر القائمة =================
  Widget _buildMenuTile({required IconData icon, required String title, required String subtitle, Widget? trailing, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: gold.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: gold, size: 22),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12))),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
      ),
    );
  }

  // ================= 3. نافذة إغلاق اليوم (تسوية الخزنة) =================
  void _showDailyClosingSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final actualCashCtrl = TextEditingController();

    // المتوقع هو اللي في الخزنة (كاش)
    double expectedCash = AppData.cash;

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
                const Text('تسوية الخزنة (إغلاق اليوم)', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('المتوقع في الخزنة:', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      Text('${expectedCash.toInt()} ج', style: TextStyle(color: goldLight, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                TextFormField(
                  controller: actualCashCtrl, 
                  keyboardType: TextInputType.number, 
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'الكاش الفعلي الموجود معاك', labelStyle: TextStyle(color: gold)),
                  validator: (val) => (val == null || val.isEmpty || double.tryParse(val) == null) ? 'مطلوب' : null,
                ),
                
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;

                      double actual = double.parse(actualCashCtrl.text);
                      double diff = actual - expectedCash;

                      Navigator.pop(context); // قفل النافذة

                      // عرض النتيجة في Dialog
                      showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                          backgroundColor: cardColor,
                          title: Text(diff == 0 ? 'الخزنة مظبوطة ✅' : 'في فرق في الخزنة ⚠️', style: TextStyle(color: diff == 0 ? Colors.greenAccent : (diff > 0 ? Colors.blueAccent : Colors.redAccent))),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المتوقع: ${expectedCash.toInt()} ج', style: const TextStyle(color: Colors.white70)),
                              Text('الفعلي: ${actual.toInt()} ج', style: const TextStyle(color: Colors.white70)),
                              const Divider(color: Colors.white24),
                              Text(
                                diff == 0 ? 'مفيش أي فروقات.' : (diff > 0 ? 'في زيادة بقيمة ${diff.toInt()} ج' : 'في عجز بقيمة ${diff.abs().toInt()} ج'),
                                style: TextStyle(color: diff == 0 ? Colors.greenAccent : (diff > 0 ? Colors.blueAccent : Colors.redAccent), fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(c);
                                // لو عايز تعدل رصيد الخزنة للكاش الفعلي تلقائياً:
                                if (diff != 0) {
                                  AppData.cash = actual;
                                  AppData.save();
                                  setState((){});
                                  HapticFeedback.heavyImpact();
                                }
                              },
                              child: const Text('تعديل رصيد الخزنة للفعلي', style: TextStyle(color: gold)),
                            )
                          ],
                        ),
                      );
                    },
                    child: const Text('تأكيد التسوية', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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
