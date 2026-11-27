import 'package:flutter/material.dart';
import '../data/app_data.dart';

class Product {
  final String name;
  final int qty;
  final double buyPrice;
  final double sellPrice;
  Product(this.name, this.qty, this.buyPrice, this.sellPrice);
}

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});
  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String search = "";
  bool hideLowOnly = false;

  List<Product> products = [
    Product('شاحن', 2, 120, 180),
    Product('سماعة', 15, 80, 140),
    Product('جراب', 3, 30, 60),
    Product('كابل', 25, 20, 40),
    Product('سكرين', 1, 40, 90),
  ];

  @override
  Widget build(BuildContext context) {
    final list = products.where((p) {
      if (search.isNotEmpty && !p.name.contains(search)) return false;
      if (hideLowOnly && p.qty > 3) return false;
      return true;
    }).toList();

    final lowCount = products.where((p) => p.qty <= 3).length;

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('المخزون'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          if (lowCount > 0)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('$lowCount منتجات أوشكت على النفاد')),
                  TextButton(
                    onPressed: () => setState(() => hideLowOnly = !hideLowOnly),
                    child: Text(hideLowOnly ? 'عرض الكل' : 'عرض النواقص فقط'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final p = list[i];
                final isLow = p.qty <= 3;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: isLow ? Border.all(color: Colors.orange) : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('شراء: ${p.buyPrice} ج - بيع: ${p.sellPrice} ج', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text('${p.qty} قطعة', style: TextStyle(fontWeight: FontWeight.bold, color: isLow ? Colors.orange : Colors.black)),
                          if (isLow) const Text('ناقص', style: TextStyle(color: Colors.orange, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0F3D3A),
        onPressed: () {
          // بعد كده هنضيف شاشة إضافة منتج
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
