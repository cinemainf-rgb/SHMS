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
    } catch (_) {}
  }

  void _showSuccessThenGo() {
    setState(() { _isLoading = true; _message = "تم التحقق"; });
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
    super.dispose();
  }

  String get _time {
    final h = _now.hour > 12 ? _now.hour - 12 : (_now.hour == 0
