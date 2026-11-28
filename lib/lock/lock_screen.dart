import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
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
  static const String _pinHash = '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4';
  static const int kMaxTries = 5;
  static const int kLockoutSeconds = 30;
  static const Duration kShakeDuration = Duration(milliseconds: 450);

  final LocalAuthentication _auth = LocalAuthentication();
  String pin = "";
  bool _wrong = false;
  bool _navigating = false;
  int _tries = 0;
  DateTime? _lockedUntil;
  Timer? _lockTimer;
  Timer? _clockTimer;
  Timer? _wrongTimer;
  Timer? _bioMsgTimer;
  String? _bioMsg;
  final ValueNotifier<DateTime> _timeNotifier = ValueNotifier(DateTime.now());

  late AnimationController _pulse;
  late AnimationController _fade;
  late AnimationController _shake;
  late final TweenSequence<double> _shakeSeq = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10.0, end: 6.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
  ]);

  String _hashPin(String p) => sha256.convert(utf8.encode(p)).toString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    _shake = AnimationController(vsync: this, duration: kShakeDuration);
    _startClock();
  }

  void _startClock() {
    _clockTimer?.cancel();
    final now = DateTime.now();
    final untilNextMinute = Duration(seconds: 60 - now.second + 1, milliseconds: 1000 - now.millisecond);
    _clockTimer = Timer(untilNextMinute, () {
      if (mounted) _timeNotifier.value = DateTime.now();
      _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (mounted) _timeNotifier.value = DateTime.now();
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      setState(() => pin = "");
      _clockTimer?.cancel();
      _lockTimer?.cancel();
      _pulse.stop();
    }
    if (state == AppLifecycleState.resumed) {
      _startClock();
      _pulse.repeat();
      _timeNotifier.value = DateTime.now();
      if (_lockedUntil != null) {
        if (DateTime.now().isAfter(_lockedUntil!)) {
          setState(() { _lockedUntil = null; _tries = 0; });
        } else {
          _startLockTimer();
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    _fade.dispose();
    _shake.dispose();
    _lockTimer?.cancel();
    _clockTimer?.cancel();
    _wrongTimer?.cancel();
    _bioMsgTimer?.cancel();
    _timeNotifier.dispose();
    super.dispose();
  }

  bool get _isLocked => _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);
  int get _lockLeft => _lockedUntil == null ? 0 : ((_lockedUntil!.difference(DateTime.now()).inMilliseconds / 1000).ceil()).clamp(0, kLockoutSeconds);

  void _goHome() {
    if (_navigating) return;
    if (!mounted) return;
    _navigating = true;
    try {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } catch (e) {
      _navigating = false;
      debugPrint('nav error: $e');
    }
  }

  void _startLockout() {
    setState(() => _lockedUntil = DateTime.now().add(const Duration(seconds: kLockoutSeconds)));
    _startLockTimer();
  }

  void _startLockTimer() {
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      if (_lockedUntil == null || DateTime.now().isAfter(_lockedUntil!)) {
        t.cancel();
        setState(() { _lockedUntil = null; _tries = 0; });
      } else {
        setState(() {});
      }
    });
  }

  void _showBioMsg(String msg) {
    setState(() => _bioMsg = msg);
    _bioMsgTimer?.cancel();
    _bioMsgTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _bioMsg = null);
    });
  }

  Future<void> _bio() async {
    if (_navigating) return;
    try {
      final supported = await _auth.isDeviceSupported();
      final available = await _auth.getAvailableBiometrics();
      if (!mounted) return;
      if (!supported || available.isEmpty) {
        HapticFeedback.mediumImpact();
        _showBioMsg('مفيش بصمة متسجلة');
        return;
      }
      final ok = await _auth.authenticate(
        localizedReason: "افتح ببصمتك",
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (!mounted) return;
      if (ok) {
        _goHome();
      } else {
        HapticFeedback.mediumImpact();
        _showBioMsg('البصمة مش مطابقة');
      }
    } catch (e) {
      debugPrint('bio error: $e');
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _showBioMsg('البصمة مش شغالة، حاول تاني');
    }
  }

  void _onKey(String t) {
    if (_isLocked || _wrong) return;
    HapticFeedback.lightImpact();
    if (t == 'back') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    if (pin.length < 4) setState(() => pin += t);
    if (pin.length == 4) {
      if (_hashPin(pin) == _pinHash) {
        HapticFeedback.mediumImpact();
        _goHome();
      } else {
        HapticFeedback.heavyImpact();
        _tries++;
        setState(() => _wrong = true);
        _shake.forward(from: 0);
        _wrongTimer?.cancel();
        _wrongTimer = Timer(kShakeDuration, () {
          if (mounted) setState(() { pin = ""; _wrong = false; });
        });
        if (_tries >= kMaxTries) {
          _startLockout();
        }
      }
    }
  }

  String _timeText(DateTime n) {
    final h = n.hour > 12 ? n.hour - 12 : (n.hour == 0 ? 12 : n.hour);
    final ampm = n.hour < 12 ? 'ص' : 'م';
    return '$h:${n.minute.toString().padLeft(2, '0')} $ampm';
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
          Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF123F3B), Color(0xFF0A2A27), Color(0xFF051312)]))),
          Positioned(top: -40, right: -40, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [gold.withValues(alpha: 0.22), Colors.transparent])))),
          Positioned(bottom: 140, left: -70, child: Container(width: 240, height: 240, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [deepGreen.withValues(alpha: 0.5), Colors.transparent])))),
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
                    decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.04)]), borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withValues(alpha: 0.35)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10))]),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [goldLight, gold, Color(0xFF9A7B4A)]), borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: gold.withValues(alpha: 0.5), blurRadius: 18, offset: const Offset(0, 5))]), child: const Center(child: Text('F', style: TextStyle(color: Color(0xFF0F3D3A), fontSize: 28, fontWeight: FontWeight.w900)))),
                        const SizedBox(width: 14),
                        const Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      AnimatedBuilder(
                        animation: _shake,
                        builder: (_, child) => Transform.translate(offset: Offset(_wrong ? _shakeSeq.evaluate(_shake) : 0, 0), child: child),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => AnimatedContainer(duration: const Duration(milliseconds: 180), margin: const EdgeInsets.symmetric(horizontal: 10), width: i < pin.length ? 16 : 12, height: i < pin.length ? 16 : 12, decoration: BoxDecoration(color: _wrong ? Colors.redAccent : (i < pin.length ? gold : Colors.transparent), shape: BoxShape.circle, border: Border.all(color: _wrong ? Colors.redAccent : (i < pin.length ? gold : Colors.white38), width: 1.4), boxShadow: i < pin.length ? [BoxShadow(color: gold.withValues(alpha: 0.4), blurRadius: 10)] : null)))),
                      ),
                      if (_isLocked)
                        Padding(padding: const EdgeInsets.only(top: 10), child: Text('الرقم مقفول $_lockLeft ثانية • جرّب البصمة', style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12)))
                      else if (_bioMsg != null)
                        Padding(padding: const EdgeInsets.only(top: 10), child: Text(_bioMsg!, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12)))
                      else
                        const SizedBox(height: 22),
                      const SizedBox(height: 6),
                      // 1-9 باهتين وقت القفل
                      IgnorePointer(
                        ignoring: _isLocked,
                        child: Opacity(
                          opacity: _isLocked ? 0.4 : 1.0,
                          child: Column(
                            children: [
                              _row([_KeyData('1',''), _KeyData('2','ABC'), _KeyData('3','DEF')], keySize),
                              _row([_KeyData('4','GHI'), _KeyData('5','JKL'), _KeyData('6','MNO')], keySize),
                              _row([_KeyData('7','PQRS'), _KeyData('8','TUV'), _KeyData('9','WXYZ')], keySize),
                            ],
                          ),
                        ),
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        // البصمة بس هي اللي منورة - بره الـ Opacity
                        _fingerButton(keySize),
                        // 0 و backspace في Opacity منفصل + IgnorePointer - باهتين وميطلعش ripple
                        IgnorePointer(
                          ignoring: _isLocked,
                          child: Opacity(
                            opacity: _isLocked ? 0.4 : 1.0,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _keyButton(label: '0', sub: '+', size: keySize, onTap: () => _onKey('0')),
                                _keyButton(icon: Icons.backspace_outlined, size: keySize, onTap: () => _onKey('back')),
                              ],
                            ),
                          ),
                        ),
                      ]),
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

  Widget _row(List<_KeyData> keys, double size) => Row(mainAxisAlignment: MainAxisAlignment.center, children: keys.map((k) => _keyButton(label: k.label, sub: k.sub, size: size, onTap: () => _onKey(k.label))).toList());

  Widget _keyButton({String? label, String? sub, IconData? icon, required double size, required VoidCallback onTap}) {
    return Semantics(
      label: label != null ? 'زر $label' : 'مسح',
      child: Container(width: size, height: size, margin: const EdgeInsets.all(4), child: Material(color: Colors.white.withValues(alpha: 0.10), shape: const CircleBorder(), clipBehavior: Clip.antiAlias, child: InkWell(customBorder: const CircleBorder(), splashColor: gold.withValues(alpha: 0.3), onTap: onTap, child: Center(child: label != null ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(label, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500, height: 1)), if (sub != null && sub.isNotEmpty) Text(sub, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9, letterSpacing: 2, height: 1.4))]) : Icon(icon, color: Colors.white, size: 26))))),
    );
  }

  Widget _fingerButton(double size) {
    return Semantics(label: 'فتح بالبصمة', child: Container(width: size, height: size, margin: const EdgeInsets.all(4), child: Material(color: gold.withValues(alpha: 0.18), shape: const CircleBorder(), clipBehavior: Clip.antiAlias, child: InkWell(customBorder: const CircleBorder(), onTap: _bio, child: AnimatedBuilder(animation: _pulse, builder: (_, __) => Icon(Icons.fingerprint, color: goldLight, size: 30 + _pulse.value * 2))))));
  }
}

class _KeyData {
  final String label; final String sub;
  _KeyData(this.label, this.sub);
}
