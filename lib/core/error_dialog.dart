import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppErrorDialog {
  static bool get _isAr =>
      SettingsController.instance.locale.languageCode == 'ar';

  static String _getFriendlyMessage(dynamic error) {
    // 1. أخطاء Supabase Auth المباشرة
    if (error is AuthException) {
      final msg = error.message.toLowerCase();

      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid_credentials')) {
        return _isAr
            ? 'البريد الإلكتروني غير مسجل أو كلمة المرور غير صحيحة.\nإذا لم يكن لديك حساب، يرجى إنشاء حساب أولاً.'
            : 'This email is not registered or the password is incorrect.\nIf you don\'t have an account, please sign up first.';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already exists')) {
        return _isAr
            ? 'هذا البريد الإلكتروني مسجل بالفعل. يرجى تسجيل الدخول بدلاً من ذلك.'
            : 'This email is already registered. Please sign in instead.';
      }
      if (msg.contains('only request this after') ||
          msg.contains('rate limit') ||
          error.statusCode == '429') {
        return _isAr
            ? 'محاولات كثيرة متتالية. يرجى الانتظار دقيقة ثم المحاولة مرة أخرى.'
            : 'Too many attempts. Please wait 1 minute and try again.';
      }
      if (msg.contains('email not confirmed')) {
        return _isAr
            ? 'يرجى تفعيل بريدك الإلكتروني أولاً من خلال الرابط المرسل إليك.'
            : 'Please verify your email address first via the link sent to you.';
      }
      if (msg.contains('weak_password') || msg.contains('password')) {
        return _isAr
            ? 'كلمة المرور ضعيفة. يرجى اختيار كلمة مرور أقوى.'
            : 'Password is too weak. Please choose a stronger password.';
      }
      if (msg.contains('invalid email') || msg.contains('unable to validate email')) {
        return _isAr
            ? 'صيغة البريد الإلكتروني غير صحيحة.'
            : 'Please enter a valid email address.';
      }

      return error.message;
    }

    // 2. أخطاء الشبكة والاتصال بالسيرفر
    final raw = error.toString();
    final msg = raw.toLowerCase();

    if (error is SocketException ||
        error is TimeoutException ||
        msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('clientexception') ||
        msg.contains('connection timed out') ||
        msg.contains('network')) {
      return _isAr
          ? 'تعذّر الاتصال بالخادم. تأكد من اتصالك بالإنترنت أو جرّب التبديل بين Wi-Fi وبيانات الهاتف.'
          : 'Unable to reach the server. Please check your internet connection or try switching between Wi-Fi and mobile data.';
    }

    // 3. تنظيف أي زوائد من الأخطاء غير المتوقعة
    return raw.replaceFirst('Exception: ', '');
  }

  static void show(
    BuildContext context, {
    required dynamic error,
    String title = 'Notice',
    String? actionText,
    VoidCallback? onAction,
  }) {
    final friendlyMessage = _getFriendlyMessage(error);

    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => Dialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 68,
                width: 68,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: Colors.red.shade400,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                friendlyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (actionText != null && onAction != null) ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAction();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      actionText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                height: 46,
                child: actionText != null
                    ? OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _isAr ? 'إلغاء' : 'Cancel',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _isAr ? 'حسناً' : 'Got it',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}