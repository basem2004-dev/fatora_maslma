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
    final agorot = Shekel.parse(data['amount'] as String? ?? '');
    final amount = agorot == null || agorot == 0 ? null : Shekel.format(agorot);
    // البيانات التي لم تُفهم من الكلام
    final missing = [
      if (type == null) 'نوع المعاملة',
      if (amount == null) 'المبلغ',
    ];

    return VoiceParseResult(
      type: type,
      amount: amount,
      customerName: _text(data['customerName']),
      product: _text(data['product']),
      message: missing.isEmpty ? '' : 'أكمل ما لم يتضح: ${missing.join('، ')}.',
    );
  }

  static String? _text(Object? value) {
    final text = (value as String?)?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
