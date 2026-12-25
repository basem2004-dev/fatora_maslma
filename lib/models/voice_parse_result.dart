import '../core/utils/shekel.dart';
import 'transaction_type.dart';

class VoiceParseResult {
  const VoiceParseResult({
    required this.success,
    required this.message,
    required this.transaction,
  });

  const VoiceParseResult.failed(this.message)
    : success = false,
      transaction = const ParsedVoiceTransaction();

  final bool success;
  final String message;
  final ParsedVoiceTransaction transaction;

  factory VoiceParseResult.fromMap(Map<String, dynamic> data) {
    final transaction = data['transaction'];
    if (transaction is! Map) {
      throw const FormatException('بيانات المعاملة غير صالحة');
    }

    return VoiceParseResult(
      success: data['success'] == true,
      message: data['messageAr'] as String? ?? '',
      transaction: ParsedVoiceTransaction.fromMap(
        Map<String, dynamic>.from(transaction),
      ),
    );
  }
}

class ParsedVoiceTransaction {
  const ParsedVoiceTransaction({
    this.type,
    this.amount,
    this.customerId,
    this.customerName,
    this.product,
  });

  final TransactionType? type;
  final String? amount;
  final String? customerId;
  final String? customerName;
  final String? product;

  factory ParsedVoiceTransaction.fromMap(Map<String, dynamic> data) {
    final typeName = (data['type'] as String?)?.toLowerCase();
    TransactionType? type;
    for (final value in TransactionType.values) {
      if (value.name == typeName) {
        type = value;
        break;
      }
    }

    final amount = data['amountInShekels'];
    final agorot = data['amount'];
    return ParsedVoiceTransaction(
      type: type,
      amount: amount is String
          ? amount
          : agorot is num
          ? Shekel.format(agorot.toInt())
          : null,
      customerId: data['matchedCustomerId'] as String?,
      customerName: data['customerName'] as String?,
      product: data['product'] as String?,
    );
  }
}
