import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart';

/// 🎨 ألوان وهوية
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

class CleaningSuppliesSection extends StatefulWidget {
  const CleaningSuppliesSection({super.key});

  @override
  State<CleaningSuppliesSection> createState() => _CleaningSuppliesSectionState();
}

class _CleaningSuppliesSectionState extends State<CleaningSuppliesSection> {
  // ===================== البيانات =====================
  // ✅ نموذج عنصر مع تصنيف وصورة
  final List<SupplyItem> _allItems = const [
    // مساحيق
    SupplyItem(
      id: 'powder_5kg',
      name: 'مسحوق غسيل 5كجم',
      price: 35.0,
      category: 'مساحيق',
      imagePath: 'assets/supplies/powder_5kg.jpg',
      unit: 'كيس',
    ),
    SupplyItem(
      id: 'powder_10kg',
      name: 'مسحوق غسيل 10كجم',
      price: 62.0,
      category: 'مساحيق',
      imagePath: 'assets/supplies/powder_10kg.jpg',
      unit: 'كيس',
    ),

    // منظفات سائلة
    SupplyItem(
      id: 'softener_2l',
      name: 'منعم أقمشة 2 لتر',
      price: 22.0,
      category: 'منظفات سائلة',
      imagePath: 'assets/supplies/softener_2l.jpg',
      unit: 'عبوة',
    ),
    SupplyItem(
      id: 'dish_2l',
      name: 'سائل جلي 2 لتر',
      price: 16.0,
      category: 'منظفات سائلة',
      imagePath: 'assets/supplies/dish_2l.jpg',
      unit: 'عبوة',
    ),
    SupplyItem(
      id: 'floor_3l',
      name: 'مطهر أرضيات 3 لتر',
      price: 28.0,
      category: 'منظفات سائلة',
      imagePath: 'assets/supplies/floor_3l.jpg',
      unit: 'جالون',
    ),

    // معقمات وزجاج
    SupplyItem(
      id: 'sanitizer_1l',
      name: 'مطهر 1 لتر',
      price: 20.0,
      category: 'معقمات',
      imagePath: 'assets/supplies/sanitizer_1l.jpg',
      unit: 'عبوة',
    ),
    SupplyItem(
      id: 'glass_spray',
      name: 'ملمع زجاج',
      price: 12.0,
      category: 'زجاج ومعقمات',
      imagePath: 'assets/supplies/glass_spray.jpg',
      unit: 'بخاخ',
    ),

    // أدوات
    SupplyItem(
      id: 'cloth_piece',
      name: 'قماش تنظيف (قطعة)',
      price: 3.0,
      category: 'أدوات',
      imagePath: 'assets/supplies/cloth_piece.jpg',
      unit: 'قطعة',
    ),
    SupplyItem(
      id: 'gloves_pair',
      name: 'قفازات تنظيف (زوج)',
      price: 5.0,
      category: 'أدوات',
      imagePath: 'assets/supplies/gloves_pair.jpg',
      unit: 'زوج',
    ),
  ];

  // الكميات حسب id
  final Map<String, int> _qty = {};

  // التصنيف الحالي
  String _selectedCategory = 'الكل';

  // توصيل حسب البلدية
  final Map<String, double> _deliveryByArea = const {
    'بلدية طرابلس المركز': 5.0,
    'بلدية حي الاندلس': 5.0,
    'بلدية جنزور': 10.0,
    'بلدية أبو سليم': 5.0,
    'بلدية سوق الجمعة': 5.0,
    'بلدية عين زارة': 10.0,
    'بلدية تاجوراء': 10.0,
  };

  double? _latitude;
  double? _longitude;
  String? _locationText;

  String? _userArea;        // تُجلب من SharedPreferences
  bool _areaLoaded = false; // حالة التحميل
  final TextEditingController _noteCtrl = TextEditingController();

  // رقم واتساب المستقبِل بصيغة دولية بدون + أو 00
  static const String _whatsAppReceiver = '218944009444';

  @override
  void initState() {
    super.initState();
    // تهيئة الكميات = 0
    for (final it in _allItems) {
      _qty[it.id] = 0;
    }
    _initAreaFromPrefs();
    _loadLocationData(); // حمّل العنوان والإحداثيات لو موجودة
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _initAreaFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final area = prefs.getString('city') ??
        prefs.getString('selectedCity') ??
        prefs.getString('area');
    setState(() {
      _userArea = area;
      _areaLoaded = true;
    });
  }

  Future<void> _loadLocationData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _latitude = prefs.getDouble('latitude');
      _longitude = prefs.getDouble('longitude');
      _locationText = prefs.getString('address');
    });
  }

  // ===================== حسابات السلة =====================
  double get _subTotal {
    double sum = 0;
    for (final it in _allItems) {
      final q = _qty[it.id] ?? 0;
      sum += it.price * q;
    }
    return sum;
  }

  double get _deliveryFee {
    if (_userArea == null) return 0.0;
    return _deliveryByArea[_userArea] ?? 0.0;
  }

  double get _grandTotal => _subTotal + _deliveryFee;

  List<_CartLine> get _cartLines {
    return _allItems
        .where((it) => (_qty[it.id] ?? 0) > 0)
        .map((it) => _CartLine(
              id: it.id,
              name: it.name,
              qty: _qty[it.id]!,
              unitPrice: it.price,
              total: it.price * (_qty[it.id]!),
            ))
        .toList();
  }

  // ===================== أدوات مساعدة =====================
  void _inc(String id) => setState(() => _qty[id] = (_qty[id] ?? 0) + 1);
  void _dec(String id) => setState(() {
        if ((_qty[id] ?? 0) > 0) _qty[id] = _qty[id]! - 1;
      });

  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  String _mapsLink(double? lat, double? lng) {
    if (lat == null || lng == null) return '';
    return '🌍 الموقع على الخريطة: https://maps.google.com/?q=$lat,$lng';
  }

  void _clearAll() {
    setState(() {
      for (final k in _qty.keys) {
        _qty[k] = 0;
      }
      _noteCtrl.clear();
    });
  }

  // ===================== إرسال واتساب + الحفظ =====================
  Future<void> _sendOrderOnWhatsApp() async {
    final lines = _cartLines;
    if (lines.isEmpty) {
      _showSnack('فضلاً اختر صنفًا واحدًا على الأقل.');
      return;
    }

    final b = StringBuffer();
    b.writeln('🧾 *فاتورة EASYWASH*');
    b.writeln('');
    b.writeln('🧴 *طلب مواد تنظيف*');
    b.writeln('────────────────────');

    if (_userArea != null && _userArea!.trim().isNotEmpty) {
      b.writeln('📍 المنطقة: ${_userArea!.trim()}');
    }
    if (_locationText != null && _locationText!.trim().isNotEmpty) {
      b.writeln('🏠 العنوان: ${_locationText!.trim()}');
    }
    final link = _mapsLink(_latitude, _longitude);
    if (link.isNotEmpty) b.writeln(link);

    b.writeln('────────────────────');
    b.writeln('📦 *العناصر:*');
    for (final l in lines) {
      b.writeln('- ${l.name} × ${l.qty} = ${_fmt(l.total)} د.ل');
    }

    b.writeln('────────────────────');
    b.writeln('💰 المجموع: ${_fmt(_subTotal)} د.ل');
    if (_deliveryFee > 0) {
      b.writeln('🚚 التوصيل: ${_fmt(_deliveryFee)} د.ل');
    } else {
      b.writeln('🚚 التوصيل: غير مُطبّق');
    }
    b.writeln('💳 الإجمالي: ${_fmt(_grandTotal)} د.ل');

    if (_noteCtrl.text.trim().isNotEmpty) {
      b.writeln('📝 ملاحظات: ${_noteCtrl.text.trim()}');
    }

    b.writeln('────────────────────');
    b.writeln('✅ شكرًا لاستخدامك EASYWASH');
    b.writeln('📲 سنتواصل معك لتأكيد الطلب قريبًا');

    final textEncoded = Uri.encodeComponent(b.toString());

    final whatsappUri = Uri.parse('whatsapp://send?phone=$_whatsAppReceiver&text=$textEncoded');
    final waMeUri = Uri.parse('https://wa.me/$_whatsAppReceiver?text=$textEncoded');
    final apiUri = Uri.parse('https://api.whatsapp.com/send?phone=$_whatsAppReceiver&text=$textEncoded');

    bool launched = false;
    try {
      if (await canLaunchUrl(whatsappUri)) {
        launched = await launchUrl(whatsappUri, mode: LaunchMode.externalNonBrowserApplication);
      }
      if (!launched && await canLaunchUrl(waMeUri)) {
        launched = await launchUrl(waMeUri, mode: LaunchMode.externalApplication);
      }
      if (!launched && await canLaunchUrl(apiUri)) {
        launched = await launchUrl(apiUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {/* ignore */}

    if (!launched) {
      _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق.');
      return;
    }

    final orderItems = lines
        .map((l) => {
              'name': l.name,
              'qty': l.qty,
              'price': l.unitPrice,
            })
        .toList();

    await appendOrder(
      serviceType: 'مواد تنظيف',
      items: orderItems,
      total: _grandTotal,
      status: 'new',
      city: _userArea,
      deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      when: DateTime.now(),
    );

    _showSnack('تم حفظ الطلب في سجل طلباتي');
    _clearAll();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ===================== واجهة المستخدم =====================
  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', ...{
      for (final it in _allItems) it.category,
    }.toList()];

    final filtered = _selectedCategory == 'الكل'
        ? _allItems
        : _allItems.where((it) => it.category == _selectedCategory).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [         
            const SizedBox(height: 6),
            _buildCategoryChips(categories),
            const SizedBox(height: 12),
            _buildItemsGrid(filtered),
            const SizedBox(height: 12),
            _buildSummaryCard(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: _sendOrderOnWhatsApp,
                icon: const Icon(Icons.send),
                label: const Text(
                  'إرسال الطلب عبر WhatsApp',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(List<String> categories) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) {
          final c = categories[i];
          final selected = c == _selectedCategory;
          return ChoiceChip(
            label: Text(c),
            selected: selected,
            onSelected: (_) => setState(() => _selectedCategory = c),
            selectedColor: kPrimaryBlue.withOpacity(.15),
            labelStyle: TextStyle(
              color: selected ? kPrimaryBlue : Colors.black87,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            side: BorderSide(color: selected ? kPrimaryBlue : Colors.grey.shade300),
            backgroundColor: Colors.white,
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: categories.length,
      ),
    );
  }

  Widget _buildItemsGrid(List<SupplyItem> items) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 700
        ? 4
        : width >= 520
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: .74,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _itemCard(items[i]),
    );
  }

  Widget _itemCard(SupplyItem it) {
    final q = _qty[it.id] ?? 0;
    final active = q > 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: active ? kPrimaryBlue.withOpacity(.35) : kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // صورة + شارة السعر
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(kCardRadius),
                      topRight: Radius.circular(kCardRadius),
                    ),
                    child: _safeAssetImage(it.imagePath),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kPrimaryBlue.withOpacity(.35)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_offer, size: 16, color: kPrimaryBlue),
                        const SizedBox(width: 4),
                        Text('${_fmt(it.price)} د.ل',
                            style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimaryBlue)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // اسم + وحدة + أزرار كمية
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  it.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'الوحدة: ${it.unit}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _qtyBtn(Icons.remove, () => _dec(it.id), enabled: q > 0),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('$q', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    _qtyBtn(Icons.add, () => _inc(it.id)),
                    const Spacer(),
                    if (q > 0)
                      Text('=${_fmt(it.price * q)}',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimaryBlue)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _safeAssetImage(String path) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          color: kPrimaryBlue.withOpacity(.06),
          alignment: Alignment.center,
          child: const Icon(Icons.inventory_2_outlined, size: 42, color: kPrimaryBlue),
        );
      },
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, {bool enabled = true}) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? kPrimaryBlue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: enabled ? Colors.white : Colors.black45, size: 18),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final lines = _cartLines;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Icon(Icons.receipt_long, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('الملخص', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),

          if (lines.isEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Text('لا توجد عناصر في السلة بعد.', style: TextStyle(color: Colors.grey.shade600)),
            )
          else
            Column(
              children: lines.map((l) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l.name} × ${l.qty}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text('${_fmt(l.total)} د.ل'),
                    ],
                  ),
                );
              }).toList(),
            ),

          const Divider(height: 22),

          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              hintText: 'مثال: استلام من الباب، اتصل قبل الوصول…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: kPrimaryBlue, width: 1.5),
              ),
              prefixIcon: const Icon(Icons.sticky_note_2, color: kPrimaryBlue),
            ),
          ),

          const SizedBox(height: 12),
          _kvRow('المجموع', _fmt(_subTotal)),
          const SizedBox(height: 6),
          _kvRow('سعر التوصيل', _fmt(_deliveryFee)),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: kPrimaryBlue.withOpacity(.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kPrimaryBlue.withOpacity(.15)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
                Text('${_fmt(_grandTotal)} د.ل',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimaryBlue)),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('تفريغ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimaryBlue,
                    side: const BorderSide(color: kPrimaryBlue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kvRow(String k, String v) {
    return Row(
      children: [
        Expanded(child: Text(k, style: const TextStyle(fontWeight: FontWeight.w700))),
        Text('$v د.ل', style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

// ===================== النماذج =====================
class SupplyItem {
  final String id;
  final String name;
  final double price;
  final String category;
  final String imagePath;
  final String unit; // للعرض: عبوة/كيس/زوج…

  const SupplyItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.imagePath,
    required this.unit,
  });
}

class _CartLine {
  final String id;
  final String name;
  final int qty;
  final double unitPrice;
  final double total;
  const _CartLine({
    required this.id,
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.total,
  });
}
