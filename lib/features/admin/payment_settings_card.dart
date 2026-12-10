import 'package:flutter/material.dart';
import 'package:store/core/error_dialog.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentSettingsCard extends StatefulWidget {
  const PaymentSettingsCard({super.key});

  @override
  State<PaymentSettingsCard> createState() => _PaymentSettingsCardState();
}

class _PaymentSettingsCardState extends State<PaymentSettingsCard> {
  final _supabase = Supabase.instance.client;
  final _depositValueController = TextEditingController();
  final _instapayUserController = TextEditingController();
  final _instapayLinkController = TextEditingController();
  final _walletController = TextEditingController();

  bool _requireDeposit = true;
  String _depositType = 'fixed'; // 'fixed' or 'percentage'
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _depositValueController.dispose();
    _instapayUserController.dispose();
    _instapayLinkController.dispose();
    _walletController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final data = await _supabase
          .from('store_settings')
          .select()
          .eq('id', 1)
          .single();

      if (mounted) {
        setState(() {
          _requireDeposit = data['require_deposit'] ?? true;
          _depositType = data['deposit_type'] ?? 'fixed';
          _depositValueController.text = '${data['deposit_value'] ?? 50}';
          _instapayUserController.text = data['instapay_address'] ?? '';
          _instapayLinkController.text = data['instapay_link'] ?? '';
          _walletController.text = data['wallet_number'] ?? '';
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      final val = double.tryParse(_depositValueController.text.trim()) ?? 0;

      await _supabase.from('store_settings').update({
        'require_deposit': _requireDeposit,
        'deposit_type': _depositType,
        'deposit_value': val,
        'instapay_address': _instapayUserController.text.trim(),
        'instapay_link': _instapayLinkController.text.trim(),
        'wallet_number': _walletController.text.trim(),
      }).eq('id', 1);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Payment & Deposit settings saved!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorDialog.show(context, title: 'Save Failed', error: e);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Deposit & InstaPay Settings',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Require Deposit Before Delivery'),
            subtitle: const Text('Customers must pay a deposit via InstaPay'),
            value: _requireDeposit,
            activeThumbColor: AppColors.primary,
            onChanged: (v) => setState(() => _requireDeposit = v),
          ),

          if (_requireDeposit) ...[
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'fixed', label: Text('Fixed (EGP)')),
                ButtonSegment(
                    value: 'percentage', label: Text('Percentage (%)')),
              ],
              selected: {_depositType},
              onSelectionChanged: (val) =>
                  setState(() => _depositType = val.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _depositValueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _depositType == 'fixed'
                    ? 'Deposit Amount (EGP)'
                    : 'Deposit Percentage (%)',
                prefixIcon:
                    Icon(Icons.payments_outlined, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instapayUserController,
              decoration: InputDecoration(
                labelText: 'InstaPay Address (IPA)',
                hintText: 'e.g. rnstore@instapay',
                prefixIcon:
                    Icon(Icons.alternate_email, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instapayLinkController,
              decoration: InputDecoration(
                labelText: 'InstaPay Payment Link (Optional)',
                hintText: 'https://ipn.eg/S/yourname/instapay',
                prefixIcon: Icon(Icons.link, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _walletController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Wallet / Phone Number',
                prefixIcon: Icon(Icons.phone_android, color: AppColors.primary),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'Save Payment Settings',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}