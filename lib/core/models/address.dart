class Address {
  final String id;
  final String customerId;
  final String label;
  final String addressText;
  final String? phone;
  final bool isDefault;

  const Address({
    required this.id,
    required this.customerId,
    required this.label,
    required this.addressText,
    this.phone,
    required this.isDefault,
  });

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      label: map['label'] as String,
      addressText: map['address_text'] as String,
      phone: map['phone'] as String?,
      isDefault: map['is_default'] as bool? ?? false,
    );
  }
}
