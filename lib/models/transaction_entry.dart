import 'customer_model.dart';
import 'transaction_model.dart';

class TransactionEntry {
  const TransactionEntry({required this.customer, required this.transaction});

  final CustomerModel customer;
  final TransactionModel transaction;
}
