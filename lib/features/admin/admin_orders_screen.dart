import 'package:flutter/material.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final _supabase = Supabase.instance.client;
  late final Stream<List> _ordersStream;

  @override
  void initState() {
    super.initState();
    _ordersStream = _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': newStatus}).eq('id', orderId);

      // لو الأدمن أكّد الأوردر، نخصم الكميات من المخزون
      if (newStatus == 'confirmed') {
        final items = await _supabase
            .from('order_items')
            .select('product_id, quantity')
            .eq('order_id', orderId);

        for (final item in items) {
          if (item['product_id'] != null) {
            await _supabase.rpc('decrement_product_stock', params: {
              'p_id': item['product_id'],
              'qty': item['quantity'],
            });
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order marked as ${newStatus.toUpperCase()}'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(context, title: 'Update Failed', error: e);
      }
    }
  }

  Future<void> _callCustomer(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _whatsappCustomer(String phone, String orderCode) async {
    String formatted = phone.trim();
    if (formatted.startsWith('0')) {
      formatted = '2$formatted';
    }
    final text = Uri.encodeComponent(
        'Hello from RN Store! Regarding your order #$orderCode...');
    final uri = Uri.parse('https://wa.me/$formatted?text=$text');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _showOrderItems(String orderId) async {
    final items = await _supabase
        .from('order_items')
        .select()
        .eq('order_id', orderId);

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Items',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...items.map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['product_name'] ?? ''),
                  subtitle: Text('Qty: ${item['quantity']}'),
                  trailing: Text(
                    '${(item['price'] as num) * (item['quantity'] as num)} EGP',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return StreamBuilder<List>(
      stream: _ordersStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return const Center(child: Text('No customer orders yet.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = orders[index];
            final orderId = order['id'].toString();
            final shortId = orderId.substring(0, 6).toUpperCase();
            final status = (order['status'] ?? 'pending').toString();
            final phone = (order['customer_phone'] ?? '').toString();
            final deposit = (order['deposit_amount'] as num?)?.toDouble() ?? 0;
            final remaining =
                (order['remaining_amount'] as num?)?.toDouble() ?? 0;
            final ref = (order['payment_reference'] ?? '').toString();

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order #$shortId',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(
                          status.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Customer: ${order['customer_name'] ?? ''}'),
                  Text('Phone: $phone'),
                  Text('Address: ${order['shipping_address'] ?? ''}'),
                  if ((order['notes'] ?? '').toString().isNotEmpty)
                    Text(
                      'Notes: ${order['notes']}',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  if (deposit > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deposit: ${deposit.toStringAsFixed(0)} EGP  |  Remaining: ${remaining.toStringAsFixed(0)} EGP',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          if (ref.isNotEmpty)
                            Text(
                              'InstaPay Ref: $ref',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total: ${order['total_price']} EGP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => _showOrderItems(orderId),
                            child: const Text('Items'),
                          ),
                          IconButton(
                            tooltip: 'Call Customer',
                            onPressed: () => _callCustomer(phone),
                            icon: const Icon(Icons.call, color: Colors.blue),
                          ),
                          IconButton(
                            tooltip: 'WhatsApp',
                            onPressed: () => _whatsappCustomer(phone, shortId),
                            icon: const Icon(Icons.chat, color: Colors.green),
                          ),
                        ],
                      ),
                    ],
                  ),

                  if (status == 'pending' || status == 'confirmed') ...[
                    const Divider(),
                    Row(
                      children: [
                        if (status == 'pending')
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  _updateOrderStatus(orderId, 'confirmed'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Confirm & Ship'),
                            ),
                          ),
                        if (status == 'confirmed')
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  _updateOrderStatus(orderId, 'delivered'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Mark Delivered'),
                            ),
                          ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () =>
                              _updateOrderStatus(orderId, 'cancelled'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}