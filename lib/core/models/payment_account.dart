class PaymentAccount {
  final String method; // 'jazzcash' | 'easypaisa'
  final String accountName;
  final String accountNumber;

  const PaymentAccount({
    required this.method,
    required this.accountName,
    required this.accountNumber,
  });

  factory PaymentAccount.fromMap(Map<String, dynamic> map) {
    return PaymentAccount(
      method: map['method'] as String,
      accountName: map['account_name'] as String,
      accountNumber: map['account_number'] as String,
    );
  }
}
