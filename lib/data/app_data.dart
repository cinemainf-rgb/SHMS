import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WalletOp {
  String id; String walletId; bool isIn; double amount; double fee; String note; String toNumber; String date; String time; int opNumber;
  WalletOp({required this.id, required this.walletId, required this.isIn, required this.amount, required this.fee, required this.note, required this.toNumber, required this.date, required this.time, required this.opNumber});
  double get total => amount + fee;
  Map<String,dynamic> toJson() => {'id':id,'walletId':walletId,'isIn':isIn,'amount':amount,'fee':fee,'note':note,'toNumber':toNumber,'date':date,'time':time,'opNumber':opNumber};
  factory WalletOp.fromJson(Map<String,dynamic> j) => WalletOp(id:j['id'], walletId:j['walletId'], isIn:j['isIn'], amount:(j['amount'] as num).toDouble(), fee:((j['fee']??0) as num).toDouble(), note:j['note'], toNumber:j['toNumber']??'', date:j['date'], time:j['time'], opNumber:(j['opNumber']??1000 as num).toInt());
}

class Wallet {
  String id; String name; String type; String phone; double balance; double limit; double used; String monthKey;
  Wallet({required this.id, required this.name, required this.type, required this.phone, required this.balance, required this.limit, required this.used, required this.monthKey});
  bool get hasLimit => limit > 0;
  double get remaining => hasLimit ? limit - used : 999999999;
  Map<String,dynamic> toJson() => {'id':id,'name':name,'type':type,'phone':phone,'balance':balance,'limit':limit,'used':used,'monthKey':monthKey};
  factory Wallet.fromJson(Map<String,dynamic> j) => Wallet(id:j['id'], name:j['name'], type:j['type'], phone:j['phone'], balance:(j['balance'] as num).toDouble(), limit:(j['limit'] as num).toDouble(), used:(j['used'] as num).toDouble(), monthKey:j['monthKey']);
}

class StockItem {
  String id; String name; double buyPrice; double sellPrice; int qty; String barcode; // <-- ضفنا الباركود هنا
  StockItem({required this.id, required this.name, required this.buyPrice, required this.sellPrice, required this.qty, this.barcode = ''});
  double get value => buyPrice * qty;
  double get profitPerOne => sellPrice - buyPrice;
  Map<String,dynamic> toJson() => {'id':id,'name':name,'buyPrice':buyPrice,'sellPrice':sellPrice,'qty':qty, 'barcode': barcode};
  factory StockItem.fromJson(Map<String,dynamic> j) => StockItem(id:j['id'], name:j['name'], buyPrice:(j['buyPrice'] as num).toDouble(), sellPrice:(j['sellPrice'] as num).toDouble(), qty:(j['qty'] as num).toInt(), barcode: j['barcode'] ?? '');
}

class Debt {
  String id; String name; double total; double paid; String date; String dueDate; String note;
  Debt({required this.id, required this.name, required this.total, required this.paid, required this.date, required this.dueDate, required this.note});
  double get remaining => total - paid;
  bool get isPaid => remaining <= 0;
  Map<String,dynamic> toJson() => {'id':id,'name':name,'total':total,'paid':paid,'date':date,'dueDate':dueDate,'note':note};
  factory Debt.fromJson(Map<String,dynamic> j) => Debt(id:j['id'], name:j['name'], total:(j['total'] as num).toDouble(), paid:(j['paid'] as num).toDouble(), date:j['date'], dueDate:j['dueDate'], note:j['note']);
}

class Expense {
  String id; String type; double amount; String date; String time; String note; String payFrom;
  Expense({required this.id, required this.type, required this.amount, required this.date, required this.time, required this.note, required this.payFrom});
  Map<String,dynamic> toJson() => {'id':id,'type':type,'amount':amount,'date':date,'time':time,'note':note,'payFrom':payFrom};
  factory Expense.fromJson(Map<String,dynamic> j) => Expense(id:j['id'], type:j['type'], amount:(j['amount'] as num).toDouble(), date:j['date'], time:j['time'], note:j['note'], payFrom:j['payFrom']);
}

class MaintenanceItem {
  String id; String device; String owner; String problem; double cost; double paid; String status; String date;
  MaintenanceItem({required this.id, required this.device, required this.owner, required this.problem, required this.cost, required this.paid, required this.status, required this.date});
  double get remaining => cost - paid;
  Map<String,dynamic> toJson() => {'id':id,'device':device,'owner':owner,'problem':problem,'cost':cost,'paid':paid,'status':status,'date':date};
  factory MaintenanceItem.fromJson(Map<String,dynamic> j) => MaintenanceItem(id:j['id'], device:j['device'], owner:j['owner'], problem:j['problem'], cost:(j['cost'] as num).toDouble(), paid:(j['paid'] as num).toDouble(), status:j['status'], date:j['date']);
}

class Machine {
  String id; String name; double balance; double totalCommission;
  Machine({required this.id, required this.name, required this.balance, required this.totalCommission});
  Map<String,dynamic> toJson() => {'id':id,'name':name,'balance':balance,'totalCommission':totalCommission};
  factory Machine.fromJson(Map<String,dynamic> j) => Machine(id:j['id'], name:j['name'], balance:(j['balance'] as num).toDouble(), totalCommission:(j['totalCommission'] as num).toDouble());
}

class MachineOp {
  String id; String machineId; String service; double amount; double commission; String number; String date; String time; int opNumber;
  MachineOp({required this.id, required this.machineId, required this.service, required this.amount, required this.commission, required this.number, required this.date, required this.time, required this.opNumber});
  double get total => amount + commission;
  Map<String,dynamic> toJson() => {'id':id,'machineId':machineId,'service':service,'amount':amount,'commission':commission,'number':number,'date':date,'time':time,'opNumber':opNumber};
  factory MachineOp.fromJson(Map<String,dynamic> j) => MachineOp(id:j['id'], machineId:j['machineId'], service:j['service'], amount:(j['amount'] as num).toDouble(), commission:(j['commission'] as num).toDouble(), number:j['number'], date:j['date'], time:j['time'], opNumber:(j['opNumber'] as num).toInt());
}

class Sale {
  String id; String productName; double sellPrice; double buyPrice; int qty; double total; double profit; String payTo; String date; String time; int opNumber; bool isFloating; String note;
  Sale({required this.id, required this.productName, required this.sellPrice, required this.buyPrice, required this.qty, required this.total, required this.profit, required this.payTo, required this.date, required this.time, required this.opNumber, required this.isFloating, required this.note});
  Map<String,dynamic> toJson() => {'id':id,'productName':productName,'sellPrice':sellPrice,'buyPrice':buyPrice,'qty':qty,'total':total,'profit':profit,'payTo':payTo,'date':date,'time':time,'opNumber':opNumber,'isFloating':isFloating,'note':note};
  factory Sale.fromJson(Map<String,dynamic> j) => Sale(id:j['id'], productName:j['productName'], sellPrice:(j['sellPrice'] as num).toDouble(), buyPrice:(j['buyPrice'] as num).toDouble(), qty:(j['qty'] as num).toInt(), total:(j['total'] as num).toDouble(), profit:(j['profit'] as num).toDouble(), payTo:j['payTo'], date:j['date'], time:j['time'], opNumber:(j['opNumber'] as num).toInt(), isFloating:j['isFloating'], note:j['note']);
}

class Op { String title; double amount; String time; String date; Op(this.title, this.amount, this.time, this.date); }

class AppData {
  static double cash = 8500;
  static bool hideBalances = false;
  static List<Wallet> wallets = [];
  static List<WalletOp> walletOps = [];
  static List<StockItem> stock = [];
  static List<Debt> debts = [];
  static List<Expense> expenses = [];
  static List<MaintenanceItem> maintenances = [];
  static List<Machine> machines = [];
  static List<MachineOp> machineOps = [];
  static List<Sale> sales = [];
  static List<Op> operations = [];
  static int lastOpNumber = 1000;

  static String currentMonthKey() { final now = DateTime.now(); return '${now.year}-${now.month}'; }
  static double get walletsBalance => wallets.fold(0.0, (s,w)=>s+w.balance);
  static double get stockValue => stock.fold(0.0, (s,e)=>s+e.value);
  static double get totalAssets => cash + walletsBalance + stockValue;
  static int get lowStockCount => stock.where((e)=>e.qty <= 2).length;
  static int get dueDebtsCount => debts.where((e)=>!e.isPaid).length;
  static int get maintenanceCount => maintenances.where((e)=>e.status != 'تم').length;
  static double get totalDebts => debts.fold(0.0, (s,e)=>s+e.remaining);
  static double get todaySales => sales.where((e)=>e.date == nowDate()).fold(0.0, (s,e)=>s+e.total);
  static double get todayExpenses => expenses.where((e)=>e.date == nowDate()).fold(0.0, (s,e)=>s+e.amount);
  static double get totalProfit => sales.fold<double>(0.0, (s,e)=>s+e.profit) + machineOps.fold<double>(0.0, (s,e)=>s+e.commission);
  static String limitForType(String type) { return ''; }
  static String nowDate() { final n = DateTime.now(); return '${n.day}/${n.month}/${n.year}'; }
  static String nowTime() { final n = DateTime.now(); return '${n.hour}:${n.minute}'; }
  static double limitForTypeDouble(String type) { if (type.contains('انستا')) return 400000; if (type.contains('فوري')) return 0; return 200000; }

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final w = p.getString('wallets'); final o = p.getString('walletOps'); final s = p.getString('stock');
    final d = p.getString('debts'); final ex = p.getString('expenses'); final m = p.getString('maintenances');
    final mc = p.getString('machines'); final mo = p.getString('machineOps'); final sa = p.getString('sales');
    final c = p.getDouble('cash'); final ln = p.getInt('lastOpNumber');
    if (c != null) cash = c; if (ln != null) lastOpNumber = ln;
    if (w != null) wallets = (jsonDecode(w) as List).map((e)=>Wallet.fromJson(e)).toList();
    else {
      final mk = currentMonthKey();
      wallets = [
        Wallet(id:'w1', name:'انستا باي', type:'انستا باي', phone:'01016620065', balance:8000, limit:400000, used:0, monthKey:mk),
        Wallet(id:'w2', name:'فودافون كاش', type:'فودافون كاش', phone:'01016620065', balance:12000, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w3', name:'فودافون كاش', type:'فودافون كاش', phone:'01141418040', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w4', name:'فودافون كاش', type:'فودافون كاش', phone:'01061936545', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w5', name:'فودافون كاش', type:'فودافون كاش', phone:'01035221719', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w6', name:'فودافون كاش', type:'فودافون كاش', phone:'01039731732', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w7', name:'فودافون كاش', type:'فودافون كاش', phone:'01008967106', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w8', name:'فودافون كاش', type:'فودافون كاش', phone:'01004543827', balance:0, limit:200000, used:0, monthKey:mk),
        Wallet(id:'w9', name:'فوري كاش أوت', type:'فوري كاش أوت', phone:'', balance:0, limit:0, used:0, monthKey:mk),
        Wallet(id:'w10', name:'ماي فوري', type:'ماي فوري', phone:'', balance:0, limit:0, used:0, monthKey:mk),
      ];
    }
    if (o != null) walletOps = (jsonDecode(o) as List).map((e)=>WalletOp.fromJson(e)).toList();
    if (s != null) stock = (jsonDecode(s) as List).map((e)=>StockItem.fromJson(e)).toList();
    else stock = [ StockItem(id:'s1', name:'شاحن', buyPrice:150, sellPrice:200, qty:20, barcode:'1001'), StockItem(id:'s2', name:'سماعة', buyPrice:200, sellPrice:280, qty:15, barcode:'1002'), StockItem(id:'s3', name:'جراب', buyPrice:100, sellPrice:150, qty:30, barcode:'1003'), StockItem(id:'s4', name:'وصلة', buyPrice:100, sellPrice:140, qty:23, barcode:'1004'), ];
    if (d != null) debts = (jsonDecode(d) as List).map((e)=>Debt.fromJson(e)).toList();
    else debts = [ Debt(id:'d1', name:'أحمد', total:500, paid:0, date:nowDate(), dueDate:nowDate(), note:'شاحن بالآجل'), Debt(id:'d2', name:'محمد', total:400, paid:0, date:nowDate(), dueDate:nowDate(), note:''), Debt(id:'d3', name:'علي', total:300, paid:0, date:nowDate(), dueDate:nowDate(), note:''), ];
    if (ex != null) expenses = (jsonDecode(ex) as List).map((e)=>Expense.fromJson(e)).toList();
    else expenses = [ Expense(id:'e1', type:'كهرباء', amount:150, date:nowDate(), time:nowTime(), note:'', payFrom:'CASH'), Expense(id:'e2', type:'شحن بضاعة', amount:120, date:nowDate(), time:nowTime(), note:'', payFrom:'CASH'), Expense(id:'e3', type:'نظافة', amount:80, date:nowDate(), time:nowTime(), note:'', payFrom:'CASH'), ];
    if (m != null) maintenances = (jsonDecode(m) as List).map((e)=>MaintenanceItem.fromJson(e)).toList();
    else maintenances = [ MaintenanceItem(id:'m1', device:'مكنة مصاري', owner:'', problem:'تصليح مكنة', cost:200, paid:0, status:'في الانتظار', date:nowDate()), ];
    if (mc != null) machines = (jsonDecode(mc) as List).map((e)=>Machine.fromJson(e)).toList();
    else machines = [ Machine(id:'mc1', name:'فوري', balance:5000, totalCommission:0), Machine(id:'mc2', name:'أمان', balance:3000, totalCommission:0), Machine(id:'mc3', name:'مصاري', balance:3000, totalCommission:0), Machine(id:'mc4', name:'بي', balance:2000, totalCommission:0), ];
    if (mo != null) machineOps = (jsonDecode(mo) as List).map((e)=>MachineOp.fromJson(e)).toList();
    if (sa != null) sales = (jsonDecode(sa) as List).map((e)=>Sale.fromJson(e)).toList();
    bool changed = false;
    for (var wl in wallets) { if (wl.hasLimit && wl.monthKey != currentMonthKey()) { wl.used = 0; wl.monthKey = currentMonthKey(); changed = true; } }
    if (changed) await save();
  }

  static Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('wallets', jsonEncode(wallets.map((e)=>e.toJson()).toList()));
    await p.setString('walletOps', jsonEncode(walletOps.map((e)=>e.toJson()).toList()));
    await p.setString('stock', jsonEncode(stock.map((e)=>e.toJson()).toList()));
    await p.setString('debts', jsonEncode(debts.map((e)=>e.toJson()).toList()));
    await p.setString('expenses', jsonEncode(expenses.map((e)=>e.toJson()).toList()));
    await p.setString('maintenances', jsonEncode(maintenances.map((e)=>e.toJson()).toList()));
    await p.setString('machines', jsonEncode(machines.map((e)=>e.toJson()).toList()));
    await p.setString('machineOps', jsonEncode(machineOps.map((e)=>e.toJson()).toList()));
    await p.setString('sales', jsonEncode(sales.map((e)=>e.toJson()).toList()));
    await p.setDouble('cash', cash);
    await p.setInt('lastOpNumber', lastOpNumber);
  }

  static Future<void> addWallet(String name, String type, String phone, double balance) async { wallets.add(Wallet(id: DateTime.now().millisecondsSinceEpoch.toString(), name:name, type:type, phone:phone, balance:balance, limit:limitForTypeDouble(type), used:0, monthKey:currentMonthKey())); await save(); }
  
  static Future<void> deleteWallet(String id) async {
    wallets.removeWhere((w) => w.id == id);
    await save();
  }

  static String? addOp(String walletId, bool isIn, double amount, double fee, String note, String toNumber) {
    final w = wallets.firstWhere((e)=>e.id==walletId);
    if (amount <= 0) return 'اكتب مبلغ صح';
    final total = amount + fee;
    if (!isIn) { if (total > w.balance) return 'رصيدك مش كفاية'; if (w.hasLimit && total > w.remaining) return 'عديت الليمت'; }
    lastOpNumber++;
    if (isIn) w.balance += amount; else { w.balance -= total; if (w.hasLimit) w.used += total; }
    walletOps.insert(0, WalletOp(id: DateTime.now().millisecondsSinceEpoch.toString(), walletId: walletId, isIn:isIn, amount:amount, fee:fee, note:note, toNumber:toNumber, date:nowDate(), time:nowTime(), opNumber:lastOpNumber));
    operations.insert(0, Op('${isIn ? "وارد" : "صادر"} ${w.type} ${w.phone}', isIn ? amount : -total, nowTime(), nowDate()));
    save(); return null;
  }
  
  static String? transfer(String fromId, String toId, double amount, double fee, String note) {
    final from = wallets.firstWhere((e)=>e.id==fromId);
    final to = wallets.firstWhere((e)=>e.id==toId);
    final total = amount + fee;
    
    if (amount <= 0) return 'مبلغ غير صحيح';
    if (total > from.balance) return 'رصيد المحفظة الأولى مش كفاية';
    if (from.hasLimit && total > from.remaining) return 'تجاوزت ليمت المحفظة الأولى';
    
    from.balance -= total;
    if (from.hasLimit) from.used += total;
    to.balance += amount;
    
    lastOpNumber++;
    walletOps.insert(0, WalletOp(id: DateTime.now().millisecondsSinceEpoch.toString(), walletId: fromId, isIn: false, amount: amount, fee: fee, note: note.isEmpty ? 'تحويل إلى ${to.name}' : note, toNumber: to.phone, date: nowDate(), time: nowTime(), opNumber: lastOpNumber));
    walletOps.insert(0, WalletOp(id: DateTime.now().millisecondsSinceEpoch.toString() + 'r', walletId: toId, isIn: true, amount: amount, fee: 0, note: 'تحويل من ${from.name}', toNumber: from.phone, date: nowDate(), time: nowTime(), opNumber: lastOpNumber));
    
    operations.insert(0, Op('تحويل إلى ${to.name}', -total, nowTime(), nowDate()));
    operations.insert(0, Op('تحويل من ${from.name}', amount, nowTime(), nowDate()));
    
    save(); 
    return null;
  }

  static String? editOp(String opId, bool newIsIn, double newAmount, double newFee, String newNote, String newTo) {
    final idx = walletOps.indexWhere((e)=>e.id==opId); if (idx==-1) return 'مش موجودة';
    final old = walletOps[idx]; final w = wallets.firstWhere((e)=>e.id==old.walletId);
    if (old.isIn) w.balance -= old.amount; else { w.balance += old.total; if (w.hasLimit) w.used -= old.total; }
    final nt = newAmount + newFee;
    if (!newIsIn) { if (nt > w.balance) { if (old.isIn) w.balance += old.amount; else { w.balance -= old.total; if (w.hasLimit) w.used += old.total; } return 'رصيدك مش كفاية'; } if (w.hasLimit && nt > w.remaining) { if (old.isIn) w.balance += old.amount; else { w.balance -= old.total; if (w.hasLimit) w.used += old.total; } return 'عديت الليمت'; } }
    if (newIsIn) w.balance += newAmount; else { w.balance -= nt; if (w.hasLimit) w.used += nt; }
    walletOps[idx] = WalletOp(id:old.id, walletId:old.walletId, isIn:newIsIn, amount:newAmount, fee:newFee, note:newNote, toNumber:newTo, date:old.date, time:old.time, opNumber:old.opNumber);
    save(); return null;
  }

  static Future<void> deleteOp(String opId) async {
    final idx = walletOps.indexWhere((e)=>e.id==opId); if (idx==-1) return;
    final old = walletOps[idx]; final w = wallets.firstWhere((e)=>e.id==old.walletId);
    if (old.isIn) w.balance -= old.amount; else { w.balance += old.total; if (w.hasLimit) w.used -= old.total; }
    walletOps.removeAt(idx); await save();
  }

  // تم تحديث الدوال دي عشان تستقبل الباركود
  static Future<void> addStock(String name, double buy, double sell, int qty, [String barcode = '']) async { stock.add(StockItem(id: DateTime.now().millisecondsSinceEpoch.toString(), name:name, buyPrice:buy, sellPrice:sell, qty:qty, barcode: barcode)); await save(); }
  static Future<void> editStock(String id, String name, double buy, double sell, int qty, [String barcode = '']) async { final i = stock.indexWhere((e)=>e.id==id); if (i!=-1) { stock[i] = StockItem(id:id, name:name, buyPrice:buy, sellPrice:sell, qty:qty, barcode: barcode); await save(); } }
  static Future<void> deleteStock(String id) async { stock.removeWhere((e)=>e.id==id); await save(); }

  static Future<void> addDebt(String name, double total, String dueDate, String note) async { debts.add(Debt(id: DateTime.now().millisecondsSinceEpoch.toString(), name:name, total:total, paid:0, date:nowDate(), dueDate:dueDate, note:note)); await save(); }
  static String? payDebt(String debtId, double amount, String payTo) {
    final d = debts.firstWhere((e)=>e.id==debtId);
    if (amount <= 0 || amount > d.remaining) return 'مبلغ غلط';
    d.paid += amount;
    if (payTo == 'CASH') cash += amount;
    else { final w = wallets.firstWhere((e)=>e.id==payTo); w.balance += amount; walletOps.insert(0, WalletOp(id: DateTime.now().millisecondsSinceEpoch.toString(), walletId: payTo, isIn:true, amount:amount, fee:0, note:'سداد دين ${d.name}', toNumber:'', date:nowDate(), time:nowTime(), opNumber: ++lastOpNumber)); }
    save(); return null;
  }

  static String? addExpense(String type, double amount, String payFrom, String note) {
    if (payFrom == 'CASH') { if (amount > cash) return 'الكاش مش كفاية'; cash -= amount; }
    else { final w = wallets.firstWhere((e)=>e.id==payFrom); if (amount > w.balance) return 'رصيدك مش كفاية'; if (w.hasLimit && amount > w.remaining) return 'عديت الليمت'; w.balance -= amount; if (w.hasLimit) w.used += amount; }
    expenses.insert(0, Expense(id: DateTime.now().millisecondsSinceEpoch.toString(), type:type, amount:amount, date:nowDate(), time:nowTime(), note:note, payFrom:payFrom));
    save(); return null;
  }

  static Future<void> addMaintenance(String device, String owner, String problem, double cost) async { maintenances.add(MaintenanceItem(id: DateTime.now().millisecondsSinceEpoch.toString(), device:device, owner:owner, problem:problem, cost:cost, paid:0, status:'في الانتظار', date:nowDate())); await save(); }
  static Future<void> payMaintenance(String id, double amount, String payTo) async {
    final m = maintenances.firstWhere((e)=>e.id==id); m.paid += amount; if (m.paid >= m.cost) m.status = 'تم';
    if (payTo == 'CASH') cash += amount; else { final w = wallets.firstWhere((e)=>e.id==payTo); w.balance += amount; }
    await save();
  }

  static String? addMachineOp(String machineId, String service, double amount, double commission, String number) {
    final mc = machines.firstWhere((e)=>e.id==machineId);
    if (amount > mc.balance) return 'رصيد المكنة مش كفاية';
    lastOpNumber++;
    mc.balance -= amount; mc.totalCommission += commission; cash += amount + commission;
    machineOps.insert(0, MachineOp(id: DateTime.now().millisecondsSinceEpoch.toString(), machineId: machineId, service:service, amount:amount, commission:commission, number:number, date:nowDate(), time:nowTime(), opNumber:lastOpNumber));
    save(); return null;
  }
  
  static String? rechargeMachine(String machineId, double amount, String from) {
    final mc = machines.firstWhere((e)=>e.id==machineId);
    if (from == 'CASH') { if (amount > cash) return 'الكاش مش كفاية'; cash -= amount; }
    else { final w = wallets.firstWhere((e)=>e.id==from); if (amount > w.balance) return 'رصيدك مش كفاية'; if (w.hasLimit && amount > w.remaining) return 'عديت الليمت'; w.balance -= amount; if (w.hasLimit) w.used += amount; }
    mc.balance += amount; save(); return null;
  }

  static String? sellProduct(String stockId, int qty, String payTo) {
    final it = stock.firstWhere((e)=>e.id==stockId);
    if (qty > it.qty) return 'الكمية مش كفاية';
    lastOpNumber++;
    it.qty -= qty;
    final total = it.sellPrice * qty; final profit = it.profitPerOne * qty;
    if (payTo == 'CASH') cash += total; else { final w = wallets.firstWhere((e)=>e.id==payTo); w.balance += total; }
    sales.insert(0, Sale(id: DateTime.now().millisecondsSinceEpoch.toString(), productName: it.name, sellPrice: it.sellPrice, buyPrice: it.buyPrice, qty: qty, total: total, profit: profit, payTo: payTo, date: nowDate(), time: nowTime(), opNumber: lastOpNumber, isFloating: false, note: ''));
    save(); return null;
  }

  static String? addFloating(double amount, String note, String payTo) {
    if (note.trim().isEmpty) return 'اكتب ملحوظة - الفاتورة الطايرة لازم ملحوظة';
    lastOpNumber++;
    if (payTo == 'CASH') cash += amount; else { final w = wallets.firstWhere((e)=>e.id==payTo); w.balance += amount; }
    sales.insert(0, Sale(id: DateTime.now().millisecondsSinceEpoch.toString(), productName: 'فاتورة طايرة', sellPrice: amount, buyPrice: 0, qty: 1, total: amount, profit: amount, payTo: payTo, date: nowDate(), time: nowTime(), opNumber: lastOpNumber, isFloating: true, note: note));
    save(); return null;
  }
  
  static Map<String,int> closeDay(double actual) { final expected = totalAssets.toInt(); return {'expected': expected, 'actual': actual.toInt(), 'diff': actual.toInt() - expected}; }
}
