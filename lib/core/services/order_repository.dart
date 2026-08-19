import 'dart:math';
import 'dart:typed_data';

import 'package:groccery/core/models/order.dart';
import 'package:groccery/core/models/order_item.dart';
import 'package:groccery/core/services/supabase_client.dart';

class OrderRepository {
  /// Places an order for the current customer from their cart items.
  /// Each [cartItems] entry must contain: id (product id), price, quantity.
  /// Returns the new order's id. [paymentMethod] is 'cod', 'jazzcash', or
  /// 'easypaisa' — online methods start life as `awaiting_payment` rather
  /// than `pending` since they need a payment proof before the owner can
  /// act on them.
  Future<String> createOrder(
    List<Map<String, dynamic>> cartItems, {
    required String paymentMethod,
    String? deliveryAddress,
    String? deliveryPhone,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('You must be logged in to place an order.');
    }
    if (cartItems.isEmpty) {
      throw StateError('Your cart is empty.');
    }

    final total = cartItems.fold<double>(
      0,
      (sum, item) => sum + (item['price'] as num) * (item['quantity'] as num),
    );

    final orderRow = await supabase
        .from('orders')
        .insert({
          'customer_id': userId,
          'status': paymentMethod == 'cod' ? 'pending' : 'awaiting_payment',
          'total': total,
          'payment_method': paymentMethod,
          'delivery_address': deliveryAddress,
          'delivery_phone': deliveryPhone,
        })
        .select()
        .single();
    final orderId = orderRow['id'] as String;

    final itemRows = cartItems
        .map(
          (item) => {
            'order_id': orderId,
            'product_id': item['id'],
            'quantity': item['quantity'],
            'unit_price': item['price'],
          },
        )
        .toList();
    await supabase.from('order_items').insert(itemRows);

    return orderId;
  }

  Future<List<Order>> fetchMyOrders() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final rows = await supabase
        .from('orders')
        .select()
        .eq('customer_id', userId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => Order.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Realtime stream of the current customer's orders, newest first.
  Stream<List<Order>> watchMyOrders() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('customer_id', userId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((row) => Order.fromMap(row)).toList());
  }

  /// Realtime stream of a single order (for the detail screen).
  Stream<Order?> watchOrder(String orderId) {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .map((rows) => rows.isEmpty ? null : Order.fromMap(rows.first));
  }

  Future<List<OrderItem>> fetchOrderItems(String orderId) async {
    final rows = await supabase
        .from('order_items')
        .select('*, products(name)')
        .eq('order_id', orderId);
    return (rows as List)
        .map((row) => OrderItem.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Owner-only: all orders across all customers.
  Future<List<Order>> fetchAllOrders() async {
    final rows = await supabase
        .from('orders')
        .select()
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => Order.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Owner-only: realtime stream of every order, newest first.
  Stream<List<Order>> watchAllOrders() {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map((row) => Order.fromMap(row)).toList());
  }

  /// Owner-only: generic status update (used for the simple transitions;
  /// prefer the named methods below for anything with side-effect columns).
  Future<void> updateOrderStatus(String orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);
  }

  /// Customer: uploads a payment screenshot to the private
  /// `payment-proofs` bucket and records the transaction id/time, moving
  /// the order to `payment_review`. Works for both first submission and
  /// resubmission after a rejection.
  Future<void> submitPaymentProof({
    required String orderId,
    required String transactionId,
    required DateTime submittedAt,
    required Uint8List screenshotBytes,
    required String fileExtension,
  }) async {
    final uniqueId =
        '${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(1 << 32)}';
    final path = '$orderId/$uniqueId.$fileExtension';
    await supabase.storage
        .from('payment-proofs')
        .uploadBinary(path, screenshotBytes);

    await supabase
        .from('orders')
        .update({
          'payment_transaction_id': transactionId,
          'payment_submitted_at': submittedAt.toUtc().toIso8601String(),
          'payment_screenshot_url': path,
          'payment_rejection_reason': null,
          'status': 'payment_review',
        })
        .eq('id', orderId);
  }

  /// A signed, time-limited URL for a payment proof screenshot (the
  /// bucket is private, so there is no public URL to read directly).
  Future<String> getPaymentProofUrl(String path) async {
    return supabase.storage.from('payment-proofs').createSignedUrl(path, 3600);
  }

  /// Owner-only: approve a submitted payment proof.
  Future<void> approvePayment(String orderId) async {
    await supabase
        .from('orders')
        .update({'status': 'confirmed'})
        .eq('id', orderId);
  }

  /// Owner-only: reject a submitted payment proof with a reason; the
  /// customer can resubmit proof on the same order afterward.
  Future<void> rejectPayment(String orderId, String reason) async {
    await supabase
        .from('orders')
        .update({
          'status': 'payment_rejected',
          'payment_rejection_reason': reason,
        })
        .eq('id', orderId);
  }

  /// Owner-only: mark a confirmed order as shipped.
  Future<void> markShipped(String orderId) async {
    await supabase
        .from('orders')
        .update({
          'status': 'shipped',
          'shipped_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', orderId);
  }

  /// Customer-only: confirm receipt of a shipped order.
  Future<void> markDelivered(String orderId) async {
    await supabase
        .from('orders')
        .update({
          'status': 'delivered',
          'delivered_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', orderId);
  }

  /// Owner-only: cancel an order.
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, 'cancelled');
  }

  /// Owner-only: maps customer id -> display name/email, for labeling
  /// orders in the owner's UI (the `orders` table only stores customer_id).
  Future<Map<String, String>> fetchCustomerDirectory() async {
    final rows = await supabase
        .from('profiles')
        .select('id, full_name')
        .eq('role', 'customer');
    return {
      for (final row in rows as List)
        (row as Map<String, dynamic>)['id']
            as String: (row['full_name'] as String?)?.trim().isNotEmpty == true
            ? row['full_name'] as String
            : 'Customer',
    };
  }
}
