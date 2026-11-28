import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String pin = "";
  String? savedPin;
  String? tempPin;
  bool isCreating = false;
  bool isConfirming = false;
  int wrong = 0;
  bool isLockedTemp = false;
  String msg = "ادخل الرقم السري";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    savedPin = prefs.getString('pin');
    if (!mounted) return;
    setState(() {
      isCreating = savedPin == null;
      msg = isCreating ? "انشئ رقم سري جديد" : "ادخل الرقم السري";
    });
  }

  Future<void> _tryFingerprint() async {
    try {
      final auth = LocalAuthentication();
      final available = await auth.getAvailableBiometrics();
      if (available.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'مفيش بصمة متسجلة - سجل بصمة في إعدادات الموبايل الأول')),
        );
        return;
      }
      final ok = await auth.authenticate(
        localizedReason: 'افتح FAZLAKA PAY',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      if (ok && mounted) _goHome();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('البصمة مش متاحة - استخدم الرقم السري')),
      );
    }
  }

  void _goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen()),
      (_) => false,
    );
  }

  Future<void> _onKey(String v) async {
    if (isLockedTemp) return;
    if (v == 'del') {
      setState(() {
        if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1);
      });
      return;
    }
    if (v == 'clear') {
      setState(() => pin = "");
      return;
    }
    if (pin.length >= 4) return;
    setState(() => pin += v);

    if (pin.length == 4) {
      final prefs = await SharedPreferences.getInstance();
      if (isCreating && !isConfirming) {
        tempPin = pin;
        setState(() {
          pin = "";
          isConfirming = true;
          msg = "اكد الرقم السري";
        });
        return;
      }
      if (isCreating && isConfirming) {
        if (pin == tempPin) {
          await prefs.setString('pin', pin);
          _goHome();
        } else {
          setState(() {
            pin = "";
            isConfirming = false;
            msg = "غير متطابق - انشئ رقم سري جديد";
          });
        }
        return;
      }
      if (pin == savedPin) {
        _goHome();
      } else {
        wrong++;
        setState(() => pin = "");
        if (wrong >= 5) {
          setState(() {
            isLockedTemp = true;
            msg = "تم القفل لمدة دقيقة - 5 محاولات خاطئة";
          });
          Future.delayed(const Duration(minutes: 1), () {
            if (mounted) {
              setState(() {
                isLockedTemp = false;
                wrong = 0;
                msg = "ادخل الرقم السري";
              });
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F3D3A),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text(
              'FAZLAKA PAY',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(msg, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                return Container(
                  margin: const EdgeInsets.all(6),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < pin.length ? Colors.white : Colors.white24,
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                padding: const EdgeInsets.all(24),
                children: ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'مسح', '0', 'حذف']
                    .map((e) {
                  return InkWell(
                    onTap: () => _onKey(
                        e == 'مسح' ? 'clear' : e == 'حذف' ? 'del' : e),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          e,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 22),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.fingerprint,
                  color: Colors.white, size: 42),
              onPressed: _tryFingerprint,
            ),
            const Text('ادخل بالبصمة',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
