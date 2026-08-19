import 'package:groccery/core/models/payment_account.dart';
import 'package:groccery/core/services/supabase_client.dart';

class PaymentAccountRepository {
  Future<List<PaymentAccount>> fetchAll() async {
    final rows = await supabase.from('payment_accounts').select();
    return (rows as List)
        .map((row) => PaymentAccount.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<PaymentAccount?> fetchByMethod(String method) async {
    final row = await supabase
        .from('payment_accounts')
        .select()
        .eq('method', method)
        .maybeSingle();
    return row == null ? null : PaymentAccount.fromMap(row);
  }

  /// Owner-only: update the receiving account details for a method.
  Future<void> update(
    String method, {
    required String accountName,
    required String accountNumber,
  }) async {
    await supabase
        .from('payment_accounts')
        .update({'account_name': accountName, 'account_number': accountNumber})
        .eq('method', method);
  }
}
