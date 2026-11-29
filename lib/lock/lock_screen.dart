import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../dashboard/dashboard_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  String pin = "";
  String _savedPinHash = "";
  bool _isSettingPin = false;
  String _firstPin = "";
  bool _isConfirmStep = false;
  bool _wrong = false;
  bool _isLoading = false;
  bool _isLoadingData = true;
  bool _successGlow = false;
  Timer? _idleTimer;
  String _message = "جاري التحميل...";
  int _wrongTries = 0;
  int _lockSecondsLeft = 0;
  Timer? _lockTimer;
  Timer? _clockTimer;
  
  late AnimationController _pulse;
  late AnimationController _fade;
  late AnimationController _shake;
  late Animation<double> _shakeAnim;
  DateTime _now = DateTime.now();
  
  static const Color deepGreen = Color(0xFF0F3D3A);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String _hashPin(String p) => sha256.convert(utf8.encode(p)).toString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 0.0), weight: 1),
    ]).animate(_shake);
    _startClock();
    _loadPin();
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (_isSettingPin) return;
    _idleTimer = Timer(const Duration(seconds: 15), () {
      if (mounted && pin.isNotEmpty && !_isLoading) {
        setState(() { pin = ""; _message = "ادخل الرقم السري أو استخدم البصمة"; });
      }
    });
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (mounted) setState(() => pin = "");
      _clockTimer?.cancel();
      _pulse.stop();
    }
    if (state == AppLifecycleState.resumed) {
      _startClock();
      _pulse.repeat();
    }
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    var saved = prefs.getString('fz_pin');
    final lockedUntil = prefs.getInt('fz_locked_until') ?? 0;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    
    // Migrating old plain text PIN to hash
    if (saved != null && saved.isNotEmpty && saved.length != 64) {
      final h = _hashPin(saved);
      await prefs.setString('fz_pin', h);
      saved = h;
    }
    
    if (!mounted) return;
    setState(() {
      _isLoadingData = false;
      if (saved == null || saved.isEmpty) {
        _isSettingPin = true;
        _message = "قم بإنشاء رقم سري مكون من 4 أرقام";
      } else {
        _savedPinHash = saved;
        _isSettingPin = false;
        _message = "ادخل الرقم السري أو استخدم البصمة";
      }
    });
    
    if (lockedUntil > nowMs) {
      final remaining = ((lockedUntil - nowMs) / 1000).ceil();
      _startLockoutTimer(remaining);
    }
  }

  Future<void> _savePin(String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fz_pin', _hashPin(newPin));
    await prefs.reload();
    _savedPinHash = _hashPin(newPin);
    _isSettingPin = false;
  }

  Future<void> _clearLockout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fz_locked_until');
  }

  Future<void> _bio() async {
    if (_isLoading || _isSettingPin || _isLoadingData) return;
    try {
      final auth = LocalAuthentication();
      final canCheck = await auth.canCheckBiometrics;
      if (!canCheck) {
        if (mounted) setState(() => _message = "البصمة غير مفعلة على الجهاز");
        return;
      }
      final ok = await auth.authenticate(
        localizedReason: "افتح ببصمتك",
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (ok && mounted) {
        _clearLockout();
        _showSuccessThenGo();
      }
    } catch (e) {
      debugPrint("Bio Error: $e");
      if (mounted) {
        setState(() => _message = "البصمة مش شغالة، حاول تاني");
        HapticFeedback.heavyImpact();
      }
    }
  }

  Future<void> _forgotPin() async {
    if (_isLoading || _isLoadingData || _isSettingPin) return;
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: "أكد ببصمتك لتغيير الرقم السري",
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (ok && mounted) {
        await _clearLockout();
        setState(() {
          _isSettingPin = true;
          _isConfirmStep = false;
          _firstPin = "";
          pin = "";
          _wrongTries = 0;
          _lockSecondsLeft = 0;
          _successGlow = false;
          _message = "قم بإنشاء رقم سري مكون من 4 أرقام";
        });
      }
    } catch (e) {
      debugPrint("Forgot PIN Error: $e");
    }
  }

  void _showSuccessThenGo() {
    setState(() { _successGlow = true; _isLoading = true; _message = "تم التحقق"; });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    });
  }

  Future<void> _startLockoutTimer(int seconds) async {
    _lockTimer?.cancel();
    setState(() {
      _lockSecondsLeft = seconds;
      _message = "تم القفل - حاول بعد $_lockSecondsLeft ثانية";
    });
    final prefs = await SharedPreferences.getInstance();
    final until = DateTime.now().add(Duration(seconds: seconds)).millisecondsSinceEpoch;
    await prefs.setInt('fz_locked_until', until);
    
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _lockSecondsLeft--;
        if (_lockSecondsLeft > 0) {
          _message = "تم القفل - حاول بعد $_lockSecondsLeft ثانية";
        } else {
          _wrongTries = 0;
          _message = _isSettingPin ? "قم بإنشاء رقم سري مكون من 4 أرقام" : "ادخل الرقم السري أو استخدم البصمة";
          t.cancel();
        }
      });
      if (_lockSecondsLeft <= 0) await _clearLockout();
    });
  }

  void _startLockout() => _startLockoutTimer(30);

  void _doShake() {
    _shake.forward(from: 0);
    HapticFeedback.heavyImpact();
  }

  void _onKey(String t) {
    if (_isLoading || _isLoadingData) return;
    _resetIdleTimer();
    
    if (t == 'clearAll') { 
      if (pin.isNotEmpty) setState(() => pin = ""); 
      return; 
    }
    if (_lockSecondsLeft > 0) { HapticFeedback.vibrate(); return; }
    
    HapticFeedback.lightImpact();
    
    if (t == 'back') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    
    if (pin.length < 4) {
      setState(() {
        pin += t;
        if (_isSettingPin) {
          _message = _isConfirmStep ? "أعد إدخال الرقم السري للتأكيد" : "قم بإنشاء رقم سري مكون من 4 أرقام";
        } else {
          _message = "جاري التحقق...";
        }
      });
    }
    
    if (pin.length == 4) {
      if (_isSettingPin) {
        if (!_isConfirmStep) {
          _firstPin = pin;
          setState(() { pin = ""; _isConfirmStep = true; _message = "أعد إدخال الرقم السري للتأكيد"; });
        } else {
          if (pin == _firstPin) {
            _savePin(pin).then((_) { _showSuccessThenGo(); });
          } else {
            setState(() { _wrong = true; _message = "الرقمين مش زي بعض - حاول تاني"; });
            _doShake();
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) setState(() { pin = ""; _wrong = false; _isConfirmStep = false; _message = "قم بإنشاء رقم سري مكون من 4 أرقام"; });
            });
          }
        }
      } else {
        if (_hashPin(pin) == _savedPinHash) {
          _wrongTries = 0;
          _clearLockout();
          _showSuccessThenGo();
        } else {
          _wrongTries++;
          setState(() {
            _wrong = true;
            _message = _wrongTries >= 5 ? "رقم سري غير صحيح - تم القفل" : "رقم سري غير صحيح - حاول تاني";
          });
          _doShake();
          Future.delayed(const Duration(milliseconds: 500), () {
            if (!mounted) return;
            setState(() { pin = ""; _wrong = false; });
            if (_wrongTries >= 5) _startLockout();
          });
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
    _clockTimer?.cancel();
    _lockTimer?.cancel();
    _idleTimer?.cancel();
    super.dispose();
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

  String get _weekday {
    const days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    return days[_now.weekday % 7];
  }

  @override
  Widget build(BuildContext context) {
    final bool isLocked = _lockSecondsLeft > 0;
    
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF123F3B), Color(0xFF0A2A27), Color(0xFF051312)]))),
            Positioned(top: -40, right: -40, child: _glow(180, gold.withOpacity(0.18))),
            Positioned(bottom: 140, left: -70, child: _glow(240, deepGreen.withOpacity(0.5))),
            Positioned(top: 200, left: 30, child: _glow(100, Colors.white.withOpacity(0.04))),
            SafeArea(
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // التاريخ والوقت
                    Column(children: [
                      Text(_greeting, style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const SizedBox(height: 6),
                      Text(_time, style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w200, letterSpacing: 1, height: 1)),
                      const SizedBox(height: 6),
                      Directionality(textDirection: TextDirection.ltr, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(_weekday, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                        Text('  •  ', style: TextStyle(color: gold.withOpacity(0.8), fontSize: 13)),
                        Text('${_now.day}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                        Text('  •  ', style: TextStyle(color: gold.withOpacity(0.8), fontSize: 13)),
                        Text(['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'][_now.month - 1], style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                        Text('  •  ', style: TextStyle(color: gold.withOpacity(0.8), fontSize: 13)),
                        Text('${_now.year}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                      ])),
                    ]),
                    
                    // اللوجو
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.04)]), borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withOpacity(0.35), width: 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 10))]),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [goldLight, gold, Color(0xFF9A7B4A)]), borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: gold.withOpacity(0.5), blurRadius: 18, offset: const Offset(0, 5))]), child: const Center(child: Text('SMS', style: TextStyle(color: Color(0xFF0F3D3A), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5)))),
                        const SizedBox(width: 14),
                        Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                          const Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                          const SizedBox(height: 4),
                          const Text('إدارة المحل والمحاسبة', style: TextStyle(color: gold, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                          const SizedBox(height: 3),
                          const Text('م. شعبان محمد صادق', style: TextStyle(color: Color(0xBFFFFFFF), fontSize: 11, fontWeight: FontWeight.w600)),
                        ]),
                      ]),
                    ),
                    
                    // الكيبورد
                    _isLoadingData
                      ? const CircularProgressIndicator(color: gold)
                      : Column(children: [
                          if (_isSettingPin) ...[
                            const Text("مرحباً بك في Fazlaka Pay", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                          ],
                          AnimatedBuilder(
                            animation: _shakeAnim,
                            builder: (context, child) => Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => AnimatedContainer(duration: const Duration(milliseconds: 180), margin: const EdgeInsets.symmetric(horizontal: 10), width: i < pin.length ? 16 : 12, height: i < pin.length ? 16 : 12, decoration: BoxDecoration(color: _wrong ? Colors.redAccent : (_successGlow ? goldLight : (i < pin.length ? gold : Colors.transparent)), shape: BoxShape.circle, border: Border.all(color: _wrong ? Colors.redAccent : (_successGlow ? goldLight : (i < pin.length ? gold : Colors.white38)), width: 1.4), boxShadow: (_successGlow || i < pin.length) ? [BoxShadow(color: gold.withOpacity(_successGlow ? 0.8 : 0.4), blurRadius: _successGlow ? 18 : 10)] : null)))),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(height: 20, child: Text(_message, textAlign: TextAlign.center, style: TextStyle(color: _wrong || isLocked ? Colors.redAccent : Colors.white.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600))),
                          const SizedBox(height: 8),
                          
                          // الأرقام
                          IgnorePointer(
                            ignoring: isLocked,
                            child: Opacity(
                              opacity: isLocked ? 0.35 : 1.0,
                              child: Column(children: [
                                _row([_KeyData('1'), _KeyData('2'), _KeyData('3')]),
                                _row([_KeyData('4'), _KeyData('5'), _KeyData('6')]),
                                _row([_KeyData('7'), _KeyData('8'), _KeyData('9')]),
                              ]),
                            ),
                          ),
                          
                          // الصف الأخير: مسح - زيرو - بصمة (مثبتين بـ LTR عشان الترتيب ميتقلبش)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              IgnorePointer(
                                ignoring: isLocked,
                                child: Opacity(
                                  opacity: isLocked ? 0.35 : 1.0,
                                  child: _keyButton(icon: Icons.backspace_outlined, onTap: () => _onKey('back'), onLongPress: () { HapticFeedback.mediumImpact(); _onKey('clearAll'); }),
                                ),
                              ),
                              IgnorePointer(
                                ignoring: isLocked,
                                child: Opacity(
                                  opacity: isLocked ? 0.35 : 1.0,
                                  child: _keyButton(label: '0', onTap: () => _onKey('0')),
                                ),
                              ),
                              _fingerprintButton(),
                            ]),
                          ),

                          // 💡 زرار نسيت الرقم السري
                          const SizedBox(height: 8),
                          if (!_isSettingPin && !_isLoadingData)
                            TextButton(
                              onPressed: _forgotPin,
                              style: TextButton.styleFrom(
                                foregroundColor: gold.withOpacity(0.8),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              child: const Text(
                                "نسيت الرقم السري؟",
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            )
                          else
                            const SizedBox(height: 36), // مساحة فارغة بتعادل الزرار عشان الشاشة متهزش
                        ]),
                    
                    // اللودينج أو نسخة التطبيق
                    if (_isLoading)
                      Column(children: [
                        Container(width: 74, height: 74, decoration: const BoxDecoration(shape: BoxShape.circle, color: gold), child: const Icon(Icons.check, color: deepGreen, size: 40)),
                        const SizedBox(height: 10),
                        const Text("جاري فتح البرنامج...", style: TextStyle(color: gold, fontSize: 13, fontWeight: FontWeight.w700)),
                      ])
                    else
                      const Text("FAZLAKA PAY v1.0.0", style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glow(double s, Color c) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c, boxShadow: [BoxShadow(color: c, blurRadius: 60, spreadRadius: 20)]));

  Widget _fingerprintButton() {
    if (_isSettingPin || _isLoadingData) {
      return Container(width: 82, height: 82, margin: const EdgeInsets.all(4));
    }
    return Container(
      width: 82, height: 82, margin: const EdgeInsets.all(4),
      child: Material(
        color: gold.withOpacity(0.18),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: gold.withOpacity(0.3),
          onTap: _bio,
          onLongPress: _forgotPin,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold.withOpacity(0.7 - _pulse.value * 0.3), width: 1.5), boxShadow: [BoxShadow(color: gold.withOpacity(0.25 * (1 - _pulse.value)), blurRadius: 20, spreadRadius: 2)]),
                child: const Center(child: Icon(Icons.fingerprint, color: goldLight, size: 32)),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(List<_KeyData> keys) => Row(mainAxisAlignment: MainAxisAlignment.center, children: keys.map((k) => _keyButton(label: k.label, onTap: () => _onKey(k.label))).toList());
  
  Widget _keyButton({String? label, IconData? icon, required VoidCallback onTap, VoidCallback? onLongPress}) {
    return Container(width: 82, height: 82, margin: const EdgeInsets.all(4), child: Material(color: Colors.white.withOpacity(0.10), shape: const CircleBorder(), clipBehavior: Clip.antiAlias, child: InkWell(customBorder: const CircleBorder(), splashColor: gold.withOpacity(0.3), onTap: onTap, onLongPress: onLongPress, child: Center(child: label != null ? Text(label, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w500)) : Icon(icon, color: Colors.white, size: 26)))));
  }
}

class _KeyData {
  final String label;
  _KeyData(this.label);
}
