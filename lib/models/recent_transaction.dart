import 'transaction_type.dart';

class RecentTransaction {
  const RecentTransaction({
    required this.customerName,
    required this.type,
    required this.amount,
  });

  final String customerName;
  final TransactionType type;
  final String amount;
}
