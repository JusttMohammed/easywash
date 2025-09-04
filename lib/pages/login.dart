import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? onSuccessNavigate; // اختياري: كولباك للتوجيه بعد النجاح
  const LoginPage({super.key, this.onSuccessNavigate});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _normalizePhone(String phone) {
    // إزالة المسافات والرموز
    return phone.replaceAll(RegExp(r'[^\d]'), '');
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // First, find the user by phone number in Firestore
      final inputPhone = _normalizePhone(_phoneController.text);
      final inputPassword = _passwordController.text;

      // Query Firestore to find user with this phone number
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where('phone', isEqualTo: inputPhone)
              .limit(1)
              .get();

      if (querySnapshot.docs.isEmpty) {
        _showSnack('رقم الهاتف غير مسجل');
        return;
      }

      // Get the email associated with this phone number
      final userData = querySnapshot.docs.first.data();
      final email = userData['email'] as String;

      // Now authenticate with Firebase Auth using email/password
      final authService = Provider.of<AuthService>(context, listen: false);

      await authService.signInWithEmailAndPassword(
        email: email,
        password: inputPassword,
      );

      _showSnack('تم تسجيل الدخول بنجاح ✅', success: true);

      // Navigation will happen automatically via StreamBuilder in main.dart
      if (widget.onSuccessNavigate != null) {
        widget.onSuccessNavigate!.call();
      }
    } catch (e) {
      String errorMessage = 'حدث خطأ أثناء تسجيل الدخول';

      if (e.toString().contains('wrong-password')) {
        errorMessage = 'كلمة المرور غير صحيحة';
      } else if (e.toString().contains('user-not-found')) {
        errorMessage = 'رقم الهاتف غير مسجل';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage = 'محاولات كثيرة، حاول مرة أخرى لاحقاً';
      }

      _showSnack(errorMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: success ? Colors.green : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      border: OutlineInputBorder(),
                      hintText: 'مثال: 0940000000',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty)
                        return 'يرجى إدخال رقم الهاتف';
                      if (!RegExp(
                        r'^(091|092|093|094|095)\d{7}$',
                      ).hasMatch(v)) {
                        return 'يبدأ بـ 091/092/093/094/095 ويتكوّن من 10 أرقام';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                        tooltip: _obscure ? 'إظهار' : 'إخفاء',
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty)
                        return 'يرجى إدخال كلمة المرور';
                      if (v.length < 6) return 'يجب أن تكون 6 أحرف على الأقل';
                      return null;
                    },
                    onFieldSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'يمكنك تغيير كلمة المرور من إعدادات الحساب',
                              ),
                              backgroundColor: Colors.blue,
                            ),
                          );
                        },
                        child: const Text('نسيت كلمة المرور؟'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _login,
                    icon:
                        _isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Icon(Icons.lock_open),
                    label: Text(_isLoading ? 'جارٍ التحقق...' : 'دخول'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('مستخدم جديد؟ إنشاء حساب'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
