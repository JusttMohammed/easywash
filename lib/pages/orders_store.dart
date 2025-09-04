// lib/utils/orders_store.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// يرجّع اللستة الخام المخزنة (Maps)
Future<List<Map<String, dynamic>>> _getRawOrders() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonStr = prefs.getString('orders_json');
  if (jsonStr == null || jsonStr.isEmpty) return [];
  final List list = json.decode(jsonStr);
  return list.map((e) => Map<String, dynamic>.from(e)).toList();
}

/// يحفظ اللستة كاملة
Future<void> _setRawOrders(List<Map<String, dynamic>> list) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('orders_json', json.encode(list));
}

/// استدعها بعد إرسال الواتساب مباشرة
Future<void> appendOrder({
  required String serviceType,               // مثال: "غسل وكي الملابس"
  required List<Map<String, dynamic>> items, // [{name, qty, price?}]
  required double total,                     // الإجمالي
  String status = 'new',                     // new|pending|in_progress|delivered|cancelled
  String? city,
  String? deliveryNote,
  DateTime? when,
}) async {
  final list = await _getRawOrders();

  final orderMap = {
    'id': DateTime.now().millisecondsSinceEpoch.toString(),
    'date': (when ?? DateTime.now()).toIso8601String(),
    'status': status,
    'total': total,
    'items': items,
    'city': city,
    'deliveryNote': deliveryNote,
    'serviceType': serviceType,
  };

  list.add(orderMap);
  await _setRawOrders(list);
}
