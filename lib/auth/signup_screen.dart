import 'package:flutter/material.dart';
import 'package:store/auth/auth_layout.dart';
import 'package:store/auth/login_screen.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/core/validators.dart';
import 'package:store/core/verify_email_dialog.dart';
import 'package:store/features/customer/layout.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  bool get _isAr =>
      SettingsController.instance.locale.languageCode == 'ar';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final res = await supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'io.supabase.rnstore://login-callback/',
        data: {
          'full_name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
        },
      );

      if (!mounted) return;

      if (res.user != null) {
        if (res.session == null || res.user!.emailConfirmedAt == null) {
          await VerifyEmailDialog.show(
            context,
            email: email,
            password: password,
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Layout(isAdmin: false)),
          );
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        AppErrorDialog.show(
          context,
          title: _isAr ? 'فشل إنشاء الحساب' : 'Sign Up Failed',
          error: e,
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(
          context,
          title: _isAr ? 'فشل إنشاء الحساب' : 'Sign Up Failed',
          error: e,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signUpWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.rnstore://login-callback/',
      );
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(
          context,
          title: _isAr ? 'فشل التسجيل عبر جوجل' : 'Google Sign Up Failed',
          error: e,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return AuthLayout(
      title: _isAr ? 'إنشاء حساب جديد' : 'Create Account',
      subtitle: _isAr
          ? 'انضم إلى RN Store وابدأ التسوق'
          : 'Join RN Store and start shopping',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildField(
              controller: _nameController,
              label: _isAr ? 'الاسم بالكامل' : 'Full Name',
              icon: Icons.person_outline,
              fillColor: cardColor,
              validator: AppValidators.validateName,
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: _phoneController,
              label: _isAr ? 'رقم الهاتف' : 'Phone Number',
              icon: Icons.phone_outlined,
              fillColor: cardColor,
              keyboardType: TextInputType.phone,
              validator: AppValidators.validatePhone,
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: _emailController,
              label: _isAr ? 'البريد الإلكتروني' : 'Email',
              icon: Icons.email_outlined,
              fillColor: cardColor,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.validateEmail,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: AppValidators.validateStrongPassword,
              decoration: InputDecoration(
                labelText: _isAr ? 'كلمة المرور' : 'Password',
                errorMaxLines: 2,
                prefixIcon: Icon(Icons.lock_outline, color: AppColors.primary),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _signUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        _isAr ? 'إنشاء حساب' : 'Sign Up',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey.shade300)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    _isAr ? 'أو' : 'OR',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey.shade300)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : _signUpWithGoogle,
                icon: const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                label: Text(
                  _isAr ? 'المتابعة باستخدام Google' : 'Continue with Google',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isAr ? 'لديك حساب بالفعل؟ ' : 'Already have an account? ',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: Text(
                    _isAr ? 'تسجيل الدخول' : 'Sign In',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color fillColor,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 2,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}