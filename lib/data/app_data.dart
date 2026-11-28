import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Operation {
  final String title;
  final double amount;
  final String time;
  String get date => time;
  Operation({required this.title, required this.amount, required this.time});
  Map<String, dynamic> toJson() => {'title': title, 'amount': amount, 'time': time, 'date': time};
  factory Operation.fromJson(Map<String, dynamic> j) => Operation(title: j['title'], amount: (j['amount'] as num).toDouble(), time: j['time'] ?? j['date'] ?? '');
}

class WalletItem {
  String name;
  double balance;
  WalletItem({required this.name, required this.balance});
  Map<String, dynamic> toJson() => {'name': name, 'balance': balance};
  factory WalletItem.fromJson(Map<String, dynamic> j) => WalletItem(name: j['name'], balance: (j['balance'] as num).toDouble());
}

class DebtItem {
  String name;
  double amount;
  String date;
  DebtItem({required this.name, required this.amount, required this.date});
  Map<String, dynamic> toJson() => {'name': name, 'amount': amount, 'date': date};
  factory DebtItem.fromJson(Map<String, dynamic> j) => DebtItem(name: j['name'], amount: (j['amount'] as num).toDouble(), date: j['date']);
}

class AppData {
  static double cash = 8500;
  static bool hideBalances = false;
  static List<Operation> operations = [];

  static List<WalletItem> wallets = [
    WalletItem(name: 'فودافون كاش', balance: 12000),
    WalletItem(name: 'انستا باي', balance: 8000),
    WalletItem(name: 'اورانج كاش', balance: 6500),
    WalletItem(name: 'اتصالات كاش', balance: 6000),
  ];

  static List<DebtItem> debtsList = [
    DebtItem(name: 'أحمد', amount: 500, date: '23/11'),
    DebtItem(name: 'محمد', amount: 400, date: '22/11'),
    DebtItem(name: 'علي', amount: 300, date: '21/11'),
  ];

  static List<DebtItem> get debts => debtsList;
  static set debts(List<DebtItem> v) => debtsList = v;

  static int lowStockCount = 2;
  static int maintenanceCount = 1;

  static double get walletsBalance {
    double s = 0;
    for (var w in wallets) s += w.balance;
    return s;
  }

  static double get totalAssets => cash + walletsBalance + 11300;
  static int get dueDebtsCount => debtsList.length;

  // --- دي اللي كانت ناقصة وبتوقع البناء ---
  static double get todaySales {
    double s = 0;
    for (var o in operations) if (o.amount > 0) s += o.amount;
    return s;
  }

  static double get todayExpenses {
    double s = 0;
    for (var o in operations) if (o.amount < 0) s += -o.amount;
    return s;
  }

  static double get totalDebts {
    double s = 0;
    for (var d in debtsList) s += d.amount;
    return s;
  }

  static double get totalExpenses => todayExpenses;
  static double get totalProfit => todaySales - todayExpenses;
  static double get totalSales => todaySales;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    cash = p.getDouble('cash') ?? 8500;
    hideBalances = p.getBool('hide') ?? false;
    final w = p.getString('wallets');
    if (w != null) {
      try {
        final list = jsonDecode(w) as List;
        wallets = list.map((e) => WalletItem.fromJson(e)).toList();
      } catch (_) {}
    }
    final d = p.getString('debts');
    if (d != null) {
      try {
        final list = jsonDecode(d) as List;
        debtsList = list.map((e) => DebtItem.fromJson(e)).toList();
      } catch (_) {}
    }
    final o = p.getString('operations');
    if (o != null) {
      try {
        final list = jsonDecode(o) as List;
        operations = list.map((e) => Operation.fromJson(e)).toList();
      } catch (_) {}
    }
  }

  static Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('cash', cash);
    await p.setBool('hide', hideBalances);
    await p.setString('wallets', jsonEncode(wallets.map((e) => e.toJson()).toList()));
    await p.setString('debts', jsonEncode(debtsList.map((e) => e.toJson()).toList()));
    await p.setString('operations', jsonEncode(operations.map((e) => e.toJson()).toList()));
  }

  static Future<void> addOperation(String title, double amount) async {
    operations.insert(0, Operation(title: title, amount: amount, time: 'الآن'));
    await save();
  }

  static Future<void> addDebt(String name, double amount, String date) async {
    debtsList.add(DebtItem(name: name, amount: amount, date: date));
    await save();
  }

  static Future<void> deleteDebt(int index) async {
    if (index >= 0 && index < debtsList.length) debtsList.removeAt(index);
    await save();
  }

  static Future<void> addWallet(String name, double balance) async {
    wallets.add(WalletItem(name: name, balance: balance));
    await save();
  }

  static Future<void> deleteWallet(int index) async {
    wallets.removeAt(index);
    await save();
  }

  static Map<String, dynamic> closeDay(double actual) {
    double expected = cash;
    return {'expected': expected, 'actual': actual, 'diff': actual - expected};
  }
}
