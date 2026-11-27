import 'package:flutter/material.dart';
import '../data/app_data.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String name = "";
  String buyText = "";
  String sellText = "";

  double get buy => double.tryParse(buyText) ?? 0;
  double get sell => double.tryParse(sellText) ?? 0;
  double get profit => sell - buy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('المبيعات'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF0F3D3A), borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(child: Text('مبيعات اليوم: ${AppData.todaySales} ج', style: const TextStyle(color: Colors.white))),
                  Expanded(child: Text('النقدية: ${AppData.cash} ج', style: const TextStyle(color: Colors.white))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('بيع سريع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => name = v),
              decoration: InputDecoration(
                hintText: 'اسم المنتج - مثال: شاحن',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() => buyText = v),
                    decoration: InputDecoration(
                      hintText: 'سعر الشراء',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() => sellText = v),
                    decoration: InputDecoration(
                      hintText: 'سعر البيع',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Text('الربح: ', style: TextStyle(fontSize: 16)),
                  Text('$profit ج', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: profit >= 0 ? Colors.green : Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F3D3A), padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: () {
                  if (name.isEmpty || sell == 0) return;
                  AppData.addOperation('بيع $name', sell);
                  setState(() {
                    name = "";
                    buyText = "";
                    sellText = "";
                  });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم البيع وتسجيله في السجل')));
                },
                child: const Text('بيع / حفظ', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('مبيعات اليوم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...AppData.operations.where((op) => op.amount > 0).map((op) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Text(op.date),
                      const SizedBox(width: 12),
                      Expanded(child: Text(op.title)),
                      Text('${op.amount} ج', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
