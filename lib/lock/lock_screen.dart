import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with TickerProviderStateMixin {
  String pin = "";
  bool _wrong = false;
  late AnimationController _pulse;
  late AnimationController _fade;

  Future<void> _bio() async {
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: " ",
        options: const AuthenticationOptions(biometricOnly: true, useErrorDialogs: false),
      );
      if (ok && mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
      }
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade.forward();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _fade.dispose();
    super.dispose();
  }

  void _onKey(String t) {
    if (t == 'back') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    if (pin.length < 4) setState(() => pin += t);
    if (pin.length == 4) {
      if (pin == '1234') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
      } else {
        setState(() { _wrong = true; });
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() { pin = ""; _wrong = false; });
        });
      }
    }
  }

  String get _time {
    final n = DateTime.now();
    final h = n.hour > 12 ? n.hour - 12 : (n.hour == 0 ? 12 : n.hour);
    return '$h:${n.minute.toString().padLeft(2, '0')}';
  }

  String get _date {
    final n = DateTime.now();
    const m = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return '${n.day} • ${m[n.month - 1]} • ${n.year}';
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'صباح الفل';
    if (h < 17) return 'نهارك سعيد';
    return 'مساء الفل';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // الخلفية الواو - نور متحرك
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F3D3A), Color(0xFF0A2A27), Color(0xFF051312)],
              ),
            ),
          ),
          Positioned(top: -60, right: -60, child: _glow(220, Colors.teal.withOpacity(0.25))),
          Positioned(bottom: 120, left: -80, child: _glow(260, const Color(0xFF1A5C57).withOpacity(0.35))),
          Positioned(top: 180, left: 40, child: _glow(120, Colors.white.withOpacity(0.05))),

          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Text(_greeting, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(_time, style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w200, letterSpacing: 1, height: 1)),
                  const SizedBox(height: 4),
                  Text(_date, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                  const SizedBox(height: 16),

                  // كارت زجاجي بيلمع
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white.withOpacity(0.14), Colors.white.withOpacity(0.05)]),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF2DD4BF), Color(0xFF0F3D3A)]),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [BoxShadow(color: const Color(0xFF2DD4BF).withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
                          ),
                          child: const Center(child: Text('F', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900))),
                        ),
                        const SizedBox(width: 13),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                            SizedBox(height: 3),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(width: 20, child: Divider(color: Colors.tealAccent, thickness: 1.2)),
                                SizedBox(width: 7),
                                Text('إدارة المحل', style: TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
                                SizedBox(width: 7),
                                SizedBox(width: 20, child: Divider(color: Colors.tealAccent, thickness: 1.2)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // نقط PIN - بتهز لو غلط
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: Matrix4.translationValues(_wrong ? 6 : 0, 0, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 9),
                        width: i < pin.length ? 17 : 13,
                        height: i < pin.length ? 17 : 13,
                        decoration: BoxDecoration(
                          color: _wrong ? Colors.redAccent : (i < pin.length ? Colors.white : Colors.transparent),
                          shape: BoxShape.circle,
                          border: Border.all(color: _wrong ? Colors.redAccent : Colors.white38, width: 1.4),
                          boxShadow: i < pin.length ? [BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 8)] : null,
                        ),
                      )),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _row([_KeyData('1',''), _KeyData('2','ABC'), _KeyData('3','DEF')]),
                  _row([_KeyData('4','GHI'), _KeyData('5','JKL'), _KeyData('6','MNO')]),
                  _row([_KeyData('7','PQRS'), _KeyData('8','TUV'), _KeyData('9','WXYZ')]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _keyButton(icon: Icons.backspace_outlined, onTap: () => _onKey('back')),
                      _keyButton(label: '0', sub: '+', onTap: () => _onKey('0')),
                      const SizedBox(width: 80, height: 80),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // البصمة اللي بتنبض - الواو هنا
                  GestureDetector(
                    onTap: _bio,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, child) {
                        return Container(
                          width: 76, height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [Colors.white.withOpacity(0.22), Colors.white.withOpacity(0.05)]),
                            border: Border.all(color: Colors.tealAccent.withOpacity(0.6 - _pulse.value * 0.3), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: Colors.tealAccent.withOpacity(0.25 * (1 - _pulse.value)), blurRadius: 30, spreadRadius: 6 + _pulse.value * 10),
                              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6)),
                            ],
                          ),
                          child: const Icon(Icons.fingerprint, color: Colors.white, size: 36),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('المس للفتح بالبصمة  •  أو اكتب الرقم', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
                  const SizedBox(height: 12),
                  Container(width: 120, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double s, Color c) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c, boxShadow: [BoxShadow(color: c, blurRadius: 60, spreadRadius: 20)]));

  Widget _row(List<_KeyData> keys) => Row(mainAxisAlignment: MainAxisAlignment.center, children: keys.map((k) => _keyButton(label: k.label, sub: k.sub, onTap: () => _onKey(k.label))).toList());

  Widget _keyButton({String? label, String? sub, IconData? icon, required VoidCallback onTap}) {
    return Container(
      width: 80, height: 80, margin: const EdgeInsets.all(4),
      child: Material(
        color: Colors.white.withOpacity(0.07),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: Colors.tealAccent.withOpacity(0.25),
          onTap: onTap,
          child: Center(
            child: label != null
                ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(label, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500, height: 1)),
                    if (sub != null && sub.isNotEmpty) Text(sub, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9, letterSpacing: 2, height: 1.4)),
                  ])
                : Icon(icon, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

class _KeyData {
  final String label; final String sub;
  _KeyData(this.label, this.sub);
}
