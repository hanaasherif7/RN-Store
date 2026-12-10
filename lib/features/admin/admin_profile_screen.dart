import 'package:flutter/material.dart';
import 'package:store/auth/login_screen.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/features/admin/payment_settings_card.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _supabase = Supabase.instance.client;
  List _customers = [];
  bool _loadingCustomers = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _loadingCustomers = true);
    try {
      final res = await _supabase
          .from('profiles')
          .select()
          .neq('role', 'admin')
          .order('full_name');
      if (mounted) {
        setState(() => _customers = List.from(res));
      }
    } finally {
      if (mounted) setState(() => _loadingCustomers = false);
    }
  }

  Future<void> _toggleBanCustomer(Map<String, dynamic> customer) async {
    final currentBanned = customer['is_banned'] == true;
    await _supabase
        .from('profiles')
        .update({'is_banned': !currentBanned}).eq('id', customer['id']);
    await _loadCustomers();
  }

  Future<void> _logout() async {
    await _supabase.auth.signOut();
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
    final user = _supabase.auth.currentUser;
    final cardColor = Theme.of(context).cardColor;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            // 1. كارت بيانات الأدمن
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Icon(Icons.admin_panel_settings,
                        size: 30, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Store Admin',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                              fontSize: 13.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Log Out',
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. إعدادات المود
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SwitchListTile(
                secondary:
                    Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                title: const Text('Dark Mode'),
                value: settings.isDark,
                activeThumbColor: AppColors.primary,
                onChanged: (val) => settings.toggleTheme(val),
              ),
            ),
            const SizedBox(height: 16),

            // 3. إعدادات الديبوزيت و InstaPay
            const PaymentSettingsCard(),
            const SizedBox(height: 20),

            // 4. إدارة وحظر العملاء
            const Text(
              'Manage Customers (Ban / Unban)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            if (_loadingCustomers)
              Center(child: CircularProgressIndicator(color: AppColors.primary))
            else if (_customers.isEmpty)
              const Text('No registered customers yet.')
            else
              ..._customers.map((c) {
                final isBanned = c['is_banned'] == true;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c['full_name'] ?? 'Customer',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${c['email'] ?? ''} • ${c['phone'] ?? ''}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _toggleBanCustomer(c),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isBanned ? Colors.green : Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: Text(isBanned ? 'Unban' : 'Ban'),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}