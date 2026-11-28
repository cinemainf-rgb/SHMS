import 'package:flutter/material.dart';
import '../data/app_data.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String payTo = 'CASH';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المبيعات'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFE8F5F2),
      body: ListView(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'بيع من المخزون',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: payTo,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: 'CASH',
                      child: Text('الكاش'),
                    ),
                    ...AppData.wallets.map(
                      (w) => DropdownMenuItem(
                        value: w.id,
                        child: Text('${w.type} ${w.phone}'),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => payTo = v!);
                  },
                ),
              ],
            ),
          ),
          ...AppData.stock.map(
            (e) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${e.name} - بيع ${e.sellPrice.toInt()} ج - متاح ${e.qty}',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final err = AppData.sellProduct(e.id, 1, payTo);
                      if (err != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(err)),
                        );
                      }
                      setState(() {});
                    },
                    child: const Text('بيع 1'),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: _floating,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F3D3A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              child: const Text('فاتورة طايرة +'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'آخر المبيعات',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          ...AppData.sales.map(
            (s) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${s.isFloating ? "طايرة: " : ""}${s.productName} - ${s.note}',
                    ),
                  ),
                  Text('${s.total.toInt()} ج - رقم ${s.opNumber}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _floating() {
    final a = TextEditingController();
    final n = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('فاتورة طايرة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: a,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'المبلغ'),
            ),
            TextField(
              controller: n,
              decoration: const InputDecoration(labelText: 'ملحوظة إجباري'),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              final err = AppData.addFloating(
                double.tryParse(a.text) ?? 0,
                n.text,
                payTo,
              );
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err)),
                );
                return;
              }
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
