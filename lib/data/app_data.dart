class Operation {
  final String date;
  final String title;
  final double amount;
  Operation(this.date, this.title, this.amount);
}

class Debt {
  final String name;
  final double amount;
  final String date;
  Debt(this.name, this.amount, this.date);
}

class AppData {
  static double cash = 8500;
  static double todaySales = 2500;
  static double todayProfit = 800;
  static double debts = 1200;
  static double walletsBalance = 32500;
  static double totalAssets = 52300;
  static int dueDebtsCount = 3;
  static int lowStockCount = 2;
  static int maintenanceCount = 1;
  static int todayOperations = 17;

  static List<Operation> operations = [
    Operation('23/11', 'بيع شاحن', 180),
    Operation('23/11', 'شحن فوري', 500),
    Operation('23/11', 'مصروف كهرباء', -150),
  ];

  static List<Debt> debtsList = [
    Debt('أحمد', 500, '23/11'),
    Debt('محمد', 400, '22/11'),
    Debt('علي', 300, '21/11'),
  ];

  static void addOperation(String title, double amount) {
    operations.insert(0, Operation('23/11', title, amount));
    if (amount > 0) {
      cash += amount;
      todaySales += amount;
    } else {
      cash += amount;
    }
    todayOperations++;
  }

  static Map<String, double> closeDay(double actualCash) {
    double expected = cash;
    double diff = actualCash - expected;
    return {'expected': expected, 'actual': actualCash, 'diff': diff};
  }
}
