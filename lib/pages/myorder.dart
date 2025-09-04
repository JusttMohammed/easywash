import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easywash/pages/mainNavigation.dart';

class MyordersPage extends StatefulWidget {
  const MyordersPage({super.key});

  @override
  State<MyordersPage> createState() => _MyordersPageState();
}

class _MyordersPageState extends State<MyordersPage> {
  // 🎨 الهوية/النمط
  static const _brand = Color(0xFF1976D2); // الأزرق الرسمي
  static const _bg = Color(0xFFF5F5F5);   // خلفية فاتحة
  static const _cardRadius = 16.0;
  static const _pad = 16.0;

  // —— فلاتر —— //
  String _statusFilter = 'all'; // all | new | in_progress | delivered | cancelled | pending
  String? _servicePreset; // قيمة من القائمة المنسدلة (نوع خدمة)

  final List<String> _serviceTypes = const [
    'غسل وكي الملابس',
    'غسيل السجاد',
    'تنظيف الصالونات/المنازل',
    'غسيل سيارات',
    'مدبرة منزل',
    'مواد تنظيف',
  ];

  late Future<List<Order>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _loadOrders();
  }

@override
void dispose() {
  super.dispose();
}

  // —— Widgets مساعدة —— //
  Widget _statusChips() {
    final chips = <Map<String, String>>[
      {'key': 'all', 'label': 'الكل'},
      {'key': 'new', 'label': 'جديد'},
      {'key': 'in_progress', 'label': 'قيد التنفيذ'},
      {'key': 'delivered', 'label': 'مكتمل'},
      {'key': 'cancelled', 'label': 'ملغى'},
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _pad),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = chips[i];
          final selected = _statusFilter == c['key'];
          return ChoiceChip(
            label: Text(c['label']!),
            selected: selected,
            onSelected: (_) => setState(() => _statusFilter = c['key']!),
            selectedColor: _brand.withOpacity(.12),
            labelStyle: TextStyle(
              color: selected ? _brand : Colors.grey[800],
              fontWeight: FontWeight.w600,
            ),
            shape: StadiumBorder(
              side: BorderSide(color: selected ? _brand : (Colors.grey[300]!)),
            ),
            backgroundColor: Colors.white,
          );
        },
      ),
    );
  }

Widget _serviceDropdown() {
  return Padding(
    padding: const EdgeInsets.fromLTRB(_pad, 10, _pad, 8),
    child: DropdownButtonFormField<String?>(
      value: _servicePreset,
      isDense: true,
      decoration: InputDecoration(
        hintText: 'نوع الخدمة',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: _brand, width: 1),
        ),
      ),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('الكل')),
        ..._serviceTypes.map((t) => DropdownMenuItem<String?>(value: t, child: Text(t))),
      ],
      onChanged: (v) => setState(() => _servicePreset = v),
    ),
  );
}


  // —— منطق الفلاتر —— //
List<Order> _applyFilters(List<Order> all) {
  // 1) حسب الحالة
  List<Order> r = (_statusFilter == 'all')
      ? all
      : all.where((o) => o.status == _statusFilter).toList();

  // 2) حسب نوع الخدمة من القائمة المنسدلة فقط
  if (_servicePreset != null && _servicePreset!.trim().isNotEmpty) {
    final qLower = _servicePreset!.trim().toLowerCase();
    r = r.where((o) {
      final type = o.serviceType?.toLowerCase() ?? '';
      final inType = type.contains(qLower);
      final inItems = o.itemsSummary.toLowerCase().contains(qLower) ||
          o.items.any((e) => '${e['name']}'.toLowerCase().contains(qLower));
      return inType || inItems;
    }).toList();
  }

  // الأحدث أولاً
  r.sort((a, b) => b.date.compareTo(a.date));
  return r;
}

  // —— بيانات —— //
  Future<List<Order>> _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('orders_json');
    if (jsonStr == null || jsonStr.isEmpty) return [];
    final List raw = json.decode(jsonStr);
    return raw
        .map((e) => Order.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _ordersFuture = _loadOrders());
  }

  // —— مساعدات عرض —— //
  Color _statusColor(String status) {
    switch (status) {
      case 'new':
      case 'pending':
        return Colors.amber.shade700;
      case 'in_progress':
        return Colors.blue.shade700;
      case 'delivered':
        return Colors.green.shade700;
      case 'cancelled':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'new':
        return 'جديد';
      case 'pending':
        return 'قيد التأكيد';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'delivered':
        return 'مُسلّم';
      case 'cancelled':
        return 'ملغى';
      default:
        return 'غير معروف';
    }
  }

  // —— UI —— //
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? Theme.of(context).colorScheme.surface : _bg;
    final cardColor = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigation()),
            (route) => false,
          );
          return false; // ← مهم
        },
        child: Scaffold(
        backgroundColor: const Color.fromARGB(255,254,255,255,), // Light blue background
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
        backgroundColor: const Color.fromARGB(255,254,255,255,), // Light blue background
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            color: _brand,
            child: FutureBuilder<List<Order>>(
              future: _ordersFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('حدث خطأ: ${snap.error}'));
                }

                final orders = snap.data ?? [];
                final filtered = _applyFilters(orders);

                // نبني ListView واحدة فيها الفلاتر كعنصر أول دائمًا
                if (filtered.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      const SizedBox(height: 8),
_statusChips(),
_serviceDropdown(),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.all(_pad),
                        child: Column(
                          children: [
                            Icon(Icons.receipt_long,
                                size: 88, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            const Text(
                              'لا توجد طلبات حتى الآن',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ابدأ بطلب خدمة جديدة وسيتم عرضها هنا.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                // في حالة وجود طلبات: عنصر 0 = فلاتر، الباقي = بطاقات
                return ListView.separated(
                  padding: const EdgeInsets.all(_pad),
                  itemCount: filtered.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
_statusChips(),
_serviceDropdown(),
                          const SizedBox(height: 8),
                        ],
                      );
                    }

                    final o = filtered[index - 1];
                    return Card(
                      color: cardColor,
                      elevation: 2,
                      shadowColor: Colors.black12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_cardRadius),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(_cardRadius),
                        onTap: () => _showOrderDetails(context, o),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // العنوان + الحالة
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'طلب #${o.id}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color:
                                          _statusColor(o.status).withOpacity(.12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      _statusLabel(o.status),
                                      style: TextStyle(
                                        color: _statusColor(o.status),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // التاريخ
                              Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 6),
                                  Text(o.formattedDate,
                                      style: TextStyle(color: Colors.grey[700])),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // نوع الخدمة (إن وجد)
                              if ((o.serviceType ?? '').isNotEmpty) ...[
                                Row(
                                  children: [
                                    Icon(Icons.room_service_outlined,
                                        size: 16, color: Colors.grey[600]),
                                    const SizedBox(width: 6),
                                    Text(o.serviceType!,
                                        style:
                                            TextStyle(color: Colors.grey[800])),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],

                              // ملخص الأصناف
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.layers,
                                      size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      o.itemsSummary,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          TextStyle(color: Colors.grey[800]),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // الإجمالي
                              Row(
                                children: [
                                  Text(
                                    '${o.total.toStringAsFixed(2)} د.ل',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: _brand,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _showOrderDetails(context, o),
                                    icon: const Icon(Icons.visibility_outlined),
                                    label: const Text('تفاصيل'),
                                    style: TextButton.styleFrom(
                                        foregroundColor: _brand),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showOrderDetails(BuildContext context, Order o) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? Theme.of(context).colorScheme.surface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // مقبض
                Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                // رأس
                Row(
                  children: [
                    Text('تفاصيل الطلب #${o.id}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _statusColor(o.status).withOpacity(.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _statusLabel(o.status),
                        style: TextStyle(
                          color: _statusColor(o.status),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                _line(icon: Icons.calendar_today, title: 'التاريخ', value: o.formattedDate),
                const SizedBox(height: 8),
                _line(
                    icon: Icons.room_service_outlined,
                    title: 'نوع الخدمة',
                    value: o.serviceType ?? '-'),
                const SizedBox(height: 8),
                _line(
                    icon: Icons.local_shipping_outlined,
                    title: 'ملاحظة التوصيل',
                    value: o.deliveryNote ?? '-'),
                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text('الأصناف',
                      style: TextStyle(
                          color: Colors.grey[700], fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                ...o.items.map(
                  (e) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check, size: 18),
                    title: Text('${e['name']}'),
                    trailing: Text('x${e['qty']}'),
                  ),
                ),

                const Divider(height: 24),
                Row(
                  children: [
                    const Text('الإجمالي',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('${o.total.toStringAsFixed(2)} د.ل',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: const Text('إغلاق'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _brand,
                          side: BorderSide(color: _brand.withOpacity(.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('تمت إضافة نفس العناصر للسلة (نموذج).')),
                          );
                        },
                        icon: const Icon(Icons.replay),
                        label: const Text('إعادة الطلب'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brand,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _line({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Expanded(child: Text(value, textAlign: TextAlign.left)),
      ],
    );
  }
}

// ================== النموذج ==================
class Order {
  final String id;
  final DateTime date;
  final String status; // new, pending, in_progress, delivered, cancelled
  final double total;
  final List<Map<String, dynamic>> items;
  final String? city;
  final String? deliveryNote;
  final String? serviceType; // NEW


  Order({
    required this.id,
    required this.date,
    required this.status,
    required this.total,
    required this.items,
    this.city,
    this.deliveryNote,
    this.serviceType,
	
  });

  String get formattedDate {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)} ${two(date.hour)}:${two(date.minute)}';
    }

  String get itemsSummary {
    if (items.isEmpty) return '-';
    return items.map((e) => '${e['name']} x${e['qty']}').join('، ');
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'status': status,
        'total': total,
        'items': items,
        'city': city,
        'deliveryNote': deliveryNote,
        'serviceType': serviceType,
      };

  factory Order.fromMap(Map<String, dynamic> m) => Order(
        id: m['id']?.toString() ?? '',
        date: DateTime.tryParse(m['date'] ?? '') ?? DateTime.now(),
        status: (m['status'] ?? 'new').toString(),
        total: m['total'] is num
            ? (m['total'] as num).toDouble()
            : double.tryParse('${m['total'] ?? 0}') ?? 0.0,
        items: (m['items'] is List)
            ? (m['items'] as List)
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
            : <Map<String, dynamic>>[],
        city: m['city']?.toString(),
        deliveryNote: m['deliveryNote']?.toString(),
        serviceType: m['serviceType']?.toString(),
      );
}
