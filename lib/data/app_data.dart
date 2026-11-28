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
