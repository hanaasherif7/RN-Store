import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;

  int _customersCount = 0;
  int _completedOrders = 0;
  int _pendingOrders = 0;
  List _products = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      // 1. عدد العملاء
      final profilesRes = await _supabase
          .from('profiles')
          .select('id, role')
          .neq('role', 'admin');

      // 2. الأوردرات (المكتملة vs غير المكتملة)
      final ordersRes = await _supabase.from('orders').select('status');
      int completed = 0;
      int incomplete = 0;
      for (final o in ordersRes) {
        final status = (o['status'] ?? 'pending').toString().toLowerCase();
        if (status == 'delivered') {
          completed++;
        } else if (status != 'cancelled') {
          incomplete++;
        }
      }

      // 3. كل المنتجات مرتبة بالأقل مخزوناً أولاً عشان الأدمن ياخد باله
      final productsRes = await _supabase
          .from('products')
          .select()
          .order('stock', ascending: true);

      if (mounted) {
        setState(() {
          _customersCount = profilesRes.length;
          _completedOrders = completed;
          _pendingOrders = incomplete;
          _products = List.from(productsRes);
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _stockColor(int stock) {
    if (stock == 0) return Colors.red;
    if (stock <= 5) return Colors.orange;
    return Colors.green;
  }

  String _stockLabel(int stock) {
    if (stock == 0) return 'Out of Stock (0)';
    if (stock <= 5) return 'Low Stock ($stock left)';
    return '$stock in stock';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF22201D) : Colors.white;

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          // شبكة الإحصائيات الـ 4
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatCard(
                title: 'Total Customers',
                value: '$_customersCount',
                icon: Icons.people_alt_outlined,
                color: Colors.blue,
                cardColor: cardColor,
              ),
              _StatCard(
                title: 'Total Products',
                value: '${_products.length}',
                icon: Icons.inventory_2_outlined,
                color: AppColors.primary,
                cardColor: cardColor,
              ),
              _StatCard(
                title: 'Completed Orders',
                value: '$_completedOrders',
                icon: Icons.check_circle_outline,
                color: Colors.green,
                cardColor: cardColor,
              ),
              _StatCard(
                title: 'Active / Pending',
                value: '$_pendingOrders',
                icon: Icons.pending_actions_outlined,
                color: Colors.orange,
                cardColor: cardColor,
              ),
            ],
          ),
          const SizedBox(height: 22),

          // قسم متابعة المخزون
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Inventory & Stock Levels',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Pull to refresh',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_products.isEmpty)
            const Center(child: Text('No products added yet.'))
          else
            ..._products.map((p) {
              final stock = (p['stock'] as num?)?.toInt() ?? 0;
              final badgeColor = _stockColor(stock);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: stock <= 5
                      ? Border.all(
                          color: badgeColor.withValues(alpha: 0.45),
                          width: 1.2,
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: p['image_url'] ?? '',
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                        memCacheWidth: 200,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['name'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p['price']} EGP',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _stockLabel(stock),
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}