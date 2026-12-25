import '../../models/transaction_type.dart';

// المبالغ أعداد صحيحة بالأغورات لتفادي أخطاء الكسور العشرية.
class Shekel {
  static String normalize(String text) {
    final value = text
        .trim()
        .replaceAll('٫', '.')
        .replaceAll(RegExp('[،٬]'), ',')
        .replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
          final digit = match[0]!;
          // كل مجموعة تبدأ بصفر وتنتهي بتسعة، وباقي القسمة يعطينا قيمة الرقم.
          const digits = '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹';
          return (digits.indexOf(digit) % 10).toString();
        });
    // الفاصلة في 1,000 للآلاف فنحذفها، أما في 12,50 فهي فاصلة عشرية.
    final thousands = RegExp(r'^[1-9][0-9]{0,2}(,[0-9]{3})+(\.[0-9]{1,2})?$');
    if (thousands.hasMatch(value)) return value.replaceAll(',', '');
    return value.replaceFirst(',', '.');
  }

  static int? parse(String text) {
    final value = normalize(text);
    final validAmount = RegExp(r'^[0-9]*(\.[0-9]{1,2})?$');
    if (value.isEmpty || !validAmount.hasMatch(value)) return null;
    final parts = value.split('.');
    // مثلًا في 12.5 نكمل الخانة الثانية بصفر، ثم نقرأ 1250 كعدد صحيح.
    final fraction = parts.length == 2 ? parts.last.padRight(2, '0') : '00';
    return int.tryParse(parts.first + fraction);
  }

  static String format(int agorot) {
    final sign = agorot < 0 ? '-' : '';
    final shekels = (agorot ~/ 100).abs();
    final fraction = agorot.remainder(100).abs();
    if (fraction == 0) return '$sign$shekels';
    return '$sign$shekels.${fraction.toString().padLeft(2, '0')}';
  }

  static int change(TransactionType type, int amount) {
    if (type == TransactionType.debt) return amount;
    if (type == TransactionType.payment) return -amount;
    return 0;
  }

  static String? preview(int current, TransactionType type, String text) {
    final amount = parse(text);
    if (amount == null || amount <= 0) return null;
    final delta = change(type, amount);
    final next = current + delta;
    // إذا انعكس اتجاه التغيير فقد تجاوز الحساب حدود الأعداد الصحيحة.
    if (delta > 0 && next < current) return null;
    if (delta < 0 && next > current) return null;
    return format(next);
  }
}
