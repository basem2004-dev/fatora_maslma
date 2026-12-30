import '../core/utils/shekel.dart';
import 'transaction_type.dart';

// بيانات المعاملة
class TransactionModel {
  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
    required this.balanceAfter,
  });

  final String? id;
  final TransactionType type;
  final String amount;
  final String description;
  final DateTime createdAt;
  final String balanceAfter;

  // قراءة المعاملة من قاعدة البيانات
  factory TransactionModel.fromMap(Map data, int balance) {
    return TransactionModel(
      id: data['id'] as String?,
      type: TransactionType.values.byName(data['type'] as String),
      amount: Shekel.format(data['amount'] as int),
      description: data['description'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int),
      balanceAfter: Shekel.format(balance),
    );
  }
}
