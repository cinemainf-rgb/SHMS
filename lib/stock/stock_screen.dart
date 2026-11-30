import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_data.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});
  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String search = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // فلترة المنتجات حسب البحث
    final items = AppData.stock.where((e) => e.name.toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('المخزون', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          _buildSearchBar(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('مفيش منتجات مطابقة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildStockItem(items[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        child: const Icon(Icons.add, color: bgColor),
        onPressed: () => _showProductSheet(context),
      ),
    );
  }

  // ================= 1. كارت الملخص =================
  Widget _buildSummaryCard() {
    double totalCapital = AppData.stockValue;
    double expectedProfit = AppData.stock.fold(0.0, (s, e) => s + (e.profitPerOne * e.qty));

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
              const Text('رأس المال (المخزون)', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                AppData.hideBalances ? '**** ج' : '${totalCapital.toInt()} ج',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الربح المتوقع', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                AppData.hideBalances ? '**** ج' : '${expectedProfit.toInt()} ج',
                style: const TextStyle(color: Colors.greenAccent, fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('نواقص', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                '${AppData.lowStockCount}',
                style: TextStyle(color: AppData.lowStockCount > 0 ? Colors.redAccent : Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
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
          hintText: 'ابحث عن منتج...',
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

  // ================= 3. كارت المنتج =================
  Widget _buildStockItem(StockItem item) {
    bool isLow = item.qty <= 2;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isLow ? Colors.redAccent.withOpacity(0.5) : Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // الأيقونة والكمية
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: isLow ? Colors.redAccent.withOpacity(0.1) : gold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${item.qty}', style: TextStyle(color: isLow ? Colors.redAccent : goldLight, fontSize: 20, fontWeight: FontWeight.w900)),
                Text('قطعة', style: TextStyle(color: isLow ? Colors.redAccent : gold, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          
          // تفاصيل المنتج
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('شراء: ${item.buyPrice.toInt()}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(width: 8),
                    Text('بيع: ${item.sellPrice.toInt()}', style: const TextStyle(color: goldLight, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                if (isLow) ...[
                  const SizedBox(height: 4),
                  const Text('⚠️ الكمية أوشكت على النفاد', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ]
              ],
            ),
          ),

          // أزرار التحكم
          Column(
            children: [
              InkWell(
                onTap: () => _showProductSheet(context, item: item),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 22),
                ),
              ),
              InkWell(
                onTap: () => _confirmDelete(item),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // ================= 4. نافذة الإضافة والتعديل =================
  void _showProductSheet(BuildContext context, {StockItem? item}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final buyCtrl = TextEditingController(text: item?.buyPrice.toInt().toString() ?? '');
    final sellCtrl = TextEditingController(text: item?.sellPrice.toInt().toString() ?? '');
    final qtyCtrl = TextEditingController(text: item?.qty.toString() ?? '');

    bool isEditing = item != null;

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
                Text(isEditing ? 'تعديل منتج' : 'إضافة منتج جديد', style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: nameCtrl, style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'اسم المنتج', labelStyle: TextStyle(color: gold)),
                  validator: (val) => val == null || val.isEmpty ? 'الاسم مطلوب' : null,
                ),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: buyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'سعر الشراء', labelStyle: TextStyle(color: gold)),
                        validator: (val) => (val == null || val.isEmpty || double.tryParse(val) == null) ? 'مطلوب' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: sellCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'سعر البيع', labelStyle: TextStyle(color: gold)),
                        validator: (val) => (val == null || val.isEmpty || double.tryParse(val) == null) ? 'مطلوب' : null,
                      ),
                    ),
                  ],
                ),
                
                TextFormField(
                  controller: qtyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'الكمية', labelStyle: TextStyle(color: gold)),
                  validator: (val) => (val == null || val.isEmpty || int.tryParse(val) == null) ? 'الكمية مطلوبة' : null,
                ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (!formKey.currentState!.validate()) return;

                      if (isEditing) {
                        await AppData.editStock(item.id, nameCtrl.text, double.parse(buyCtrl.text), double.parse(sellCtrl.text), int.parse(qtyCtrl.text));
                      } else {
                        await AppData.addStock(nameCtrl.text, double.parse(buyCtrl.text), double.parse(sellCtrl.text), int.parse(qtyCtrl.text));
                      }
                      
                      if (context.mounted) Navigator.pop(context);
                      setState(() {});
                      HapticFeedback.mediumImpact();
                    },
                    child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة المنتج', style: const TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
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

  // ================= 5. تأكيد الحذف =================
  void _confirmDelete(StockItem item) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('تأكيد الحذف', style: TextStyle(color: Colors.white)),
        content: Text('هل أنت متأكد من حذف "${item.name}" من المخزون؟', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () async {
              await AppData.deleteStock(item.id);
              if (c.mounted) Navigator.pop(c);
              setState(() {});
              HapticFeedback.heavyImpact();
            },
            child: const Text('حذف', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
