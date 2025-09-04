import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🎨 ألوان وهوية
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

enum MaidType { daily, liveIn }

class HousemaidServiceSection extends StatefulWidget {
  const HousemaidServiceSection({super.key});

  @override
  State<HousemaidServiceSection> createState() => _HousemaidServiceSectionState();
}

class _HousemaidServiceSectionState extends State<HousemaidServiceSection> {
  /// ✅ سعر الزيارة اليومية (ثابت لكل زيارة)
  final double _dailyVisitPrice = 100.0; // غيّره حسب نظامك

  /// ✅ السعر الشهري للمقيمة
  final double _liveInMonthlyPrice = 1200.0;

  MaidType _type = MaidType.daily;

  /// اليومية
  int _dailyVisits = 1; // عدد الزيارات

  /// المقيمة
  int _months = 1; // عدد الأشهر

  double? _latitude;
  double? _longitude;
  String? _locationText;

  final TextEditingController _noteCtrl = TextEditingController();

  // رقم واتساب المستقبِل – غيّره لرقمك بصيغة دولية بدون + أو 00
  static const String _whatsAppReceiver = '218944009444';

  @override
  void initState() {
    super.initState();
    _loadLocationData(); // حمّل العنوان/الإحداثيات من SharedPreferences
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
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

  // حسابات
  double get _unitPrice {
    if (_type == MaidType.daily) {
      return _dailyVisitPrice;
    } else {
      return _liveInMonthlyPrice;
    }
  }

  double get _subTotal {
    if (_type == MaidType.daily) {
      return _unitPrice * _dailyVisits;
    } else {
      return _unitPrice * _months;
    }
  }

  double get _grandTotal => _subTotal; // لا يوجد توصيل

  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  String _typeLabel(MaidType t) => t == MaidType.daily ? 'يومية' : 'مقيمة';

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // إرسال الطلب واتساب
  Future<void> _sendOrderOnWhatsApp() async {
    // 1) بناء رسالة واتساب منسّقة
    final b = StringBuffer();
    b.writeln('🧾 *فاتورة EASYWASH*');
    b.writeln('');
    b.writeln('👩‍🧹 *طلب خدمة مدبرة منزل*');
    b.writeln('────────────────────');

    // تفاصيل النوع
    b.writeln('⚙️ نوع الخدمة: ${_typeLabel(_type)}');
    if (_type == MaidType.daily) {
      b.writeln('📅 عدد الزيارات: $_dailyVisits');
      b.writeln('💵 سعر الزيارة: ${_fmt(_unitPrice)} د.ل');
    } else {
      b.writeln('🗓️ عدد الأشهر: $_months');
      b.writeln('💵 السعر الشهري: ${_fmt(_unitPrice)} د.ل');
    }

    // العنوان والموقع (لو موجودين)
    if (_locationText != null && _locationText!.trim().isNotEmpty) {
      b.writeln('🏠 العنوان: ${_locationText!.trim()}');
    }
    final link = _mapsLink(_latitude, _longitude);
    if (link.isNotEmpty) b.writeln(link);

    b.writeln('────────────────────');
    b.writeln('💰 *المجموع:* ${_fmt(_subTotal)} د.ل');
    b.writeln('💳 *الإجمالي:* ${_fmt(_grandTotal)} د.ل');

    if (_noteCtrl.text.trim().isNotEmpty) {
      b.writeln('📝 ملاحظات: ${_noteCtrl.text.trim()}');
    }

    b.writeln('────────────────────');
    b.writeln('✅ شكراً لاستخدامك EASYWASH');
    b.writeln('📲 سنتواصل معك لتأكيد الطلب قريباً');

    final textEncoded = Uri.encodeComponent(b.toString());

    // 2) إرسال عبر واتساب (محاولة مباشرة ثم روابط ويب)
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
    } catch (_) { /* ignore */ }

    if (!launched) {
      _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق.');
      return;
    }

    // 3) تجهيز عناصر الطلب للحفظ في السجل
    final List<Map<String, dynamic>> orderItems;
    if (_type == MaidType.daily) {
      orderItems = [
        {'name': 'مدبرة منزل (يومية)', 'qty': _dailyVisits, 'price': _unitPrice},
      ];
    } else {
      orderItems = [
        {'name': 'مدبرة منزل (مقيمة)', 'qty': _months, 'price': _unitPrice},
      ];
    }

    // 4) حفظ الطلب محليًا ليظهر في "طلباتي"
    await appendOrder(
      serviceType: 'مدبرة منزل',
      items: orderItems,
      total: _grandTotal,
      status: 'new',
      city: null, // بدون توصيل
      deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      when: DateTime.now(),
    );

    // 5) تأكيد + تفريغ
    _showSnack('تم حفظ الطلب في سجل طلباتي');
    _clearAll();
  }

  void _clearAll() {
    setState(() {
      _type = MaidType.daily;
      _dailyVisits = 1;
      _months = 1;
      _noteCtrl.clear();
    });
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const SizedBox(height: 12),

            _buildTypeCard(),
            const SizedBox(height: 12),

            if (_type == MaidType.daily) _buildDailyCard(),
            if (_type == MaidType.liveIn) _buildLiveInCard(),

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

  // بطاقة اختيار النوع (يومية/مقيمة)
  Widget _buildTypeCard() {
    return _card(
      child: Column(
        children: [
          Row(
            children: const [
              Icon(Icons.house, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('اختر نوع الخدمة', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MaidType.values.map((t) {
              final selected = _type == t;
              return ChoiceChip(
                selected: selected,
                label: Text(_typeLabel(t)),
                onSelected: (_) => setState(() => _type = t),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w700,
                ),
                selectedColor: kPrimaryBlue,
                backgroundColor: kPrimaryBlue.withOpacity(.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: selected ? kPrimaryBlue : kPrimaryBlue.withOpacity(.25),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // بطاقة اليومية: عدد الزيارات فقط + إظهار سعر الزيارة
  Widget _buildDailyCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.schedule, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('خدمة يومية', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              const Expanded(child: Text('عدد الزيارات (أيام)', style: TextStyle(fontWeight: FontWeight.w700))),
              _qtyBtn(Icons.remove, () => setState(() { if (_dailyVisits > 1) _dailyVisits--; }), enabled: _dailyVisits > 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('$_dailyVisits', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              _qtyBtn(Icons.add, () => setState(() => _dailyVisits++)),
            ],
          ),

          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'سعر الزيارة: ${_fmt(_unitPrice)} د.ل',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة المقيمة: عدد الأشهر
  Widget _buildLiveInCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.home, color: kPrimaryBlue),
              SizedBox(width: 8),
              Text('خدمة مقيمة', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              const Expanded(child: Text('عدد الأشهر', style: TextStyle(fontWeight: FontWeight.w700))),
              _qtyBtn(Icons.remove, () => setState(() { if (_months > 1) _months--; }), enabled: _months > 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('$_months', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              _qtyBtn(Icons.add, () => setState(() => _months++)),
            ],
          ),

          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'السعر الشهري: ${_fmt(_unitPrice)} د.ل',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة الملخص
  Widget _buildSummaryCard() {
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

          // ملاحظات
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              hintText: _type == MaidType.daily ? 'مثال: موعد الزيارة، تعليمات الدخول…' : 'مثال: غرفة خاصة، مهام محددة…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: kPrimaryBlue, width: 1.5),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              prefixIcon: const Icon(Icons.sticky_note_2, color: kPrimaryBlue),
            ),
          ),

          const SizedBox(height: 12),

          if (_type == MaidType.daily) ...[
            _kvRow('نوع الخدمة', 'يومية'),
            const SizedBox(height: 6),
            _kvRow('عدد الزيارات', '$_dailyVisits'),
            const SizedBox(height: 6),
            _kvRow('سعر الزيارة', _fmt(_unitPrice)),
          ] else ...[
            _kvRow('نوع الخدمة', 'مقيمة'),
            const SizedBox(height: 6),
            _kvRow('عدد الأشهر', '$_months'),
            const SizedBox(height: 6),
            _kvRow('السعر الشهري', _fmt(_unitPrice)),
          ],

          const SizedBox(height: 8),
          _kvRow('المجموع', _fmt(_subTotal)),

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

  // Helpers UI
  Widget _card({required Widget child}) {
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

  Widget _kvRow(String k, String v) {
    final needsCurrency = k.contains('السعر') || k == 'المجموع' || k == 'الإجمالي';
    return Row(
      children: [
        Expanded(child: Text(k, style: const TextStyle(fontWeight: FontWeight.w700))),
        Text(needsCurrency ? '$v د.ل' : v, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
