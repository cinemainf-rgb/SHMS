import 'package:flutter/material.dart';
import 'lock/lock_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FAZLAKA PAY',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Cairo'),
      home: const LockScreen(),
    );
  }
}
