import 'package:flutter/material.dart';
import '../data/app_data.dart';
class MoreScreen extends StatefulWidget { const MoreScreen({super.key}); @override State<MoreScreen> createState() => _MoreScreenState(); }
class _MoreScreenState extends State<MoreScreen> {
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('المزيد'), backgroundColor: const Color(0xFF0F3D3A), foregroundColor: Colors.white), backgroundColor: const Color(0xFFE8F5F2), body: ListView(padding: const EdgeInsets.all(12), children: [
      ListTile(title: const Text('نسخ احتياطي'), subtitle: const Text('حفظ البيانات'), leading: const Icon(Icons.backup), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), onTap: () async { await AppData.save(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحفظ'))); }),
      const SizedBox(height: 8),
      ListTile(title: const Text('إقفال اليوم'), leading: const Icon(Icons.lock), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), onTap: () { final r = AppData.closeDay(AppData.totalAssets); showDialog(context: context, builder: (_) => AlertDialog(title: const Text('إقفال اليوم'), content: Text('المتوقع: ${r['expected']} - الفعلي: ${r['actual']} - الفرق: ${r['diff']}'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام'))])); }),
      const SizedBox(height: 8),
      ListTile(title: const Text('الإعدادات'), leading: const Icon(Icons.settings), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), onTap: () {}),
    ]));
  }
}
