import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/core/validators.dart';
import 'package:store/features/customer/cart_manager.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = CartManager.instance;
  bool _isPlacingOrder = false;

  Future<void> _openInstaPay(String link, String address) async {
    final uri = Uri.tryParse(link);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await Clipboard.setData(ClipboardData(text: address));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('InstaPay address copied: $address'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  Future<void> _showCheckoutSheet() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final notesController = TextEditingController();
    final referenceController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    // 1. جلب بيانات العميل من profiles
    if (user != null) {
      final profile = await supabase
          .from('profiles')
          .select('full_name, phone')
          .eq('id', user.id)
          .maybeSingle();
      if (profile != null) {
        nameController.text = profile['full_name'] ?? '';
        phoneController.text = profile['phone'] ?? '';
      }
    }

    // 2. جلب إعدادات الدفع والديبوزيت التي حددها الأدمن
    Map<String, dynamic> settings = {
      'require_deposit': true,
      'deposit_type': 'fixed',
      'deposit_value': 50,
      'instapay_address': 'rnstore@instapay',
      'instapay_link': 'https://ipn.eg/S/rnstore/instapay',
      'wallet_number': '01000000000',
    };

    try {
      final res = await supabase
          .from('store_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();
      if (res != null) settings = res;
    } catch (_) {}

    final bool requireDeposit = settings['require_deposit'] ?? true;
    final String depositType = settings['deposit_type'] ?? 'fixed';
    final double depositVal =
        (settings['deposit_value'] as num?)?.toDouble() ?? 0.0;

    double depositAmount = 0.0;
    if (requireDeposit) {
      if (depositType == 'percentage') {
        depositAmount = (_cart.totalPrice * depositVal) / 100;
      } else {
        depositAmount =
            depositVal > _cart.totalPrice ? _cart.totalPrice : depositVal;
      }
    }
    final double remainingAmount = _cart.totalPrice - depositAmount;
    final String instapayAddress = settings['instapay_address'] ?? '';
    final String instapayLink = settings['instapay_link'] ?? '';
    final String walletNumber = settings['wallet_number'] ?? '';

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Checkout & Payment',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),

                // بيانات التوصيل
                TextFormField(
                  controller: nameController,
                  validator: AppValidators.validateName,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon:
                        Icon(Icons.person_outline, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.validatePhone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon:
                        Icon(Icons.phone_outlined, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: addressController,
                  maxLines: 2,
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Please enter a detailed address'
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Shipping Address',
                    prefixIcon: Icon(Icons.location_on_outlined,
                        color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Order Notes (Optional)',
                    prefixIcon:
                        Icon(Icons.note_outlined, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 16),

                // قسم الديبوزيت والدفع عبر InstaPay
                if (requireDeposit && depositAmount > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Deposit Required Now:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${depositAmount.toStringAsFixed(0)} EGP',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Remaining on Delivery: ${remainingAmount.toStringAsFixed(0)} EGP',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'InstaPay: $instapayAddress\nWallet: $walletNumber',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Copy InstaPay Address',
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: instapayAddress));
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                      content: Text('Copied to clipboard!')),
                                );
                              },
                              icon: Icon(Icons.copy, color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openInstaPay(instapayLink, instapayAddress),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Pay Deposit via InstaPay'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: referenceController,
                    validator: (v) => (v == null || v.trim().length < 4)
                        ? 'Enter InstaPay reference number or sender phone'
                        : null,
                    decoration: InputDecoration(
                      labelText: 'InstaPay Reference No. / Sender Phone',
                      hintText: 'e.g. 432198765432 or 010xxxxxxxx',
                      prefixIcon:
                          Icon(Icons.receipt_outlined, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(ctx);
                      await _submitOrder(
                        name: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                        address: addressController.text.trim(),
                        notes: notesController.text.trim(),
                        depositAmount: depositAmount,
                        remainingAmount: remainingAmount,
                        paymentReference: referenceController.text.trim(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Place Order (${_cart.totalPrice.toStringAsFixed(0)} EGP)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitOrder({
    required String name,
    required String phone,
    required String address,
    required String notes,
    required double depositAmount,
    required double remainingAmount,
    required String paymentReference,
  }) async {
    setState(() => _isPlacingOrder = true);

    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;

      // 1. تسجيل الأوردر بحالة pending في انتظار مراجعة الأدمن
      final orderRes = await supabase
          .from('orders')
          .insert({
            'user_id': userId,
            'customer_name': name,
            'customer_phone': phone,
            'shipping_address': address,
            'notes': notes,
            'total_price': _cart.totalPrice,
            'deposit_amount': depositAmount,
            'remaining_amount': remainingAmount,
            'payment_reference': paymentReference,
            'status': 'pending',
          })
          .select('id')
          .single();

      final orderId = orderRes['id'];

      // 2. تسجيل عناصر الأوردر (product_id كرقم bigint)
      final itemsPayload = _cart.items
          .map((item) => {
                'order_id': orderId,
                'product_id': int.tryParse(item.id),
                'product_name': item.name,
                'price': item.price,
                'quantity': item.quantity,
              })
          .toList();

      await supabase.from('order_items').insert(itemsPayload);

      _cart.clear();

      if (mounted) {
        showDialog(
          context: context,
          useRootNavigator: false,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.hourglass_top_rounded,
                    color: Colors.orange, size: 28),
                SizedBox(width: 8),
                Text('Order Pending Review'),
              ],
            ),
            content: const Text(
              'Your order has been submitted and is waiting for admin confirmation of your deposit. You will be notified once confirmed!',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(
          context,
          title: 'Order Failed',
          error: e,
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        if (_cart.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 72,
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your cart is empty',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                itemCount: _cart.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _cart.items[index];
                  return Container(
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
                            imageUrl: item.imageUrl,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            memCacheWidth: 250,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.price.toStringAsFixed(0)} EGP',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  _cart.decrementQuantity(item.id),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _cart.incrementQuantity(item.id),
                              icon: const Icon(Icons.add_circle_outline),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 95),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total (${_cart.totalItemsCount} items)',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${_cart.totalPrice.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isPlacingOrder ? null : _showCheckoutSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isPlacingOrder
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Proceed to Checkout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}