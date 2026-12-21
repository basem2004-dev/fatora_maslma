import 'transaction_type.dart';

// البيانات التي يحتاجها صف المعاملة في الصفحة الرئيسية.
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
