import 'transaction_type.dart';

// معاملة ضمن آخر 3 معاملات
class RecentTransaction {
  const RecentTransaction({
    this.customerId,
    required this.customerName,
    required this.type,
    required this.amount,
  });

  final String? customerId;
  final String customerName;
  final TransactionType type;
  final String amount;
}
