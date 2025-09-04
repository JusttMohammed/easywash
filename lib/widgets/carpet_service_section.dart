import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart';

/// 🎨 ألوان وهوية
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

class CarpetServiceSection extends StatefulWidget {
  const CarpetServiceSection({super.key});

  @override
  State<CarpetServiceSection> createState() => _CarpetServiceSectionState();
}

class _CarpetServiceSectionState extends State<CarpetServiceSection> {
  /// ✅ تسعير حسب المساحة
  static const double _priceSmall = 15.0;  // < 4 م²
  static const double _priceMedium = 30.0; // < 8 م²
  static const double _priceLarge = 80.0;  // < 20 م²

  /// ✅ تسعيرة التوصيل لكل منطقة (عدّل الأرقام بحرية)
  final Map<String, double> _deliveryByArea = const {
    'بلدية طرابلس المركز': 30,
    'بلدية حي الاندلس': 30,
    'بلدية جنزور': 50,
    'بلدية أبو سليم': 30,
    'بلدية سوق الجمعة': 30,
    'بلدية عين زارة': 50,
    'بلدية تاجوراء': 50,
  };

  double? _latitude;
  double? _longitude;
  String? _locationText;

  // كميات كل فئة
  int _qtySmall = 0;
  int _qtyMedium = 0;
  int _qtyLarge = 0;

  String? _userArea;        // تُجلب من SharedPreferences
  bool _areaLoaded = false; // حالة التحميل
  final TextEditingController _noteCtrl = TextEditingController();

  // رقم واتساب المقر (وجهة الإرسال) – غيّره لرقمك بصيغة دولية بدون + أو 00
  static const String _whatsAppReceiver = '218944009444';

  @override
  void initState() {
    super.initState();
    _initAreaFromPrefs();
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

  // المجاميع
  int get _totalQty => _qtySmall + _qtyMedium + _qtyLarge;

  double get _subTotal =>
      (_qtySmall * _priceSmall) +
      (_qtyMedium * _priceMedium) +
      (_qtyLarge * _priceLarge);

  double get _deliveryFee {
    if (_userArea == null) return 0.0;
    return _deliveryByArea[_userArea] ?? 0.0;
  }

  double get _grandTotal => _subTotal + _deliveryFee;

  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _sep() => '────────────────────';
  String _currency(num v) =>
      '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)} د.ل';

  // يبني رابط خرائط من الإحداثيات لو متوفرة
  String _mapsLink(double? lat, double? lng) {
    if (lat == null || lng == null) return '';
    return '🌍 موقع على الخريطة: https://maps.google.com/?q=$lat,$lng';
  }

Future<void> _loadLocationData() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    _latitude = prefs.getDouble('latitude');
    _longitude = prefs.getDouble('longitude');
    _locationText = prefs.getString('address');
  });
}

  double? _readAsDouble(SharedPreferences p, String key) {
    final v = p.get(key);
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  Future<void> _sendOrderOnWhatsApp() async {
    if (_totalQty == 0) {
      _showSnack('فضلاً اختر عدد القطع لكل فئة (صغير/متوسط/كبير).');
      return;
    }

    // ⬇️ نقرأ بيانات العميل والعنوان من SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    final customerName = prefs.getString('name') ?? '';
    final customerPhone = prefs.getString('phone') ?? '';
    // المنطقة: نفضّل المحدّد/المحفوظ سابقًا
    final area = _userArea ??
        prefs.getString('city') ??
        prefs.getString('selectedCity') ??
        prefs.getString('area') ??
        '';

    // عنوان نصّي تفصيلي (شارع/وصف قريب…)
    final address =
        prefs.getString('address') ?? prefs.getString('streetAddress') ?? '';

    final double? lat =
        _latitude ?? _readAsDouble(prefs, 'lat') ?? _readAsDouble(prefs, 'latitude');
    final double? lng =
        _longitude ?? _readAsDouble(prefs, 'lng') ?? _readAsDouble(prefs, 'longitude');

    // ⚖️ المجاميع
    final subTotal = _subTotal;
    final delivery = _deliveryFee;
    final grand = _grandTotal;

    // ✍️ رسالة واتساب منسّقة + عنوان وموقع (إن وجد)
    final b = StringBuffer();
    b.writeln('🧾 *فاتورة EASYWASH*');
    b.writeln('');
    if (customerName.isNotEmpty) b.writeln('👤 الاسم: $customerName');
    if (customerPhone.isNotEmpty) b.writeln('📞 الهاتف: $customerPhone');
    if (area.isNotEmpty) b.writeln('📍 المنطقة: $area');
    if (address.isNotEmpty) b.writeln('🏠 العنوان: $address');
    final link = _mapsLink(lat, lng);
    if (link.isNotEmpty) b.writeln(link);

    b.writeln('');
    b.writeln(_sep());
    b.writeln('🧺 *غسيل السجاد (حسب المساحة):*');

    if (_qtySmall > 0) {
      final line = _qtySmall * _priceSmall;
      b.writeln('- سجاد صغير (<4 م²) × $_qtySmall = ${_currency(line)}');
    }
    if (_qtyMedium > 0) {
      final line = _qtyMedium * _priceMedium;
      b.writeln('- سجاد متوسط (<8 م²) × $_qtyMedium = ${_currency(line)}');
    }
    if (_qtyLarge > 0) {
      final line = _qtyLarge * _priceLarge;
      b.writeln('- سجاد كبير (<20 م²) × $_qtyLarge = ${_currency(line)}');
    }

    b.writeln('');
    b.writeln('🚚 *التوصيل:* ${delivery > 0 ? _currency(delivery) : 'غير مُطبق'}');
    b.writeln(_sep());
    b.writeln('💰 *المجموع:* ${_currency(subTotal)}');
    b.writeln('💳 *الإجمالي:* ${_currency(grand)}');
    b.writeln(_sep());

    if (_noteCtrl.text.trim().isNotEmpty) {
      b.writeln('📝 ملاحظات: ${_noteCtrl.text.trim()}');
      b.writeln(_sep());
    }

    b.writeln('✅ شكرًا لاستخدامك EASYWASH');
    b.writeln('📲 سنتواصل معك لتأكيد الطلب قريبًا');

    final textEncoded = Uri.encodeComponent(b.toString());
    final uri = Uri.parse('https://wa.me/$_whatsAppReceiver?text=$textEncoded');

    // أرسل عبر واتساب
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق.');
      return;
    }

    // ✅ 1) عناصر الطلب للحفظ (فقط الفئات ذات الكمية > 0)
    final orderItems = <Map<String, dynamic>>[];
    if (_qtySmall > 0) {
      orderItems.add({
        'name': 'سجاد صغير (<4 م²)',
        'qty': _qtySmall,
        'price': _priceSmall,
      });
    }
    if (_qtyMedium > 0) {
      orderItems.add({
        'name': 'سجاد متوسط (<8 م²)',
        'qty': _qtyMedium,
        'price': _priceMedium,
      });
    }
    if (_qtyLarge > 0) {
      orderItems.add({
        'name': 'سجاد كبير (<20 م²)',
        'qty': _qtyLarge,
        'price': _priceLarge,
      });
    }

    // ✅ 2) خزّن الطلب في "طلباتي"
    await appendOrder(
      serviceType: 'غسيل السجاد (حسب المساحة)',
      items: orderItems,
      total: grand, // يشمل التوصيل
      status: 'new',
      city: area.isEmpty ? _userArea : area,
      deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      when: DateTime.now(),
    );

    // ✅ 3) تأكيد + تفريغ بسيط
    _showSnack('تم حفظ الطلب في سجل طلباتي');
    _clearAll();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // كرت اختيار الكميات حسب الفئات
            _buildSizeQtyCard(),

            const SizedBox(height: 12),

            // كرت الملخص
            _buildSummaryCard(),

            const SizedBox(height: 12),

            // زر الإرسال عبر واتساب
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
                icon: const Icon(Icons.message),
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

  // ====== UI ======

  Widget _buildSizeQtyCard() {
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
              Icon(Icons.grid_view_rounded, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('اختيار حسب المساحة', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),

          _sizeRow(
            label: 'سجاد صغير (<4 م²)',
            price: _priceSmall,
            qty: _qtySmall,
            onInc: () => setState(() => _qtySmall++),
            onDec: () => setState(() {
              if (_qtySmall > 0) _qtySmall--;
            }),
          ),
          const SizedBox(height: 8),

          _sizeRow(
            label: 'سجاد متوسط (<8 م²)',
            price: _priceMedium,
            qty: _qtyMedium,
            onInc: () => setState(() => _qtyMedium++),
            onDec: () => setState(() {
              if (_qtyMedium > 0) _qtyMedium--;
            }),
          ),
          const SizedBox(height: 8),

          _sizeRow(
            label: 'سجاد كبير (<20 م²)',
            price: _priceLarge,
            qty: _qtyLarge,
            onInc: () => setState(() => _qtyLarge++),
            onDec: () => setState(() {
              if (_qtyLarge > 0) _qtyLarge--;
            }),
          ),
        ],
      ),
    );
  }

  Widget _sizeRow({
    required String label,
    required double price,
    required int qty,
    required VoidCallback onInc,
    required VoidCallback onDec,
  }) {
    return Row(
      children: [
        // سعر الفئة
        Container(
          width: 64,
          height: 56,
          decoration: BoxDecoration(
            color: kPrimaryBlue.withOpacity(.10),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            _fmt(price),
            style: const TextStyle(
              color: kPrimaryBlue,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 12),

        // اسم الفئة
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),

        // أزرار +/-
        _qtyBtn(Icons.remove, onDec, enabled: qty > 0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '$qty',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        _qtyBtn(Icons.add, onInc),
      ],
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, {bool enabled = true}) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? kPrimaryBlue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: enabled ? Colors.white : Colors.black45, size: 20),
      ),
    );
  }

  Widget _buildSummaryCard() {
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

          if (!_areaLoaded)
            Row(
              children: const [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text('تحميل بيانات التوصيل…'),
              ],
            ),

          // ملاحظات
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

          // القيم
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
                  child: Text(
                    'الإجمالي',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  '${_fmt(_grandTotal)} د.ل',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: kPrimaryBlue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // أزرار إضافية
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('تفريغ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.shade200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _qtySmall = 0;
      _qtyMedium = 0;
      _qtyLarge = 0;
      _noteCtrl.clear();
    });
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
