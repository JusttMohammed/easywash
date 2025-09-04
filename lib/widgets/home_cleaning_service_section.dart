import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

/// 🎨 الهوية الزرقاء
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

class HomeCleaningServiceSection extends StatefulWidget {
  const HomeCleaningServiceSection({super.key});

  @override
  State<HomeCleaningServiceSection> createState() => _HomeCleaningServiceSectionState();
}

class _HomeCleaningServiceSectionState extends State<HomeCleaningServiceSection> {
  // ✅ تسعير الصالونات (بالقطعة)
  final List<_Item> _sofaItems = const [
    _Item('كنبة 3 مقاعد', 45.0),
    _Item('كنبة 2 مقعد', 30.0),
    _Item('كرسي مفرد', 15.0),
    _Item('مساند/وسائد (قطعة)', 5.0),
  ];

  // ✅ تسعير الستائر (باللوحة)
  final List<_Item> _curtainItems = const [
    _Item('ستارة خفيفة (لوحة)', 15.0),
    _Item('ستارة ثقيلة (لوحة)', 25.0),
  ];

  // ✅ تسعير السجاد داخل المنزل (بالمتر المربع)
  final double _carpetPricePerSqm = 4.0;
  int _carpetSqm = 0; // م² (يمكن زيادته/نقصانه)

  // الكميات لكل نوع
  final Map<String, int> _qtySofas = {};
  final Map<String, int> _qtyCurtains = {};

double? _latitude;
double? _longitude;
String? _locationText;

  final TextEditingController _noteCtrl = TextEditingController();

  // رقم واتساب المستقبل – عدّله لرقمك بصيغة دولية بدون + أو 00
  static const String _whatsAppReceiver = '218944009444';

@override
void initState() {
  super.initState();
  for (final it in _sofaItems) _qtySofas[it.name] = 0;
  for (final it in _curtainItems) _qtyCurtains[it.name] = 0;
  _loadLocationData(); // ✅
}


  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  // ---------------- الحسابات ----------------

  double get _sofasSubtotal {
    double sum = 0;
    for (final it in _sofaItems) {
      final q = _qtySofas[it.name] ?? 0;
      sum += it.price * q;
    }
    return sum;
  }

  double get _curtainsSubtotal {
    double sum = 0;
    for (final it in _curtainItems) {
      final q = _qtyCurtains[it.name] ?? 0;
      sum += it.price * q;
    }
    return sum;
  }

  double get _carpetsSubtotal => _carpetSqm * _carpetPricePerSqm;

  // لا يوجد توصيل في خدمة التنظيف بالمنزل
  double get _grandTotal => _sofasSubtotal + _curtainsSubtotal + _carpetsSubtotal;

  List<_CartLine> get _cartLines {
    final lines = <_CartLine>[];
    for (final it in _sofaItems) {
      final q = _qtySofas[it.name] ?? 0;
      if (q > 0) {
        lines.add(_CartLine(name: it.name, qty: q, unitPrice: it.price, total: it.price * q));
      }
    }
    for (final it in _curtainItems) {
      final q = _qtyCurtains[it.name] ?? 0;
      if (q > 0) {
        lines.add(_CartLine(name: it.name, qty: q, unitPrice: it.price, total: it.price * q));
      }
    }
    if (_carpetSqm > 0) {
      lines.add(_CartLine(
        name: 'سجاد داخل المنزل (م²)',
        qty: _carpetSqm,
        unitPrice: _carpetPricePerSqm,
        total: _carpetsSubtotal,
      ));
    }
    return lines;
  }

  // ---------------- أزرار وكميات ----------------

  void _incSofa(String name) => setState(() => _qtySofas[name] = (_qtySofas[name] ?? 0) + 1);
  void _decSofa(String name) => setState(() {
        if ((_qtySofas[name] ?? 0) > 0) _qtySofas[name] = _qtySofas[name]! - 1;
      });

  void _incCurtain(String name) => setState(() => _qtyCurtains[name] = (_qtyCurtains[name] ?? 0) + 1);
  void _decCurtain(String name) => setState(() {
        if ((_qtyCurtains[name] ?? 0) > 0) _qtyCurtains[name] = _qtyCurtains[name]! - 1;
      });

  void _incCarpetSqm() => setState(() => _carpetSqm++);
  void _decCarpetSqm() => setState(() {
        if (_carpetSqm > 0) _carpetSqm--;
      });

  // ---------------- أدوات مساعدة ----------------

  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

Future<void> _loadLocationData() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    _latitude = prefs.getDouble('latitude');
    _longitude = prefs.getDouble('longitude');
    _locationText = prefs.getString('address');
  });
}

// أداة مساعدة لرابط الخريطة
String _mapsLink(double? lat, double? lng) {
  if (lat == null || lng == null) return '';
  return '🌍 الموقع على الخريطة: https://maps.google.com/?q=$lat,$lng';
}

  // إرسال الطلب عبر واتساب
Future<void> _sendOrderOnWhatsApp() async {
  final lines = _cartLines;
  if (lines.isEmpty) {
    _showSnack('فضلاً أضف عناصر من الصالونات أو الستائر أو السجاد.');
    return;
  }

  // 1) نص رسالة WhatsApp
  final buf = StringBuffer();
  buf.writeln('🧾 *فاتورة EASYWASH*');
  buf.writeln('');
  buf.writeln('🧹 *طلب خدمة تنظيف بالمنزل*');
  buf.writeln('────────────────────');

  // ✅ العنوان النصي (لو موجود)
  if (_locationText != null && _locationText!.trim().isNotEmpty) {
    buf.writeln('🏠 العنوان: $_locationText');
  }

  // ✅ رابط الخرائط (لو موجود)
  final mapLink = _mapsLink(_latitude, _longitude);
  if (mapLink.isNotEmpty) buf.writeln(mapLink);

  buf.writeln('────────────────────');
  buf.writeln('📦 *تفاصيل الطلب:*');

  for (final l in lines) {
    buf.writeln('- ${l.name} × ${l.qty} = ${_fmt(l.total)} د.ل');
  }

  buf.writeln('────────────────────');
  buf.writeln('💰 *الإجمالي:* ${_fmt(_grandTotal)} د.ل');

  if (_noteCtrl.text.trim().isNotEmpty) {
    buf.writeln('📝 ملاحظات: ${_noteCtrl.text.trim()}');
  }

  buf.writeln('────────────────────');
  buf.writeln('✅ شكراً لاستخدامك EASYWASH');
  buf.writeln('📲 سنتواصل معك لتأكيد الطلب قريباً');

  final textEncoded = Uri.encodeComponent(buf.toString());
  final uri = Uri.parse('https://wa.me/$_whatsAppReceiver?text=$textEncoded');

  // 2) إرسال عبر واتساب
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) {
    _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق.');
    return;
  }

  // 3) تجهيز عناصر الطلب للحفظ
  final orderItems = lines.map((l) => {
        'name': l.name,
        'qty': l.qty,
        'price': l.unitPrice,
      }).toList();

  // 4) حفظ الطلب في سجل الطلبات
  await appendOrder(
    serviceType: 'تنظيف الصالونات/المنازل',
    items: orderItems,
    total: _grandTotal,
    status: 'new',
    city: null,
    deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    when: DateTime.now(),
  );

  // 5) تأكيد + تفريغ
  _showSnack('تم حفظ الطلب في سجل طلباتي');
  _clearAll();
}

  void _clearAll() {
    setState(() {
      for (final k in _qtySofas.keys) _qtySofas[k] = 0;
      for (final k in _qtyCurtains.keys) _qtyCurtains[k] = 0;
      _carpetSqm = 0;
      _noteCtrl.clear();
    });
  }

  // ---------------- Build ----------------

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // القوائم القابلة للطيّ
            _buildExpandableSections(),
            const SizedBox(height: 12),

            // الملخص
            _buildSummaryCard(),
            const SizedBox(height: 12),

            // زر الإرسال
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                onPressed: _sendOrderOnWhatsApp,
                icon: const Icon(Icons.send),
                label: const Text('إرسال الطلب عبر WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- UI Sections ----------------

  Widget _buildExpandableSections() {
    return Column(
      children: [
        // الصالونات
        ExpansionTile(
          leading: const Icon(Icons.chair, color: kPrimaryBlue),
          title: const Text('الصالونات (بالقطعة)', style: TextStyle(fontWeight: FontWeight.w800)),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
          children: [
            _card(
              child: Column(
                children: _sofaItems.map((it) {
                  final q = _qtySofas[it.name] ?? 0;
                  final active = q > 0;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? kPrimaryBlue.withOpacity(.04) : Colors.white,
                      borderRadius: BorderRadius.circular(kCardRadius),
                      border: Border.all(color: kBorderColor),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(.03), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      leading: _priceBadge(_fmt(it.price)),
                      title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('السعر للوحدة: ${_fmt(it.price)} د.ل'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _qtyBtn(Icons.remove, () => _decSofa(it.name), enabled: q > 0),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('$q', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          _qtyBtn(Icons.add, () => _incSofa(it.name)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),

        // الستائر
        ExpansionTile(
          leading: const Icon(Icons.window, color: kPrimaryBlue),
          title: const Text('الستائر (باللوحة)', style: TextStyle(fontWeight: FontWeight.w800)),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
          children: [
            _card(
              child: Column(
                children: _curtainItems.map((it) {
                  final q = _qtyCurtains[it.name] ?? 0;
                  final active = q > 0;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? kPrimaryBlue.withOpacity(.04) : Colors.white,
                      borderRadius: BorderRadius.circular(kCardRadius),
                      border: Border.all(color: kBorderColor),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(.03), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      leading: _priceBadge(_fmt(it.price)),
                      title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('السعر للوحة: ${_fmt(it.price)} د.ل'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _qtyBtn(Icons.remove, () => _decCurtain(it.name), enabled: q > 0),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('$q', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          _qtyBtn(Icons.add, () => _incCurtain(it.name)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),

        // السجاد داخل المنزل
        ExpansionTile(
          leading: const Icon(Icons.grid_on, color: kPrimaryBlue),
          title: const Text('السجاد داخل المنزل (م²)', style: TextStyle(fontWeight: FontWeight.w800)),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
          children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryBlue.withOpacity(.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kPrimaryBlue.withOpacity(.15)),
                    ),
                    child: Row(
                      children: [
                        _priceBadge(_fmt(_carpetPricePerSqm)),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('السعر بالمتر المربع', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        _qtyBtn(Icons.remove, _decCarpetSqm, enabled: _carpetSqm > 0),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('$_carpetSqm م²',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        _qtyBtn(Icons.add, _incCarpetSqm),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'المجموع الفرعي للسجاد: ${_fmt(_carpetsSubtotal)} د.ل',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final lines = _cartLines;
    return _card(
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
                      Expanded(child: Text('${l.name} × ${l.qty}', style: const TextStyle(fontWeight: FontWeight.w600))),
                      Text('${_fmt(l.total)} د.ل'),
                    ],
                  ),
                );
              }).toList(),
            ),

          const Divider(height: 22),

          // ملاحظات
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              hintText: 'مثال: ترتيب الدخول، تواجد شخص في البيت…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: kPrimaryBlue, width: 1.5),
              ),
              prefixIcon: const Icon(Icons.sticky_note_2, color: kPrimaryBlue),
            ),
          ),

          const SizedBox(height: 12),

          _kvRow('مجموع الصالونات', _fmt(_sofasSubtotal)),
          const SizedBox(height: 6),
          _kvRow('مجموع الستائر', _fmt(_curtainsSubtotal)),
          const SizedBox(height: 6),
          _kvRow('مجموع السجاد (م²)', _fmt(_carpetsSubtotal)),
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
                const Expanded(child: Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.w900))),
                Text(
                  '${_fmt(_grandTotal)} د.ل',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimaryBlue),
                ),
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

  // ---------------- Helpers UI ----------------

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: kBorderColor),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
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

  Widget _priceBadge(String priceText) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: kPrimaryBlue.withOpacity(.10),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        priceText,
        style: const TextStyle(color: kPrimaryBlue, fontWeight: FontWeight.w800),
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

// ----------------- Models -----------------
class _Item {
  final String name;
  final double price;
  const _Item(this.name, this.price);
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
