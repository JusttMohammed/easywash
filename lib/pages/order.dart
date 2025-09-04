// lib/pages/order.dart
// ignore_for_file: use_build_context_synchronously
import 'package:easywash/pages/mainNavigation.dart';
import 'package:flutter/material.dart';

// عدّل المسارات أدناه حسب هيكلة مشروعك
import '../widgets/clothes_service_section.dart';
import '../widgets/carpet_service_section.dart';
import '../widgets/home_cleaning_service_section.dart';
import '../widgets/housemaid_service_section.dart';
import '../widgets/car_wash_service_section.dart';
import '../widgets/cleaning_supplies_section.dart';

// 🎨 الهوية البصرية
const kPrimaryBlue = Color(0xFF0D6EFD); // أزرق أنيق موحّد
const double kCardRadius = 16.0;
const double kCardElevation = 4.0;

class OrderPage extends StatefulWidget {
  /// إن مرّرت قيمة مثل: 'clothes' | 'carpet' | 'salon' | 'maids' | 'carwash' | 'supplies'
  /// سيفتح مباشرة صفحة تفاصيل الخدمة بدل شاشة الاختيار.
  final String? initialService;

  const OrderPage({Key? key, this.initialService}) : super(key: key);

  @override
  State<OrderPage> createState() => _OrderPageState();
}

// أنواع الخدمات المدعومة
enum ServiceType { clothes, carpet, salon, maids, carwash, supplies }

class _OrderPageState extends State<OrderPage> with TickerProviderStateMixin {
  ServiceType? selectedService;

  @override
  void initState() {
    super.initState();
    // تهيئة خدمة مختارة تلقائياً لو initialService موجودة
    if (widget.initialService != null && widget.initialService!.isNotEmpty) {
      selectedService = _fromKey(widget.initialService!);
    }
  }

  // تحويل النص المفتاحي إلى النوع
  ServiceType? _fromKey(String key) {
    switch (key) {
      case 'clothes':
        return ServiceType.clothes;
      case 'carpet':
        return ServiceType.carpet;
      case 'salon':
        return ServiceType.salon;
      case 'maids':
        return ServiceType.maids;
      case 'carwash':
        return ServiceType.carwash;
      case 'supplies':
        return ServiceType.supplies;
      default:
        return null;
    }
  }

  // اسم لطيف للخدمة
  String _serviceLabel(ServiceType t) {
    switch (t) {
      case ServiceType.clothes:
        return 'غسيل وكي الملابس';
      case ServiceType.carpet:
        return 'غسيل السجاد';
      case ServiceType.salon:
        return 'غسيل المفروشات';
      case ServiceType.maids:
        return 'مدبرة منزل';
      case ServiceType.carwash:
        return 'غسيل سيارات';
      case ServiceType.supplies:
        return 'مواد تنظيف';
    }
  }

  // وصف لكل خدمة
  String _serviceDesc(ServiceType t) {
    switch (t) {
      case ServiceType.clothes:
      return 'خدمة سريعة لغسيل وكي الملابس والاحذية مع استلام وتسليم لباب بيتك.';
	  case ServiceType.carpet:
      return 'غسيل عميق للسجاد لإزالة البقع والروائح مع استلام وتسليم لباب بيتك.';
      case ServiceType.salon:
      return 'تنظيف احترافي للصالونات والسجاد والستائر لتجديد مظهر منزلك وانت في مكانك.'; 
      case ServiceType.maids:
      return 'مدبرات منازل موثوقات بالساعة أو مقيمة حسب احتياجك.'; 
      case ServiceType.carwash:
      return 'غسيل سيارات داخلي وخارجي أينما كنت بخدمة متنقلة.';
      case ServiceType.supplies:
      return 'توصيل مواد تنظيف أصلية ومنتجات عالية الجودة لعند باب بيتك.'; 
	  }
  }

  // مسار الصورة لكل خدمة (عدّل المسارات حسب مجلّد أصولك)
  String _serviceImage(ServiceType t) {
    switch (t) {
      case ServiceType.clothes:
        return 'assets/services/clothes.jpg';
      case ServiceType.carpet:
        return 'assets/services/carpet.jpg';
      case ServiceType.salon:
        return 'assets/services/home_cleaning.jpg';
      case ServiceType.maids:
        return 'assets/services/maids.jpg';
      case ServiceType.carwash:
        return 'assets/services/carwash.jpg';
      case ServiceType.supplies:
        return 'assets/services/supplies.jpg';
    }
  }

  // فتح صفحة تفاصيل خدمة معيّنة
  void _openService(ServiceType t) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const OrderPage(),
        settings: RouteSettings(arguments: t),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  // عنصر الكرت الأفقي (صورة يمين، نص يسار)
  Widget _serviceListItem(ServiceType t) {
    return Material(
      elevation: kCardElevation,
      shadowColor: kPrimaryBlue.withOpacity(.12),
      borderRadius: BorderRadius.circular(kCardRadius),
      color: Colors.white,
      child: InkWell(
        onTap: () => _openService(t),
        borderRadius: BorderRadius.circular(kCardRadius),
        child: Container(
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minHeight: 96),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // صورة الخدمة (يمين)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _serviceImage(t),
                    width: 96,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 96,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kPrimaryBlue.withOpacity(.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // نصوص (اسم + وصف)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // العنوان
                      Text(
                        _serviceLabel(t),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 6),
                      // الوصف
                      Text(
                        _serviceDesc(t),
                        style: const TextStyle(
                          fontSize: 13.2,
                          color: Colors.black54,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // سهم التصفح
                Icon(Icons.arrow_back_ios_new, size: 18, color: kPrimaryBlue.withOpacity(.9)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServicePicker() {
    const items = [
      ServiceType.clothes,
      ServiceType.carpet,
      ServiceType.salon,
      ServiceType.carwash,
      ServiceType.maids,
      ServiceType.supplies,
    ];

    return Scaffold(
      // AppBar
        backgroundColor: const Color.fromARGB(255,254,255,255,), // Light blue background
      body: SafeArea( // يضمن عدم تداخل المحتوى مع الشِعر/النوتش
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16), // فيها 8px فراغ فوق
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0, top: 4),
                );
              }
              final service = items[index - 1];
              return _serviceListItem(service);
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length + 1,
          ),
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceType t) {
    return Scaffold(
        backgroundColor: const Color.fromARGB(255,254,255,255,), // Light blue background
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), // 8px فراغ أعلى
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.maybePop(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black87),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                    'الخدمة',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // المحتوى
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(kCardRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.04),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildServiceBody(t),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // جسم تفاصيل الخدمة (يرجع الودجت المناسب)
  Widget _buildServiceBody(ServiceType t) {
    switch (t) {
      case ServiceType.clothes:
        return const ClothesServiceSection();
      case ServiceType.carpet:
        return const CarpetServiceSection();
      case ServiceType.salon:
        return const HomeCleaningServiceSection();
      case ServiceType.maids:
        return const HousemaidServiceSection();
      case ServiceType.carwash:
        return const CarWashServiceSection();
      case ServiceType.supplies:
        return const CleaningSuppliesSection();
    }
  }

@override
Widget build(BuildContext context) {
  // نقرأ ServiceType من arguments لو فتحنا من شاشة الاختيار
  final args = ModalRoute.of(context)?.settings.arguments;
  final fromArgs = (args is ServiceType) ? args : null;

  // أولوية: arguments من الملاحة -> ثم selectedService من initState -> وإلا null
  final effectiveSelected = fromArgs ?? selectedService;

  final bool isDetails = effectiveSelected != null ||
      (widget.initialService != null && widget.initialService!.isNotEmpty);

  return WillPopScope(
    onWillPop: () async {
      if (isDetails) {
        // نحن داخل تفاصيل خدمة → خَلّي النظام يعمل Pop طبيعي للرجوع إلى شاشة اختيار الخدمة
        return true; // يسمح بالرجوع الافتراضي (pop)
      } else {
        // نحن في شاشة اختيار الخدمة → ارجع للصفحة الرئيسية
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
          (route) => false,
        );
        return false; // منع الرجوع الافتراضي لأننا وجّهنا يدويًا
      }
    },
    child: (effectiveSelected == null &&
            (widget.initialService == null || widget.initialService!.isEmpty))
        ? _buildServicePicker()
        : _buildServiceDetails(
            effectiveSelected ?? _fromKey(widget.initialService!)!,
          ),
  );
}

}
