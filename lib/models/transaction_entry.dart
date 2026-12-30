import 'customer_model.dart';
import 'transaction_model.dart';

// المعاملة مع عميلها
class TransactionEntry {
  const TransactionEntry({required this.customer, required this.transaction});

  final CustomerModel customer;
  final TransactionModel transaction;
}
