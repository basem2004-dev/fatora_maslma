import '../core/utils/shekel.dart';
import 'transaction_type.dart';

// نتيجة تحليل التسجيل الصوتي
class VoiceParseResult {
  const VoiceParseResult({
    this.type,
    this.amount,
    this.customerName,
    this.product,
    this.message = '',
  });

  final TransactionType? type;
  final String? amount;
  final String? customerName;
  final String? product;
  final String message;

  factory VoiceParseResult.fromMap(Map data) {
    final type = TransactionType.values.asNameMap()[data['type']];
    final agorot = data['amount'] as int?;
    final amount = agorot == null ? null : Shekel.format(agorot);
    // البيانات التي لم تُفهم من الكلام
    final missing = [
      if (type == null) 'نوع المعاملة',
      if (amount == null) 'المبلغ',
    ];

    return VoiceParseResult(
      type: type,
      amount: amount,
      customerName: data['customerName'] as String?,
      product: data['product'] as String?,
      message: missing.isEmpty ? '' : 'أكمل ما لم يتضح: ${missing.join('، ')}.',
    );
  }
}
