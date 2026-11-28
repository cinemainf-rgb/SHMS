import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String pin = "";

  Future<void> _bio() async {
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: " ",
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: false,
        ),
      );
      if (ok && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), _bio);
  }

  void _onKey(String t) {
    if (t == 'back') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    if (pin.length < 4) setState(() => pin += t);
    if (pin == '1234') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  String get _time {
    final n = DateTime.now();
    final h = n.hour > 12 ? n.hour - 12 : (n.hour == 0 ? 12 : n.hour);
    final m = n.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _date {
    final n = DateTime.now();
    const months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return '${n.day} ${months[n.month - 1]} ${n.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F3D3A),
              Color(0xFF0A2A27),
              Color(0xFF071E1C),
              Color(0xFF051312),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              // الساعة والتاريخ - زي شاشة القفل الاحترافية
              Text(
                _time,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w200,
                  letterSpacing: 1,
                ),
              ),
              Text(
                _date,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 22),
              // كارت اللوجو الزجاجي
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.14)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A5C57), Color(0xFF0F3D3A)],
                        ),
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'F',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FAZLAKA PAY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          'نظام إدارة المحل',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              // نقط الـ PIN
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 9),
                    width: i < pin.length ? 16 : 13,
                    height: i < pin.length ? 16 : 13,
                    decoration: BoxDecoration(
                      color: i < pin.length ? Colors.white : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38, width: 1.4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              // لوحة احترافية زي الآيفون
              _row([
                _KeyData('1', ''),
                _KeyData('2', 'ABC'),
                _KeyData('3', 'DEF'),
              ]),
              _row([
                _KeyData('4', 'GHI'),
                _KeyData('5', 'JKL'),
                _KeyData('6', 'MNO'),
              ]),
              _row([
                _KeyData('7', 'PQRS'),
                _KeyData('8', 'TUV'),
                _KeyData('9', 'WXYZ'),
              ]),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _keyButton(icon: Icons.backspace_outlined, onTap: () => _onKey('back')),
                  _keyButton(label: '0', sub: '+', onTap: () => _onKey('0')),
                  const SizedBox(width: 84, height: 84),
                ],
              ),
              const Spacer(),
              // البصمة - احترافية، من غير كتابة
              GestureDetector(
                onTap: _bio,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.18),
                        Colors.white.withOpacity(0.06),
                      ],
                    ),
                    border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.tealAccent.withOpacity(0.12),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.fingerprint, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 24),
              // خط احترافي تحت
              Container(
                width: 120,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(List<_KeyData> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys
          .map((k) => _keyButton(label: k.label, sub: k.sub, onTap: () => _onKey(k.label)))
          .toList(),
    );
  }

  Widget _keyButton({String? label, String? sub, IconData? icon, required VoidCallback onTap}) {
    return Container(
      width: 84,
      height: 84,
      margin: const EdgeInsets.all(5),
      child: Material(
        color: Colors.white.withOpacity(0.06),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(
            child: label != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          height: 1,
                        ),
                      ),
                      if (sub != null && sub.isNotEmpty)
                        Text(
                          sub,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 9,
                            letterSpacing: 2,
                            height: 1.4,
                          ),
                        ),
                    ],
                  )
                : Icon(icon, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

class _KeyData {
  final String label;
  final String sub;
  _KeyData(this.label, this.sub);
}
