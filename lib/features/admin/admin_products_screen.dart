import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/features/admin/add_products.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _supabase = Supabase.instance.client;
  late final Stream<List> _productsStream;
  int _demandedItemsCount = 0;

  @override
  void initState() {
    super.initState();
    _productsStream = _supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
    _loadDemandedCount();
  }

  // حساب إجمالي القطع المطلوبة في الأوردرات النشطة
  Future<void> _loadDemandedCount() async {
    try {
      final activeOrders = await _supabase
          .from('orders')
          .select('id')
          .inFilter('status', ['pending', 'confirmed']);

      if (activeOrders.isEmpty) return;
      final orderIds = activeOrders.map((e) => e['id']).toList();

      final items = await _supabase
          .from('order_items')
          .select('quantity')
          .inFilter('order_id', orderIds);

      int totalQty = 0;
      for (final item in items) {
        totalQty += (item['quantity'] as num?)?.toInt() ?? 0;
      }
      if (mounted) setState(() => _demandedItemsCount = totalQty);
    } catch (_) {}
  }

  Future<void> _updateStockDialog(Map<String, dynamic> product) async {
    final controller =
        TextEditingController(text: '${product['stock'] ?? 0}');

    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text('Update Stock: ${product['name']}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Available Quantity'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(controller.text.trim());
              if (newStock == null || newStock < 0) return;
              Navigator.pop(ctx);
              await _supabase
                  .from('products')
                  .update({'stock': newStock}).eq('id', product['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(String id, String name) async {
    try {
      await _supabase.from('products').delete().eq('id', id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(context, title: 'Delete Failed', error: e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF22201D) : Colors.white;

    return Stack(
      children: [
        StreamBuilder<List>(
          stream: _productsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final products = snapshot.data ?? [];
            final lowStockCount = products
                .where((p) => ((p['stock'] as num?)?.toInt() ?? 0) <= 5)
                .length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
              children: [
                // شريط ملخص المنتجات المطلوبة واللي قربت تخلص
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$lowStockCount',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            const Text(
                              'Low Stock Items',
                              style: TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$_demandedItemsCount',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const Text(
                              'Units Ordered Now',
                              style: TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // قائمة المنتجات
                ...products.map((product) {
                  final stock = (product['stock'] as num?)?.toInt() ?? 0;
                  final isLow = stock <= 5;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: product['image_url'] ?? '',
                            width: 64,
                            height: 64,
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
                                product['name'] ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${product['price']} EGP  •  Stock: $stock',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isLow
                                      ? Colors.red
                                      : AppColors.textSecondary,
                                  fontWeight: isLow
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit Stock',
                          onPressed: () => _updateStockDialog(product),
                          icon: Icon(Icons.edit_outlined,
                              color: AppColors.primary),
                        ),
                        IconButton(
                          tooltip: 'Delete Product',
                          onPressed: () => _deleteProduct(
                            product['id'].toString(),
                            product['name'] ?? '',
                          ),
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),

        // زرار إضافة منتج جديد
        Positioned(
          right: 20,
          bottom: 95,
          child: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddProductScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text(
              'Add Product',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}