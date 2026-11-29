import 'dart:async';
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
  late Timer _timer;
  DateTime _now = DateTime.now();

  static const Color deepGreen = Color(0xFF0F3D3A);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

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
    // الساعة حية - بتتحدث كل ثانية
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _fade.dispose();
    _timer.cancel();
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
    final h = _now.hour > 12 ? _now.hour - 12 : (_now.hour == 0 ? 12 : _now.hour);
    return '$h:${_now.minute.toString().padLeft(2, '0')}';
  }

  String get _greeting {
    final h = _now.hour;
    if (h >= 5 && h < 12) return 'صباح الفل';
    if (h >= 12 && h < 17) return 'نهارك سعيد';
    if (h >= 17 && h < 21) return 'مساء الفل';
    return 'ليلة سعيدة';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF123F3B), Color(0xFF0A2A27), Color(0xFF051312)],
              ),
            ),
          ),
          Positioned(top: -40, right: -40, child: _glow(180, gold.withOpacity(0.18))),
          Positioned(bottom: 140, left: -70, child: _glow(240, deepGreen.withOpacity(0.5))),
          Positioned(top: 200, left: 30, child: _glow(100, Colors.white.withOpacity(0.04))),

          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Text(_greeting, style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const SizedBox(height: 6),
                      Text(_time, style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w200, letterSpacing: 1, height: 1)),
                      const SizedBox(height: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${_now.day}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                            Text('  •  ', style: TextStyle(color: gold.withOpacity(0.8), fontSize: 13)),
                            Text(['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'][_now.month - 1], style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                            Text('  •  ', style: TextStyle(color: gold.withOpacity(0.8), fontSize: 13)),
                            Text('${_now.year}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.04)]),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: gold.withOpacity(0.35), width: 1),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 10))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [goldLight, gold, Color(0xFF9A7B4A)]),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: gold.withOpacity(0.5), blurRadius: 18, offset: const Offset(0, 5))],
                          ),
                          child: const Center(child: Text('F', style: TextStyle(color: Color(0xFF0F3D3A), fontSize: 28, fontWeight: FontWeight.w900))),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                            SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(width: 22, child: Divider(color: gold, thickness: 1.2)),
                                SizedBox(width: 8),
                                Text('إدارة المحل', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2.2)),
                                SizedBox(width: 8),
                                SizedBox(width: 22, child: Divider(color: gold, thickness: 1.2)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.translationValues(_wrong ? 6 : 0, 0, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: i < pin.length ? 16 : 12,
                            height: i < pin.length ? 16 : 12,
                            decoration: BoxDecoration(
                              color: _wrong ? Colors.redAccent : (i < pin.length ? gold : Colors.transparent),
                              shape: BoxShape.circle,
                              border: Border.all(color: _wrong ? Colors.redAccent : (i < pin.length ? gold : Colors.white38), width: 1.4),
                              boxShadow: i < pin.length ? [BoxShadow(color: gold.withOpacity(0.4), blurRadius: 10)] : null,
                            ),
                          )),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _row([_KeyData('1',''), _KeyData('2','ABC'), _KeyData('3','DEF')]),
                      _row([_KeyData('4','GHI'), _KeyData('5','JKL'), _KeyData('6','MNO')]),
                      _row([_KeyData('7','PQRS'), _KeyData('8','TUV'), _KeyData('9','WXYZ')]),
                      // الصف الأخير مظبوط - مفيش فراغ
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _keyButton(label: '0', sub: '+', onTap: () => _onKey('0')),
                          _keyButton(icon: Icons.backspace_outlined, onTap: () => _onKey('back')),
                        ],
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      GestureDetector(
                        onTap: _bio,
                        child: AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) {
                            return Container(
                              width: 74, height: 74,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: [gold.withOpacity(0.25), Colors.white.withOpacity(0.05)]),
                                border: Border.all(color: gold.withOpacity(0.7 - _pulse.value * 0.3), width: 1.5),
                                boxShadow: [
                                  BoxShadow(color: gold.withOpacity(0.3 * (1 - _pulse.value)), blurRadius: 32, spreadRadius: 6 + _pulse.value * 10),
                                  BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6)),
                                ],
                              ),
                              child: const Icon(Icons.fingerprint, color: goldLight, size: 36),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(width: 110, height: 3.5, decoration: BoxDecoration(color: gold.withOpacity(0.4), borderRadius: BorderRadius.circular(10))),
                    ],
                  ),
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
      width: 82, height: 82, margin: const EdgeInsets.all(4),
      child: Material(
        color: Colors.white.withOpacity(0.10),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: gold.withOpacity(0.3),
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
