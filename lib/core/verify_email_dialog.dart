import 'dart:async';
import 'package:flutter/material.dart';
import 'package:store/features/customer/home_customer.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyEmailDialog extends StatefulWidget {
  final String email;
  final String password;

  const VerifyEmailDialog({
    super.key,
    required this.email,
    required this.password,
  });

  static Future<void> show(
    BuildContext context, {
    required String email,
    required String password,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false, // لا يُغلق عند الضغط خارج الديالوج
      useRootNavigator: false,
      builder: (_) => VerifyEmailDialog(email: email, password: password),
    );
  }

  @override
  State<VerifyEmailDialog> createState() => _VerifyEmailDialogState();
}

class _VerifyEmailDialogState extends State<VerifyEmailDialog> {
  bool _isChecking = false;
  bool _isResending = false;
  String? _statusMessage;
  bool _isSuccessMessage = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    // 1. الاستماع التلقائي إذا ضغط المستخدم على الرابط ورجع للتطبيق عبر Deep Link
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user != null && user.emailConfirmedAt != null && mounted) {
        _goToHome();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _goToHome() {
    Navigator.of(context).pop(); // إغلاق الديالوج
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
    );
  }

  // 2. التحقق اليدوي عندما يضغط المستخدم "I've Verified, Continue"
  Future<void> _checkVerification() async {
    setState(() {
      _isChecking = true;
      _statusMessage = null;
      _isSuccessMessage = false;
    });

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: widget.email,
        password: widget.password,
      );

      if (res.user != null && res.user!.emailConfirmedAt != null) {
        if (mounted) _goToHome();
      } else {
        setState(() {
          _statusMessage =
              'Email not verified yet. Please click the link in your inbox.';
        });
      }
    } catch (e) {
      final msg = e.toString().toLowerCase();
      setState(() {
        if (msg.contains('email not confirmed')) {
          _statusMessage =
              'Email not verified yet. Please check your inbox or spam folder.';
        } else {
          _statusMessage = 'Could not verify right now. Please try again.';
        }
      });
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  // 3. إعادة إرسال رابط التفعيل
  Future<void> _resendEmail() async {
    setState(() {
      _isResending = true;
      _statusMessage = null;
      _isSuccessMessage = false;
    });

    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: widget.email,
        emailRedirectTo: 'io.supabase.rnstore://login-callback/',
      );
      setState(() {
        _isSuccessMessage = true;
        _statusMessage = 'Verification link resent! Check your inbox.';
      });
    } catch (_) {
      setState(() {
        _statusMessage =
            'Please wait a minute before requesting another email.';
      });
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // أيقونة الإيميل
            Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mark_email_unread_outlined,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Verify Your Email',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            Text(
              'We sent a verification link to:\n${widget.email}\n\nPlease open your email and click the link to activate your account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),

            // رسالة الحالة (سواء تنبيه أو تم الإرسال بنجاح)
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isSuccessMessage
                      ? Colors.green.shade50
                      : Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: _isSuccessMessage
                        ? Colors.green.shade800
                        : Colors.amber.shade900,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),

            // زرار تأكيد التفعيل والدخول
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isChecking ? null : _checkVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isChecking
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        "I've Verified, Continue",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 10),

            // زرار إعادة الإرسال أو تعديل الإيميل
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _isResending ? null : _resendEmail,
                  child: Text(
                    _isResending ? 'Sending...' : 'Resend Link',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Change Email',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}