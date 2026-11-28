import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../stock/stock_screen.dart';
import '../sales/sales_screen.dart';
import '../debts/debts_screen.dart';
import '../more/more_screen.dart';
import '../wallets/wallets_screen.dart';
import '../machines/machines_screen.dart';

class TempScreen extends StatelessWidget {
  final String title;
  const TempScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: Text(title)));
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String search = "";
  bool loading = true;
  @override
  void initState() {
    super.initState();
    AppData.load().then((_) { if (mounted) setState(() => loading = false); });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final ops = AppData.operations.where((op) => search.isEmpty ? true : op.title.contains(search)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('FAZLAKA PAY', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F3D3A))),
                  const Spacer(),
                  const Text('23/11/2026', style: TextStyle(color: Colors.grey)),
                  IconButton(icon: Icon(AppData.hideBalances ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => AppData.hideBalances = !AppData.hideBalances)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: InputDecoration(hintText: 'ابحث: عميل / منتج / فاتورة / دين', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF0F3D3A), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [const Text('إجمالي
