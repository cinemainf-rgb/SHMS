import 'package:flutter/material.dart';
import 'data/app_data.dart';
import 'dashboard/dashboard_screen.dart';
import 'lock/lock_screen.dart';

void main() { runApp(const FazlakaApp()); }
class FazlakaApp extends StatelessWidget {
  const FazlakaApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp(title: 'FAZLAKA PAY', debugShowCheckedModeBanner: false, theme: ThemeData(primaryColor: const Color(0xFF0F3D3A), useMaterial3: true), home: const LockScreen());
  }
}
