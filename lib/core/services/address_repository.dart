import 'package:groccery/core/models/address.dart';
import 'package:groccery/core/services/supabase_client.dart';

class AddressRepository {
  Future<List<Address>> fetchMyAddresses() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final rows = await supabase
        .from('addresses')
        .select()
        .eq('customer_id', userId)
        .order('is_default', ascending: false)
        .order('created_at');
    return (rows as List)
        .map((row) => Address.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<Address?> fetchDefaultAddress() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await supabase
        .from('addresses')
        .select()
        .eq('customer_id', userId)
        .eq('is_default', true)
        .maybeSingle();
    return row == null ? null : Address.fromMap(row);
  }

  Future<void> addAddress({
    required String label,
    required String addressText,
    String? phone,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('You must be logged in to add an address.');
    }
    // The customer's very first address becomes their default automatically.
    final existing = await supabase
        .from('addresses')
        .select('id')
        .eq('customer_id', userId)
        .limit(1);
    final isFirst = (existing as List).isEmpty;

    await supabase.from('addresses').insert({
      'customer_id': userId,
      'label': label,
      'address_text': addressText,
      'phone': phone,
      'is_default': isFirst,
    });
  }

  Future<void> setDefault(String addressId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    await supabase
        .from('addresses')
        .update({'is_default': false})
        .eq('customer_id', userId);
    await supabase
        .from('addresses')
        .update({'is_default': true})
        .eq('id', addressId);
  }

  Future<void> deleteAddress(String addressId) async {
    await supabase.from('addresses').delete().eq('id', addressId);
  }
}
