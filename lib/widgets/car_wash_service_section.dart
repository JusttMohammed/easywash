import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easywash/pages/orders_store.dart'; 
import 'package:shared_preferences/shared_preferences.dart';


/// 🎨 ألوان وهوية
const kPrimaryBlue = Color(0xFF0D6EFD);
const kCardRadius = 14.0;
const kBorderColor = Color(0x1F0D6EFD); // أزرق شفاف خفيف

enum CarSize { small, medium, large }

class CarWashServiceSection extends StatefulWidget {
  const CarWashServiceSection({super.key});

  @override
  State<CarWashServiceSection> createState() => _CarWashServiceSectionState();
}

class _CarWashServiceSectionState extends State<CarWashServiceSection> {
  /// ✅ التسعير لكل حجم سيارة (عدّل حسب نظامك)
  final Map<CarSize, double> _priceBySize = const {
    CarSize.small: 50.0,
    CarSize.medium: 65.0,
    CarSize.large: 80.0,
  };

// ✅ صور لكل حجم سيارة
final Map<CarSize, String> _imageBySize = const {
  CarSize.small: 'assets/cars/small.png',
  CarSize.medium: 'assets/cars/medium.png',
  CarSize.large: 'assets/cars/large.png',
};

  CarSize? _selectedSize = CarSize.small; // افتراضي: صغيرة
  int _qty = 1; // عدد السيارات
  final TextEditingController _noteCtrl = TextEditingController();

  // رقم واتساب المستقبِل – غيّره لرقمك بصيغة دولية بدون + أو 00
  static const String _whatsAppReceiver = '218944009444';

double? _latitude;
double? _longitude;
String? _locationText;

@override
void initState() {
  super.initState();
  _loadLocationData(); // تحميل العنوان والإحداثيات لو محفوظة
}

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _incQty() => setState(() => _qty++);
  void _decQty() => setState(() {
        if (_qty > 1) _qty--;
      });

  double get _unitPrice =>
      _selectedSize == null ? 0.0 : (_priceBySize[_selectedSize] ?? 0.0);

  double get _subTotal => _unitPrice * _qty; // لا يوجد توصيل
  double get _grandTotal => _subTotal;

  String _fmt(double v) {
    final s = v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  String _sizeLabel(CarSize s) {
    switch (s) {
      case CarSize.small:
        return 'صغيرة';
      case CarSize.medium:
        return 'متوسطة';
      case CarSize.large:
        return 'كبيرة';
    }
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

Future<void> _sendOrderOnWhatsApp() async {
  if (_selectedSize == null) {
    _showSnack('فضلاً اختر نوع السيارة.');
    return;
  }
  if (_qty <= 0) {
    _showSnack('فضلاً حدّد عدد السيارات.');
    return;
  }

  // 🧾 نص منسّق
  final b = StringBuffer();
  b.writeln('🧾 *فاتورة EASYWASH*');
  b.writeln('');
  b.writeln('🚗 *طلب خدمة غسيل سيارات*');
  b.writeln('────────────────────');
  b.writeln('🚘 النوع: ${_sizeLabel(_selectedSize!)}');
  b.writeln('💵 السعر للوحدة: ${_fmt(_unitPrice)} د.ل');
  b.writeln('🔢 الكمية: $_qty');

  // العنوان/الخريطة إن وُجِد
  if (_locationText != null && _locationText!.trim().isNotEmpty) {
    b.writeln('🏠 العنوان: ${_locationText!.trim()}');
  }
  final link = _mapsLink(_latitude, _longitude);
  if (link.isNotEmpty) b.writeln(link);

  b.writeln('────────────────────');
  b.writeln('💰 المجموع: ${_fmt(_subTotal)} د.ل');
  b.writeln('💳 الإجمالي: ${_fmt(_grandTotal)} د.ل');

  if (_noteCtrl.text.trim().isNotEmpty) {
    b.writeln('📝 ملاحظات: ${_noteCtrl.text.trim()}');
  }

  b.writeln('────────────────────');
  b.writeln('✅ شكراً لاستخدامك EASYWASH');
  b.writeln('📲 سنتواصل معك لتأكيد الطلب قريباً');

  final textEncoded = Uri.encodeComponent(b.toString());

  // محاولات: تطبيق واتساب مباشرة ← wa.me ← api.whatsapp.com
  final whatsappUri = Uri.parse('whatsapp://send?phone=$_whatsAppReceiver&text=$textEncoded');
  final waMeUri     = Uri.parse('https://wa.me/$_whatsAppReceiver?text=$textEncoded');
  final apiUri      = Uri.parse('https://api.whatsapp.com/send?phone=$_whatsAppReceiver&text=$textEncoded');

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
  } catch (_) {}

  if (!launched) {
    _showSnack('تعذر فتح واتساب. تأكد من تثبيت التطبيق.');
    return;
  }

  // حفظ الطلب في "طلباتي"
  final orderItems = <Map<String, dynamic>>[
    {'name': 'غسيل سيارة (${_sizeLabel(_selectedSize!)})', 'qty': _qty, 'price': _unitPrice}
  ];

  await appendOrder(
    serviceType: 'غسيل سيارات',
    items: orderItems,
    total: _grandTotal,
    status: 'new',
    city: null,
    deliveryNote: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    when: DateTime.now(),
  );

  _showSnack('تم حفظ الطلب في سجل طلباتي');
  _clearAll();
}

  void _clearAll() {
    setState(() {
      _selectedSize = CarSize.small;
      _qty = 1;
      _noteCtrl.clear();
    });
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

            // اختيار نوع السيارة
            _buildSizeCard(),

            const SizedBox(height: 12),

            // اختيار الكمية
            _buildQtyCard(),

            const SizedBox(height: 12),

            // الملخص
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

Widget _buildSizeCard() {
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
            Icon(Icons.directions_car, color: kPrimaryBlue),
            SizedBox(width: 8),
            Text('اختر نوع السيارة', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),

        // ✅ Chips للاختيار
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CarSize.values.map((s) {
            final selected = _selectedSize == s;
            return ChoiceChip(
              selected: selected,
              label: Text(_sizeLabel(s)),
              onSelected: (_) => setState(() => _selectedSize = s),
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

        const SizedBox(height: 12),

        // ✅ صورة الحجم المختار
        if (_selectedSize != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              _imageBySize[_selectedSize]!,
              height: 120,
              fit: BoxFit.contain,
            ),
          ),

        const SizedBox(height: 10),

        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'السعر للوحدة: ${_fmt(_unitPrice)} د.ل',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildQtyCard() {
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
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'عدد السيارات',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          _qtyBtn(Icons.remove, _decQty, enabled: _qty > 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$_qty',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          _qtyBtn(Icons.add, _incQty),
        ],
      ),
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

          // ملاحظات
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              hintText: 'مثال: يرجى الاتصال قبل الوصول…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: kPrimaryBlue, width: 1.5),
              ),
              prefixIcon: const Icon(Icons.sticky_note_2, color: kPrimaryBlue),
            ),
          ),

          const SizedBox(height: 12),

          // القيم
          _kvRow('السعر للوحدة', _fmt(_unitPrice)),
          const SizedBox(height: 6),
          _kvRow('الكمية', '$_qty'),
          const SizedBox(height: 6),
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

          // أزرار إضافية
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

  Widget _kvRow(String k, String v) {
    return Row(
      children: [
        Expanded(child: Text(k, style: const TextStyle(fontWeight: FontWeight.w700))),
        Text('$v د.ل', style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
