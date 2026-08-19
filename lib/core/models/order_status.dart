import 'package:flutter/material.dart';

enum OrderStatus {
  pending,
  awaitingPayment,
  paymentReview,
  paymentRejected,
  confirmed,
  shipped,
  delivered,
  cancelled;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.pending,
    );
  }

  String get name {
    switch (this) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.awaitingPayment:
        return 'awaiting_payment';
      case OrderStatus.paymentReview:
        return 'payment_review';
      case OrderStatus.paymentRejected:
        return 'payment_rejected';
      case OrderStatus.confirmed:
        return 'confirmed';
      case OrderStatus.shipped:
        return 'shipped';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.awaitingPayment:
        return 'Awaiting Payment';
      case OrderStatus.paymentReview:
        return 'Payment Under Review';
      case OrderStatus.paymentRejected:
        return 'Payment Rejected';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
      case OrderStatus.awaitingPayment:
        return const Color(0xFFF39C12);
      case OrderStatus.paymentReview:
        return const Color(0xFF3498DB);
      case OrderStatus.paymentRejected:
      case OrderStatus.cancelled:
        return const Color(0xFFE74C3C);
      case OrderStatus.confirmed:
      case OrderStatus.shipped:
        return const Color(0xFF2ECC71);
      case OrderStatus.delivered:
        return const Color(0xFF27AE60);
    }
  }

  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  /// Ordered steps for the status timeline, branching by payment method.
  static List<OrderStatus> timelineFor(String paymentMethod) {
    if (paymentMethod == 'cod') {
      return const [
        OrderStatus.pending,
        OrderStatus.confirmed,
        OrderStatus.shipped,
        OrderStatus.delivered,
      ];
    }
    return const [
      OrderStatus.awaitingPayment,
      OrderStatus.paymentReview,
      OrderStatus.confirmed,
      OrderStatus.shipped,
      OrderStatus.delivered,
    ];
  }
}
