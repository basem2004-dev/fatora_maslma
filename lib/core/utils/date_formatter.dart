// كتابة التاريخ بشكل يوم/شهر/سنة
class DateFormatter {
  static String dayMonthYear(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}
