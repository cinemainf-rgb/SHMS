import 'package:flutter/material.dart';
import '../data/app_data.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('المحافظ'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0F3D3A),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _addDialog(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF0F3D3A), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Text('إجمالي المحافظ', style: TextStyle(color: Colors.white70)),
                const Spacer(),
                Text('${AppData.walletsBalance.toInt()} ج', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (AppData.wallets.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('مفيش محافظ، دوس + وضيف أول محفظة'))),
          ...AppData.wallets.asMap().entries.map((e) {
            final i = e.key;
            final w = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Text('💳', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(w.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  Text('${w.balance.toInt()} ج', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    onPressed: () async {
                      await AppData.deleteWallet(i);
                      setState(() {});
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _addDialog() {
    final nameC = TextEditingController();
    final amountC = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('محفظة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, decoration: const InputDecoration(labelText: 'اسم المحفظة')),
            TextField(controller: amountC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              final name = nameC.text.trim();
              final amount = double.tryParse(amountC.text) ?? 0;
              if (name.isEmpty) return;
              await AppData.addWallet(name, amount);
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
