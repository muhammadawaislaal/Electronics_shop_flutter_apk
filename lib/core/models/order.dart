import 'package:groccery/core/models/order_status.dart';

class Order {
  final String id;
  final String customerId;
  final OrderStatus status;
  final double total;
  final DateTime createdAt;
  final String paymentMethod;
  final String? paymentTransactionId;
  final DateTime? paymentSubmittedAt;
  final String? paymentScreenshotUrl;
  final String? paymentRejectionReason;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final String? deliveryAddress;
  final String? deliveryPhone;

  const Order({
    required this.id,
    required this.customerId,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.paymentMethod,
    this.paymentTransactionId,
    this.paymentSubmittedAt,
    this.paymentScreenshotUrl,
    this.paymentRejectionReason,
    this.shippedAt,
    this.deliveredAt,
    this.deliveryAddress,
    this.deliveryPhone,
  });

  bool get isOnlinePayment => paymentMethod != 'cod';

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      status: OrderStatus.fromString(map['status'] as String),
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      paymentMethod: map['payment_method'] as String? ?? 'cod',
      paymentTransactionId: map['payment_transaction_id'] as String?,
      paymentSubmittedAt: map['payment_submitted_at'] != null
          ? DateTime.parse(map['payment_submitted_at'] as String)
          : null,
      paymentScreenshotUrl: map['payment_screenshot_url'] as String?,
      paymentRejectionReason: map['payment_rejection_reason'] as String?,
      shippedAt: map['shipped_at'] != null
          ? DateTime.parse(map['shipped_at'] as String)
          : null,
      deliveredAt: map['delivered_at'] != null
          ? DateTime.parse(map['delivered_at'] as String)
          : null,
      deliveryAddress: map['delivery_address'] as String?,
      deliveryPhone: map['delivery_phone'] as String?,
    );
  }
}
