import 'package:shared_preferences/shared_preferences.dart';

class Operation {
  final String time;
  final String date;
  final String title;
  final double amount;
  Operation(this.time, this.date, this.title, this.amount);
}

class Debt {
  final String name;
  final double amount;
  final String date;
  Debt(this.name, this.amount, this.date);
}

class AppData {
  static double cash = 0;
  static double todaySales = 0;
  static double todayProfit = 0;
  static double todayExpenses = 0;
  static double debts = 0;
  static double walletsBalance = 0;
  static double totalAssets = 0;
  static int dueDebtsCount = 0;
  static int lowStockCount = 0;
  static int maintenanceCount = 0;
  static int todayOperations = 0;
  static bool hideBalances = false;
  static bool isLoaded = false;

  static List<Operation> operations = [];
  static List<Debt> debtsList = [];

  static double get netToday => todayProfit - todayExpenses;

  // تحميل من قاعدة البيانات الحقيقية
  static Future<void> load() async {
    if (isLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    bool firstRun = prefs.getBool('firstRun') ?? true;

    if (firstRun) {
      // أول مرة بس - حط أرقامك الحقيقية هنا مرة واحدة
      cash = 8500;
      todaySales = 0;
      todayProfit = 0;
      todayExpenses = 0;
      debts = 1200;
      walletsBalance = 32500;
      totalAssets = 52300;
      dueDebtsCount = 3;
      lowStockCount = 2;
      maintenanceCount = 1;
      todayOperations = 0;

      // ديون أول مرة
      debtsList = [
        Debt('أحمد', 500, '23/11'),
        Debt('محمد', 400, '22/11'),
        Debt('علي', 300, '21/11'),
      ];

      // عمليات أول مرة - فاضية عشان لسه مبيعتش النهاردة
      operations = [];

      await prefs.setBool('firstRun', false);
      await save();
    } else {
      cash = prefs.getDouble('cash') ?? 0;
      todaySales = prefs.getDouble('todaySales') ?? 0;
      todayProfit = prefs.getDouble('todayProfit') ?? 0;
      todayExpenses = prefs.getDouble('todayExpenses') ?? 0;
      debts = prefs.getDouble('debts') ?? 0;
      walletsBalance = prefs.getDouble('walletsBalance') ?? 0;
      totalAssets = prefs.getDouble('totalAssets') ?? 0;
      dueDebtsCount = prefs.getInt('dueDebtsCount') ?? 0;
      lowStockCount = prefs.getInt('lowStockCount') ?? 0;
      maintenanceCount = prefs.getInt('maintenanceCount') ?? 0;
      todayOperations = prefs.getInt('todayOperations') ?? 0;
    }
    isLoaded = true;
  }

  // حفظ في قاعدة البيانات الحقيقية
  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('cash', cash);
    await prefs.setDouble('todaySales', todaySales);
    await prefs.setDouble('todayProfit', todayProfit);
    await prefs.setDouble('todayExpenses', todayExpenses);
    await prefs.setDouble('debts', debts);
    await prefs.setDouble('walletsBalance', walletsBalance);
    await prefs.setDouble('totalAssets', totalAssets);
    await prefs.setInt('dueDebtsCount', dueDebtsCount);
    await prefs.setInt('lowStockCount', lowStockCount);
    await prefs.setInt('maintenanceCount', maintenanceCount);
    await prefs.setInt('todayOperations', todayOperations);
  }

  static Future<void> addOperation(String title, double amount) async {
    operations.insert(0, Operation('07:45 م', '23/11', title, amount));
    if (amount > 0) {
      cash += amount;
      todaySales += amount;
    } else {
      cash += amount;
      todayExpenses += -amount;
    }
    todayOperations++;
    totalAssets = cash + walletsBalance;
    await save();
  }

  static Map<String, double> closeDay(double actualCash) {
    double expected = cash;
    double diff = actualCash - expected;
    return {'expected': expected, 'actual': actualCash, 'diff': diff};
  }
}
