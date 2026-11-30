import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart'; // مكتبة الكاميرا
import '../data/app_data.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  static const Color bgColor = Color(0xFF0A2A27);
  static const Color cardColor = Color(0xFF123F3B);
  static const Color gold = Color(0xFFC9A86A);
  static const Color goldLight = Color(0xFFE8C87E);

  String search = "";
  final TextEditingController _searchController = TextEditingController();

  Map<String, int> cart = {};
  String selectedPayTo = 'CASH'; 

  double get cartTotal {
    double total = 0;
    cart.forEach((id, qty) {
      final item = AppData.stock.firstWhere((e) => e.id == id);
      total += item.sellPrice * qty;
    });
    return total;
  }

  int get cartItemCount => cart.values.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final items = AppData.stock.where((e) => e.name.toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('المبيعات (الكاشير)', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
      ),
      body: Column(
        children: [
          _buildSearchAndCameraBar(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('مفيش منتجات مطابقة', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildProductCard(items[index]);
                    },
                  ),
          ),
          if (cart.isNotEmpty) _buildBottomCartBar(),
        ],
      ),
    );
  }

  Widget _buildSearchAndCameraBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => search = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو امسح الباركود...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // 🌟 1. زرار الكاميرا (بقى شغال بجد)
          InkWell(
            onTap: _scanBarcode, // بينادي على دالة التصوير
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 50, width: 50,
              decoration: BoxDecoration(
                color: gold,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: gold.withOpacity(0.3), blurRadius: 8)],
              ),
              child: const Icon(Icons.qr_code_scanner, color: bgColor, size: 28),
            ),
          )
        ],
      ),
    );
  }

  // 🌟 2. دالة فتح الكاميرا
  void _scanBarcode() async {
    // بنفتح شاشة الكاميرا ونستنى ترجع بالنتيجة
    final String? scannedCode = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );

    if (scannedCode != null && mounted) {
      // لو رجع بكود، بندور عليه في المخزون
      // (ملاحظة: هنا بندور بالـ ID أو الاسم، لأن كلاس StockItem مفيهوش حقل باركود حالياً)
      try {
        final item = AppData.stock.firstWhere(
          (e) => e.id == scannedCode || e.name == scannedCode,
        );

        if (item.qty > 0) {
          setState(() {
            cart[item.id] = (cart[item.id] ?? 0) + 1;
          });
          HapticFeedback.lightImpact();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إضافة ${item.name}'), backgroundColor: Colors.green));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المنتج ده خلص من المخزون!'), backgroundColor: Colors.red));
        }
      } catch (e) {
        // لو ملاقاش المنتج
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المنتج مش موجود في المخزون!'), backgroundColor: Colors.red));
        HapticFeedback.heavyImpact();
      }
    }
  }

  Widget _buildProductCard(StockItem item) {
    int inCart = cart[item.id] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.qty <= 2 ? Colors.redAccent.withOpacity(0.3) : Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('السعر: ${item.sellPrice.toInt()} ج', style: const TextStyle(color: goldLight, fontSize: 14, fontWeight: FontWeight.bold)),
                Text('المتاح: ${item.qty} قطعة', style: TextStyle(color: item.qty <= 2 ? Colors.redAccent : Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          if (inCart == 0)
            IconButton(
              icon: const Icon(Icons.add_shopping_cart, color: gold, size: 28),
              onPressed: () {
                if (item.qty > 0) {
                  HapticFeedback.lightImpact();
                  setState(() => cart[item.id] = 1);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الكمية غير متوفرة'), backgroundColor: Colors.red));
                }
              },
            )
          else
            Row(
              children: [
                IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent), onPressed: () {
                  setState(() {
                    if (cart[item.id]! > 1) cart[item.id] = cart[item.id]! - 1;
                    else cart.remove(item.id);
                  });
                }),
                Text('$inCart', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.greenAccent), onPressed: () {
                  if (inCart < item.qty) {
                    setState(() => cart[item.id] = cart[item.id]! + 1);
                  }
                }),
              ],
            )
        ],
      ),
    );
  }

  Widget _buildBottomCartBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -5))],
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: gold.withOpacity(0.1), shape: BoxShape.circle),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart, color: gold, size: 28),
                  Positioned(
                    right: -8, top: -8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      child: Text('$cartItemCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('الإجمالي', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  Text('${cartTotal.toInt()} ج', style: const TextStyle(color: goldLight, fontSize: 20, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () => _showCheckoutSheet(),
              child: const Text('إتمام البيع', style: TextStyle(color: bgColor, fontWeight: FontWeight.bold, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }

  void _showCheckoutSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إتمام عملية البيع', style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('الدفع إلى:', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedPayTo,
                        isExpanded: true,
                        dropdownColor: cardColor,
                        style: const TextStyle(color: Colors.white),
                        icon: const Icon(Icons.keyboard_arrow_down, color: gold),
                        items: [
                          const DropdownMenuItem(value: 'CASH', child: Text('الخزنة (كاش)')),
                          ...AppData.wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))),
                        ],
                        onChanged: (v) => setModalState(() => selectedPayTo = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('إجمالي الفاتورة', style: TextStyle(color: Colors.white54, fontSize: 16)),
                      Text('${cartTotal.toInt()} ج', style: TextStyle(color: goldLight, fontSize: 24, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity, height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () async {
                        FocusScope.of(context).unfocus();
                        bool hasError = false;
                        String errorMsg = '';
                        
                        cart.forEach((id, qty) {
                          if (!hasError) {
                            String? err = AppData.sellProduct(id, qty, selectedPayTo);
                            if (err != null) {
                              hasError = true;
                              errorMsg = err;
                            }
                          }
                        });

                        if (hasError) {
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg), backgroundColor: Colors.red));
                        } else {
                          setState(() { cart.clear(); });
                          if (context.mounted) Navigator.pop(context);
                          HapticFeedback.heavyImpact();
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت عملية البيع بنجاح ✅'), backgroundColor: Colors.green));
                        }
                      },
                      child: const Text('تأكيد الدفع', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}

// =====================================================================
// 🌟 3. شاشة الكاميرا (بتتفتح لما تدوس على زرار الباركود)
// =====================================================================
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});
  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('مسح الباركود', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on, color: Colors.white),
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (BarcodeCapture capture) {
          if (_isScanned) return; // عشان ميرجعش نفس الكود كذا مرة
          
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _isScanned = true;
              HapticFeedback.mediumImpact();
              // بنرجع الكود لشاشة المبيعات
              Navigator.pop(context, barcode.rawValue); 
              break;
            }
          }
        },
      ),
    );
  }
}
