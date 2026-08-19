import 'package:flutter/material.dart';

import 'package:groccery/core/models/payment_account.dart';
import 'package:groccery/core/services/payment_account_repository.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/custom_button.dart';

/// Owner: edit the JazzCash/EasyPaisa account details customers see at
/// checkout when they choose a manual payment method.
class PaymentSettingsScreen extends StatefulWidget {
  const PaymentSettingsScreen({super.key});

  @override
  State<PaymentSettingsScreen> createState() => _PaymentSettingsScreenState();
}

class _PaymentSettingsScreenState extends State<PaymentSettingsScreen> {
  final _repository = PaymentAccountRepository();
  List<PaymentAccount>? _accounts;
  final Map<String, TextEditingController> _nameControllers = {};
  final Map<String, TextEditingController> _numberControllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final accounts = await _repository.fetchAll();
    if (!mounted) return;
    setState(() {
      _accounts = accounts;
      for (final account in accounts) {
        _nameControllers[account.method] = TextEditingController(
          text: account.accountName,
        );
        _numberControllers[account.method] = TextEditingController(
          text: account.accountNumber,
        );
      }
    });
  }

  @override
  void dispose() {
    for (final c in _nameControllers.values) {
      c.dispose();
    }
    for (final c in _numberControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      for (final account in _accounts!) {
        await _repository.update(
          account.method,
          accountName: _nameControllers[account.method]!.text.trim(),
          accountNumber: _numberControllers[account.method]!.text.trim(),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment account details saved.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(
        title: 'Payment Settings',
        showBackButton: true,
      ),
      body: _accounts == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'These account details are shown to customers who '
                      'choose JazzCash/EasyPaisa at checkout.',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    ..._accounts!.map(_buildAccountSection),
                    const SizedBox(height: AppSpacing.lg),
                    CustomButton(
                      text: _isSaving ? 'Saving...' : 'Save Changes',
                      onPressed: _isSaving ? () {} : _save,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAccountSection(PaymentAccount account) {
    final label = account.method == 'jazzcash' ? 'JazzCash' : 'EasyPaisa';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _nameControllers[account.method],
            decoration: const InputDecoration(
              labelText: 'Account Name',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _numberControllers[account.method],
            decoration: const InputDecoration(
              labelText: 'Account Number',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}
