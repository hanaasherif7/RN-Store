import 'package:flutter/material.dart';
import 'package:store/auth/login_screen.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _fullName = 'User';
  String _email = '';
  String _phone = '';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    setState(() {
      _email = user.email ?? '';
    });

    final profile = await supabase
        .from('profiles')
        .select('full_name, phone')
        .eq('id', user.id)
        .maybeSingle();

    if (profile != null && mounted) {
      setState(() {
        _fullName = profile['full_name'] ?? 'RN Store Customer';
        _phone = profile['phone'] ?? '';
      });
    }
  }

  // نافذة إرسال Feedback أو الإبلاغ عن مشكلة في التطبيق
  void _showFeedbackSheet() {
    final messageController = TextEditingController();
    String selectedCategory = 'bug';
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Send Feedback / Report an Issue',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Faced a bug or have a suggestion? Let us know!',
                style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),

              // اختيار نوع الرسالة
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'bug',
                    label: Text('Report Bug'),
                    icon: Icon(Icons.bug_report_outlined),
                  ),
                  ButtonSegment(
                    value: 'suggestion',
                    label: Text('Suggestion'),
                    icon: Icon(Icons.lightbulb_outline),
                  ),
                ],
                selected: {selectedCategory},
                onSelectionChanged: (val) {
                  setSheetState(() => selectedCategory = val.first);
                },
              ),
              const SizedBox(height: 14),

              TextField(
                controller: messageController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe the issue or your feedback here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final text = messageController.text.trim();
                          if (text.isEmpty) return;

                          setSheetState(() => isSending = true);
                          try {
                            final supabase = Supabase.instance.client;
                            final user = supabase.auth.currentUser;

                            await supabase.from('app_feedback').insert({
                              'user_id': user?.id,
                              'user_email': user?.email,
                              'category': selectedCategory,
                              'message': text,
                            });

                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                      'Thank you! Your feedback has been sent.'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              AppErrorDialog.show(
                                context,
                                title: 'Failed to Send',
                                error: e,
                              );
                            }
                          } finally {
                            if (ctx.mounted) {
                              setSheetState(() => isSending = false);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Submit Feedback',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF22201D) : Colors.white;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          child: Column(
            children: [
              // 1. كارت بيانات المستخدم
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: Icon(Icons.person,
                          size: 32, color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _email,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (_phone.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              _phone,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. كارت إعدادات التطبيق (Dark Mode & Language)
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(Icons.dark_mode_outlined,
                          color: AppColors.primary),
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Switch between light and dark theme'),
                      value: settings.isDark,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => settings.toggleTheme(val),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.language, color: AppColors.primary),
                      title: const Text('App Language'),
                      subtitle: Text(
                        settings.locale.languageCode == 'ar'
                            ? 'العربية'
                            : 'English',
                      ),
                      trailing: DropdownButton<String>(
                        value: settings.locale.languageCode,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        ],
                        onChanged: (val) {
                          if (val != null) settings.setLanguage(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. كارت الدعم والفيدباك وتسجيل الخروج
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.feedback_outlined,
                          color: AppColors.primary),
                      title: const Text('Send Feedback / Report Issue'),
                      subtitle: const Text('Help us improve RN Store'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _showFeedbackSheet,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading:
                          const Icon(Icons.logout, color: Colors.redAccent),
                      title: const Text(
                        'Log Out',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: _logout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}