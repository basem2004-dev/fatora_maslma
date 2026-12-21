import 'transaction_type.dart';

class TransactionModel {
  const TransactionModel({
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
    required this.balanceAfter,
  });

  final TransactionType type;
  final String amount;
  final String description;
  final DateTime createdAt;
  final String balanceAfter;
}
