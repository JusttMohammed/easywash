import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('من نحن', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF1976D2),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "نحن في EASYWASH نسعى لتقديم أفضل خدمات الغسيل والتنظيف "
                "مع خدمة توصيل سريعة ومضمونة حتى باب منزلك.",
                style: TextStyle(fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              _sectionTitle("خدماتنا"),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _serviceItem(Icons.checkroom, "غسيل وكي الملابس"),
                  _serviceItem(Icons.chair, "تنظيف الصالونات"),
                  _serviceItem(Icons.local_car_wash, "غسيل السيارات"),
                  _serviceItem(Icons.cleaning_services, "عاملات نظافة"),
                  _serviceItem(Icons.shopping_cart, "مواد تنظيف"),
                ],
              ),

              const SizedBox(height: 32),
              _sectionTitle("لماذا تختارنا"),
              const SizedBox(height: 12),
              _benefitItem(Icons.verified, "ضمان رضا العملاء"),
              _benefitItem(Icons.local_shipping, "توصيل حتى باب المنزل"),
              _benefitItem(Icons.timer, "خدمة سريعة (48 ساعة)"),

              const SizedBox(height: 32),
              _sectionTitle("الأسئلة الشائعة"),
              const SizedBox(height: 12),
              _faqItem("كم يستغرق تنظيف ملابسي؟", "خدمتنا القياسية تستغرق 48 ساعة."),
              _faqItem("هل تنظفون الأقمشة الحساسة؟", "نعم، نتعامل مع جميع الأقمشة."),
              _faqItem("كيف تعمل خدمة التوصيل؟", "سائقونا يجمعون ويوصلون أغراضك."),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1976D2),
        ),
      );

  Widget _serviceItem(IconData icon, String title) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE3F2FD),
            child: Icon(icon, size: 30, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14)),
        ],
      );

  Widget _benefitItem(IconData icon, String text) => ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(text),
      );

  Widget _faqItem(String q, String a) => ExpansionTile(
        title: Text(q, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(a, style: const TextStyle(height: 1.4)),
          ),
        ],
      );
}
