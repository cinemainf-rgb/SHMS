import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget { const LockScreen({super.key}); @override State<LockScreen> createState() => _LockScreenState(); }
class _LockScreenState extends State<LockScreen> {
  String pin = "";
  Future<void> _bio() async {
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(localizedReason: " ", options: const AuthenticationOptions(biometricOnly: true, useErrorDialogs: false));
      if (ok && mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } catch (_) {}
  }
  @override void initState() { super.initState(); Future.delayed(const Duration(milliseconds: 300), _bio); }
  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F3D3A),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(margin: const EdgeInsets.all(6), width: 16, height: 16, decoration: BoxDecoration(color: i < pin.length ? Colors.white : Colors.white24, shape: BoxShape.circle)))),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: List.generate(9, (i) => _btn('${i + 1}')) + [_bioBtn(), _btn('0'), _btn('⌫')]),
            const SizedBox(height: 20),
            TextButton(onPressed: _bio, child: const Text('فتح بالبصمة', style: TextStyle(color: Colors.white70))),
          ],
        ),
      ),
    );
  }
  Widget _btn(String t) => InkWell(onTap: () { if (t == '⌫') { if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1)); return; } if (pin.length < 4) setState(() => pin += t); if (pin == '1234') Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen())); }, child: Container(width: 70, height: 70, alignment: Alignment.center, decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle), child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 24))));
  Widget _bioBtn() => InkWell(onTap: _bio, child: Container(width: 70, height: 70, alignment: Alignment.center, decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle), child: const Icon(Icons.fingerprint, color: Colors.white, size: 32)));
}
