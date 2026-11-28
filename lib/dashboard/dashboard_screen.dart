import 'package:flutter/material.dart';
import '../data/app_data.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      appBar: AppBar(
        title: const Text('الديون'),
        backgroundColor: const Color(0xFF0F3D3A),
        foregroundColor: Colors.white,
      ),
      body: AppData.debtsList.isEmpty
          ? const Center(
              child: Text(
                'مفيش ديون حاليا',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: AppData.debtsList.length,
              itemBuilder: (_, i) {
                final d = AppData.debtsList[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          d.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Text(d.date, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(width: 12),
                      Text(
                        '${d.amount} ج',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
