import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart'; 


/// 🎨 ألوان وهوية
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

// <-- أبقِ هذه الخرائط/القوائم مُعرّفة في مكان مشترك (أو فوق الودجت)
final List<String> cities = const [
  'بلدية طرابلس المركز',
  'بلدية حي الاندلس',
  'بلدية جنزور',
  'بلدية أبو سليم',
  'بلدية سوق الجمعة',
  'بلدية عين زارة',
  'بلدية تاجوراء',
];

final Map<String, double> cityPriceMultipliers = const {
  'بلدية طرابلس المركز': 1.4,
  'بلدية حي الاندلس': 1.0,
  'بلدية جنزور': 1.15,
  'بلدية أبو سليم': 1.15,
  'بلدية سوق الجمعة': 1.1,
  'بلدية عين زارة': 1.1,
  'بلدية تاجوراء': 1.2,
};

final Map<String, int> cityDeliveryCharges = const {
  'بلدية طرابلس المركز': 10,
  'بلدية حي الاندلس': 15,
  'بلدية جنزور': 20,
  'بلدية أبو سليم': 15,
  'بلدية سوق الجمعة': 15,
  'بلدية عين زارة': 20,
  'بلدية تاجوراء': 20,
};

/// 🧩 Helpers
Future<String?> _getLoginCity() async {
  final prefs = await SharedPreferences.getInstance();
  // جرّب أكثر من مفتاح حسب ما خزّنت أثناء التسجيل/الدخول
  return prefs.getString('city') ??
      prefs.getString('selectedCity') ??
      prefs.getString('area');
}

int _getDeliveryChargeForCity(String? city) {
  if (city == null) return 0;
  return cityDeliveryCharges[city] ?? 0;
}

class ClothesServiceSection extends StatefulWidget {
  const ClothesServiceSection({super.key});

  @override
  State<ClothesServiceSection> createState() => _ClothesServiceSectionState();
}

class _ClothesServiceSectionState extends State<ClothesServiceSection> {
  // ✅ عدّل الأسعار بما يناسب تسعيرك
final List<_Item> _items = const [
  // المفروشات
  _Item('المفروشات', 'غلاف ورغان كبير / صغير', 10),
  _Item('المفروشات', 'غلاف وسادة كبير / صغير', 5),
  _Item('المفروشات', 'ورغان', 15),
  _Item('المفروشات', 'غطاء سرير', 5),
  _Item('المفروشات', 'كفر سرير', 5),
  _Item('المفروشات', 'بطانية', 15),
  _Item('المفروشات', 'شراشف كبيرة', 10),
  _Item('المفروشات', 'شراشف صغيرة', 8),
  _Item('المفروشات', 'مناشف كبيرة', 5),
  _Item('المفروشات', 'مناشف صغيرة', 5),
  _Item('المفروشات', 'منشف وجه', 3),
  _Item('المفروشات', 'روب حمام', 10),
  _Item('المفروشات', 'دواسة', 4),
  _Item('المفروشات', 'ستائر كبيرة', 25),
  _Item('المفروشات', 'ستائر صغيرة', 20),
  _Item('المفروشات', 'مفرش طاولة', 8),
  _Item('المفروشات', 'منشف أكل', 3),
  _Item('المفروشات', 'مخدة', 10),

  // الملابس الرجالية
  _Item('الملابس الرجالية', 'قميص عربي', 5),
  _Item('الملابس الرجالية', 'جلابية رجالي', 10),
  _Item('الملابس الرجالية', 'جرد', 30),
  _Item('الملابس الرجالية', 'بدلة عربية قطعتين', 15),
  _Item('الملابس الرجالية', 'بدلة زبون عربي - 3 قطع', 35),
  _Item('الملابس الرجالية', 'بدلة زبون عربي - 2 قطع', 25),
  _Item('الملابس الرجالية', 'فرملة', 10),
  _Item('الملابس الرجالية', 'ثوب', 10),
  _Item('الملابس الرجالية', 'بدلة رجالي', 18),
  _Item('الملابس الرجالية', 'بدلة عمل', 10),
  _Item('الملابس الرجالية', 'ربطة عنق', 2),
  _Item('الملابس الرجالية', 'بدلة عسكرية', 15),

  // الملابس النسائية
  _Item('الملابس النسائية', 'فستان نسائي', 12),
  _Item('الملابس النسائية', 'فستان سهرة', 30),
  _Item('الملابس النسائية', 'فستان عرائس', 30),
  _Item('الملابس النسائية', 'عباية نسائي', 10),
  _Item('الملابس النسائية', 'بدلة نسائية', 18),
  _Item('الملابس النسائية', 'بلوزة', 6),
  _Item('الملابس النسائية', 'قونة', 5),

  // ملابس داخلية وإكسسوارات
  _Item('ملابس داخلية وإكسسوارات', 'ملابس داخلية', 3),
  _Item('ملابس داخلية وإكسسوارات', 'قبعة', 3),
  _Item('ملابس داخلية وإكسسوارات', 'شاربة', 3),
  _Item('ملابس داخلية وإكسسوارات', 'جورب', 2),

  // ملابس أخرى
  _Item('ملابس أخرى', 'بنطلون', 5),
  _Item('ملابس أخرى', 'قميص', 5),
  _Item('ملابس أخرى', 'تيشرت', 5),
  _Item('ملابس أخرى', 'شورت', 5),
  _Item('ملابس أخرى', 'فانيلا خارجية', 5),
  _Item('ملابس أخرى', 'بدلة رياضية', 10),
  _Item('ملابس أخرى', 'بدلة نوم', 10),
  _Item('ملابس أخرى', 'جيبوطي', 10),
  _Item('ملابس أخرى', 'جيبوطي طويل', 15),
  _Item('ملابس أخرى', 'جاكيت', 10),
  _Item('ملابس أخرى', 'معطف', 12),
  _Item('ملابس أخرى', 'دجيلي (سترة بدون أكمام)', 5),
  _Item('ملابس أخرى', 'بدلة أطفال', 10),

  // الحذاء
  _Item('الحذاء', 'حذاء', 15),
  
];

  double? _latitude;
  double? _longitude;
    String? _locationText;

  final Map<String, int> _qty = {}; // name -> quantity
  final TextEditingController _noteCtrl = TextEditingController();

  // 👇 سنقرؤها من SharedPreferences
  String? _selectedCity;
  int _deliveryCharge = 0;
  bool _cityLoaded = false;

  // رقم واتساب المقر
  static const String _whatsAppReceiver = '218944009444';

@override
void initState() {
  super.initState();
  for (final it in _items) {
    _qty[it.name] = 0;
  }
  _initCityAndDelivery();
  _loadLocationData(); // ✅ استدعاء تحميل الموقع
}

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _initCityAndDelivery() async {
    final city = await _getLoginCity();
    final charge = _getDeliveryChargeForCity(city);
    setState(() {
      _selectedCity = city;
      _deliveryCharge = charge;
      _cityLoaded = true;
    });
  }

  void _inc(String name) {
    setState(() => _qty[name] = (_qty[name] ?? 0) + 1);
  }

  void _dec(String name) {
    if ((_qty[name] ?? 0) > 0) {
      setState(() => _qty[name] = (_qty[name]! - 1));
    }
  }

  double get _subTotal {
    double sum = 0;
    for (final it in _items) {
      final q = _qty[it.name] ?? 0;
      sum += it.price * q;
    }
    return sum;
  }

  double get _deliveryFee => _deliveryCharge.toDouble();

  double get _grandTotal => _subTotal + _deliveryFee;

  List<_CartLine> get _cartLines {
    return _items
        .where((it) => (_qty[it.name] ?? 0) > 0)
        .map((it) => _CartLine(
              name: it.name,
              qty: _qty[it.name]!,
              unitPrice: it.price,
              total: it.price * (_qty[it.name]!),
            ))
        .toList();
  }

String _sep() => '────────────────────';
String _currency(num v) => '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)} د.ل';

// يحاول بناء رابط خرائط من الإحداثيات لو متوفرة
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

  Future<void> _loadFormData() async {
    final prefs = await SharedPreferences.getInstance();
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
  final lines = _cartLines;
  if (lines.isEmpty) {
    _showSnack('فضلاً اختر صنفًا واحدًا على الأقل.');
    return;
  }

  // ⬇️ بيانات العميل
  final prefs = await SharedPreferences.getInstance();
  final customerName   = prefs.getString('name') ?? '';
  final customerPhone  = prefs.getString('phone') ?? '';
  final area = _selectedCity ??
      prefs.getString('city') ??
      prefs.getString('selectedCity') ??
      prefs.getString('area') ?? '';
  final address = prefs.getString('address') ?? prefs.getString('streetAddress') ?? '';

// جرّب أولاً القيم المحمّلة مسبقاً من _loadLocationData()، ثم من الـ prefs
final double? lat = _latitude ?? _readAsDouble(prefs, 'lat') ?? _readAsDouble(prefs, 'latitude');
final double? lng = _longitude ?? _readAsDouble(prefs, 'lng') ?? _readAsDouble(prefs, 'longitude');

  // ⚖️ المجاميع
  final subTotal = _subTotal;
  final delivery = _deliveryFee;
  final grand    = _grandTotal;

  // ✍️ نص الرسالة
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
  b.writeln('🧺 *غسل وكي الملابس:*');
  for (final l in lines) {
    b.writeln('- ${l.name} × ${l.qty} = ${_currency(l.total)}');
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

  final text = b.toString();
  final encodedText = Uri.encodeComponent(text);

  // ✅ 1) حاول فتح التطبيق مباشرة (whatsapp://)
  final whatsappUri = Uri.parse('whatsapp://send?phone=$_whatsAppReceiver&text=$encodedText');

  // ✅ 2) بديل: wa.me (يفتح التطبيق أو المتصفح)
  final waMeUri = Uri.parse('https://wa.me/$_whatsAppReceiver?text=$encodedText');

  // ✅ 3) بديل أخير: api.whatsapp.com (أفضل في بعض الأجهزة)
  final apiUri = Uri.parse('https://api.whatsapp.com/send?phone=$_whatsAppReceiver&text=$encodedText');

  try {
    // جرّب فتح التطبيق مباشرة
    if (await canLaunchUrl(whatsappUri)) {
      final ok = await launchUrl(whatsappUri, mode: LaunchMode.externalNonBrowserApplication);
      if (!ok) throw 'failed_whatsapp_scheme';
    } else if (await canLaunchUrl(waMeUri)) {
      // ثم جرّب wa.me
      final ok = await launchUrl(waMeUri, mode: LaunchMode.externalApplication);
      if (!ok) throw 'failed_wa_me';
    } else if (await canLaunchUrl(apiUri)) {
      // ثم api.whatsapp.com
      final ok = await launchUrl(apiUri, mode: LaunchMode.externalApplication);
      if (!ok) throw 'failed_api';
    } else {
      throw 'no_handler';
    }
  } catch (e) {
    _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق أو جرّب لاحقًا.');
    return;
  }

  // ✅ حفظ الطلب في "طلباتي" بعد نجاح الفتح
  final orderItems = lines.map((l) => {
    'name': l.name,
    'qty' : l.qty,
    'price': l.unitPrice,
  }).toList();

  await appendOrder(
    serviceType: 'غسل وكي الملابس',
    items: orderItems,
    total: grand,
    status: 'new',
    city: area.isEmpty ? _selectedCity : area,
    deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    when: DateTime.now(),
  );

  _showSnack('تم فتح واتساب وحفظ الطلب في سجل طلباتي');
  _clearCartIfAny();
}


  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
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

            // قائمة الأصناف
            _buildItemsList(),

            const SizedBox(height: 12),

            // ملخص السلة + التوصيل + الإجمالي + ملاحظات
            _buildCartSummaryCard(),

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

Widget _buildItemsList() {
  // نجمع الأصناف حسب القسم
  final grouped = <String, List<_Item>>{};
  for (var it in _items) {
    grouped.putIfAbsent(it.category, () => []).add(it);
  }

  return Column(
    children: grouped.entries.map((entry) {
      final category = entry.key;
      final items = entry.value;

      return ExpansionTile(
        title: Text(
          category,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kPrimaryBlue,
          ),
        ),
        children: items.map((it) {
          final q = _qty[it.name] ?? 0;
          final active = q > 0;
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: active ? kPrimaryBlue.withOpacity(.04) : Colors.white,
              borderRadius: BorderRadius.circular(kCardRadius),
              border: Border.all(color: kBorderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: kPrimaryBlue.withOpacity(.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  _fmt(it.price),
                  style: const TextStyle(
                    color: kPrimaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(
                it.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _qtyBtn(Icons.remove, () => _dec(it.name), enabled: q > 0),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$q',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _qtyBtn(Icons.add, () => _inc(it.name)),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }).toList(),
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

  Widget _buildCartSummaryCard() {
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
              Icon(Icons.shopping_bag, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('ملخص السلة', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),

          // عناصر السلة
          if (lines.isEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'لا توجد عناصر في السلة بعد.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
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



          const SizedBox(height: 12),

          // ملاحظات
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              hintText: 'مثال: استلام من الباب، اتصل قبل الوصول…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: kPrimaryBlue, width: 1.5),
              ),
              prefixIcon: const Icon(Icons.sticky_note_2, color: kPrimaryBlue),
            ),
          ),

          const SizedBox(height: 12),

          // المجاميع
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
                  onPressed: _clearCartIfAny,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('تفريغ السلة'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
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

  void _clearCartIfAny() {
    bool hasAny = _qty.values.any((q) => q > 0);
    if (!hasAny && _deliveryFee == 0 && _noteCtrl.text.trim().isEmpty) {
      _showSnack('السلة فارغة بالفعل.');
      return;
    }
    setState(() {
      for (final k in _qty.keys) {
        _qty[k] = 0;
      }
      // نترك المدينة والتوصيل كما هما (ثابتان من الحساب)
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

class _Item {
  final String category;
  final String name;
  final double price;
  const _Item(this.category, this.name, this.price);
}

class _CartLine {
  final String name;
  final int qty;
  final double unitPrice;
  final double total;
  const _CartLine({
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.total,
  });
}
