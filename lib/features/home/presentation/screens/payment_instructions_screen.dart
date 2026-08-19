import 'package:flutter/material.dart';

import 'package:groccery/core/models/payment_account.dart';
import 'package:groccery/core/services/payment_account_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/custom_button.dart';
import 'package:groccery/features/home/presentation/screens/payment_proof_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Shows the owner's receiving account details for JazzCash/EasyPaisa and
/// asks the customer to send the payment manually before proceeding to
/// submit proof of payment.
class PaymentInstructionsScreen extends StatefulWidget {
  final String orderId;
  final String paymentMethod; // 'jazzcash' | 'easypaisa'
  final double amount;

  const PaymentInstructionsScreen({
    super.key,
    required this.orderId,
    required this.paymentMethod,
    required this.amount,
  });

  @override
  State<PaymentInstructionsScreen> createState() =>
      _PaymentInstructionsScreenState();
}

class _PaymentInstructionsScreenState extends State<PaymentInstructionsScreen> {
  final _repository = PaymentAccountRepository();
  PaymentAccount? _account;
  bool _isLoading = true;

  String get _methodLabel =>
      widget.paymentMethod == 'jazzcash' ? 'JazzCash' : 'EasyPaisa';
  Color get _methodColor => widget.paymentMethod == 'jazzcash'
      ? const Color(0xFFED1C24)
      : const Color(0xFF00A651);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final account = await _repository.fetchByMethod(widget.paymentMethod);
    if (!mounted) return;
    setState(() {
      _account = account;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        title: '$_methodLabel Payment',
        showBackButton: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: _methodColor,
                        borderRadius: BorderRadius.circular(
                          AppDecorations.radiusLarge,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Amount to Send',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rs. ${widget.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppDecorations.radiusLarge,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Send payment to this account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _detailRow(
                            'Account Name',
                            _account?.accountName ?? '—',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _detailRow(
                            'Account Number',
                            _account?.accountNumber ?? '—',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          AppDecorations.radiusMedium,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Iconsax.info_circle,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Send the exact amount via your $_methodLabel app, '
                              'then tap "I\'ve Sent Payment" below and submit your '
                              'transaction ID + a screenshot for verification.',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    CustomButton(
                      text: "I've Sent Payment",
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentProofScreen(
                              orderId: widget.orderId,
                              paymentMethod: widget.paymentMethod,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }
}
