import 'package:flutter/material.dart';

import 'package:groccery/core/models/order_status.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Ordered progress stepper for an order's lifecycle, branching by
/// payment method (COD vs JazzCash/EasyPaisa have different step counts).
/// Renders a rejected/cancelled banner instead of steps when relevant.
class OrderStatusTimeline extends StatelessWidget {
  final OrderStatus status;
  final String paymentMethod;
  final String? rejectionReason;

  const OrderStatusTimeline({
    super.key,
    required this.status,
    required this.paymentMethod,
    this.rejectionReason,
  });

  static const _stepIcons = {
    OrderStatus.pending: Iconsax.receipt_1,
    OrderStatus.awaitingPayment: Iconsax.timer,
    OrderStatus.paymentReview: Iconsax.tick_square,
    OrderStatus.confirmed: Iconsax.tick_circle,
    OrderStatus.shipped: Iconsax.truck_fast,
    OrderStatus.delivered: Iconsax.home,
  };

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return _banner(
        icon: Iconsax.close_circle,
        color: const Color(0xFFE74C3C),
        text: 'This order was cancelled.',
      );
    }

    final steps = OrderStatus.timelineFor(paymentMethod);

    Widget timeline;
    if (status == OrderStatus.paymentRejected) {
      // Payment was rejected — show the rejection banner instead of the
      // normal step row; the caller is responsible for offering a
      // "resubmit proof" action below this widget.
      timeline = _banner(
        icon: Iconsax.danger,
        color: const Color(0xFFE74C3C),
        text: rejectionReason?.isNotEmpty == true
            ? 'Payment rejected: $rejectionReason'
            : 'Payment was rejected. Please resubmit your payment proof.',
      );
    } else {
      final currentStep = steps.indexOf(status);
      timeline = _buildSteps(steps, currentStep < 0 ? 0 : currentStep);
    }

    return timeline;
  }

  Widget _buildSteps(List<OrderStatus> steps, int currentStep) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isEven) {
            final stepIndex = index ~/ 2;
            final isCompleted = stepIndex <= currentStep;
            final step = steps[stepIndex];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFF2ECC71)
                        : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _stepIcons[step] ?? Icons.circle,
                    color: isCompleted ? Colors.white : Colors.grey[600],
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  // Width-only constraint — height is left intrinsic so a
                  // 2-line label (e.g. "Awaiting Payment") gets the space it
                  // actually needs instead of being clipped by a fixed box.
                  width: 72,
                  child: Text(
                    step.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? const Color(0xFF2ECC71)
                          : Colors.grey[600],
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            );
          } else {
            final prevStepIndex = index ~/ 2;
            final isCompleted = prevStepIndex < currentStep;
            return Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Container(
                width: 32,
                height: 3,
                color: isCompleted ? const Color(0xFF2ECC71) : Colors.grey[300],
              ),
            );
          }
        }),
      ),
    );
  }

  Widget _banner({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
