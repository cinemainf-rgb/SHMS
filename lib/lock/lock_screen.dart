import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  // غير الرقم من هنا بس
  static const String correctPin = '1234';
  final LocalAuthentication _auth = LocalAuthentication();

  String pin = "";
  bool _wrong = false;
  int _tries = 0;
  DateTime? _lockedUntil;
  Timer? _clockTimer;
  Timer? _wrongTimer;
  final ValueNotifier<DateTime> _timeNotifier = ValueNotifier(DateTime.now());

  late AnimationController _pulse;
  late AnimationController _fade;
  late AnimationController _shake;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _startClock();
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) _timeNotifier.value = DateTime.now();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _clockTimer?.cancel();
      _pulse.stop();
    }
    if (state == AppLifecycleState.resumed) {
      _startClock();
      _pulse.repeat();
      _timeNotifier.value = DateTime.now();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    _fade.dispose();
    _shake.dispose();
    _clockTimer?.cancel();
    _wrongTimer?.cancel();
    _timeNotifier.dispose();
    super.dispose();
  }

  Future<void> _bio() async {
    if (_isLocked) return;
    try {
      final can = await _auth.canCheckBiometrics;
      if (!can) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('البصمة مش متاحة على الجهاز ده')));
        return;
      }
      final ok = await _auth.authenticate(localizedReason: " ", options: const AuthenticationOptions(biometricOnly: true));
      if (ok && mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('البصمة مشتغلتش: $e')));
    }
  }

  bool get _isLocked => _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);

  void _onKey(String t) {
    if (_isLocked) return;
    HapticFeedback.lightImpact();
    if (t == 'back') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    if (pin.length < 4) setState(() => pin += t);
    if (pin.length == 4) {
      if (pin == correctPin) {
        HapticFeedback.mediumImpact();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
      } else {
        HapticFeedback.heavyImpact();
        _tries++;
        setState(() => _wrong = true);
        _shake.forward(from: 0);
        _wrongTimer?.cancel();
        _wrongTimer = Timer(const Duration(milliseconds: 500), () {
          if (mounted) setState(() { pin = ""; _wrong = false; });
        });
        if (_tries >= 5) {
          setState(() => _lockedUntil = DateTime.now().add(const Duration(seconds: 30)));
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('5 محاولات غلط - استنى 30 ثانية')));
        }
      }
    }
  }

  String _timeText(DateTime n) {
    final h = n.hour > 12 ? n.hour - 12 : (n.hour == 0 ? 12 : n.hour);
    final ampm = n.hour < 12 ? 'ص' : 'م';
    return '$h:${n.minute.toString().padLeft(2, '0')} $ampm';
  }

  String _greeting(DateTime n) {
    final h = n.hour;
    if (h >= 5 && h < 12) return 'صباح الفل';
    if (h >= 12 && h < 17) return 'نهارك سعيد';
    if (h >= 17 && h < 21) return 'مساء الفل';
    return 'ليلة سعيدة';
  }

  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);
  static const Color deepGreen = Color(0xFF0F3D3A);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final keySize = (w / 4.6).clamp(68.0, 84.0);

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
          Positioned(top: -40, right: -40, child: _glow(180, gold.withValues(alpha: 0.18))),
          Positioned(bottom: 140, left: -70, child: _glow(240, deepGreen.withValues(alpha: 0.5))),

          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ValueListenableBuilder<DateTime>(
                    valueListenable: _timeNotifier,
                    builder: (_, now, __) => Column(
                      children: [
                        Text(_greeting(now), style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Text(_timeText(now), style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w200, height: 1)),
                        const SizedBox(height: 6),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${now.day}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                              Text('  •  ', style: TextStyle(color: gold.withValues(alpha: 0.8), fontSize: 13)),
                              Text(['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'][now.month - 1], style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                              Text('  •  ', style: TextStyle(color: gold.withValues(alpha: 0.8), fontSize: 13)),
                              Text('${now.year}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.04)]),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: gold.withValues(alpha: 0.35)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [goldLight, gold, Color(0xFF9A7B4A)]),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: gold.withValues(alpha: 0.5), blurRadius: 18, offset: const Offset(0, 5))],
                          ),
                          child: const Center(child: Text('F', style: TextStyle(color: Color(0xFF0F3D3A), fontSize: 28, fontWeight: FontWeight.w900))),
                        ),
                        const SizedBox(width: 14),
                        const Column(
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
                      AnimatedBuilder(
                        animation: _shake,
                        builder: (_, child) {
                          final offset = _shake.value < 0.5 ? _shake.value * 12 - 6 : (1 - _shake.value) * 12 - 6;
                          return Transform.translate(offset: Offset(_wrong ? offset : 0, 0), child: child);
                        },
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
                              boxShadow: i < pin.length ? [BoxShadow(color: gold.withValues(alpha: 0.4), blurRadius: 10)] : null,
                            ),
                          )),
                        ),
                      ),
                      if (_isLocked) Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('مقفول 30 ثانية - ${_tries} محاولات غلط', style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                      ),
                      const SizedBox(height: 16),
                      _row([_KeyData('1',''), _KeyData('2','ABC'), _KeyData('3','DEF')], keySize),
                      _row([_KeyData('4','GHI'), _KeyData('5','JKL'), _KeyData('6','MNO')], keySize),
                      _row([_KeyData('7','PQRS'), _KeyData('8','TUV'), _KeyData('9','WXYZ')], keySize),
                      // الصف الأخير الصح - 3 زراير، الـ 0 تحت الـ 8
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _fingerButton(keySize),
                          _keyButton(label: '0', sub: '+', size: keySize, onTap: () => _onKey('0')),
                          _keyButton(icon: Icons.backspace_outlined, size: keySize, onTap: () => _onKey('back')),
                        ],
                      ),
                    ],
                  ),

                  Container(width: 110, height: 3.5, decoration: BoxDecoration(color: gold.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(10))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double s, Color c) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c));

  Widget _row(List<_KeyData> keys, double size) => Row(mainAxisAlignment: MainAxisAlignment.center, children: keys.map((k) => _keyButton(label: k.label, sub: k.sub, size: size, onTap: () => _onKey(k.label))).toList());

  Widget _keyButton({String? label, String? sub, IconData? icon, required double size, required VoidCallback onTap}) {
    return Semantics(
      label: label != null ? 'زر $label' : 'مسح',
      child: Container(
        width: size, height: size, margin: const EdgeInsets.all(4),
        child: Material(
          color: Colors.white.withValues(alpha: 0.10),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: gold.withValues(alpha: 0.3),
            onTap: onTap,
            child: Center(
              child: label != null
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(label, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500, height: 1)),
                      if (sub != null && sub.isNotEmpty) Text(sub, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9, letterSpacing: 2, height: 1.4)),
                    ])
                  : Icon(icon, color: Colors.white, size: 26),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fingerButton(double size) {
    return Semantics(
      label: 'فتح بالبصمة',
      child: Container(
        width: size, height: size, margin: const EdgeInsets.all(4),
        child: Material(
          color: gold.withValues(alpha: 0.18),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _bio,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Icon(Icons.fingerprint, color: goldLight, size: 30 + _pulse.value * 2),
            ),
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
