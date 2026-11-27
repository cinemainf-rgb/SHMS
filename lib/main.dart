import 'package:flutter/material.dart';
import 'security/lock_screen.dart';

void main() => runApp(const FazlakaApp());

class FazlakaApp extends StatelessWidget {
  const FazlakaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FAZLAKA PAY',
      home: LockScreen(),
    );
  }
}
