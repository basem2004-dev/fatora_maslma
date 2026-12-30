import '../core/utils/shekel.dart';
import 'transaction_model.dart';

// حالة العميل: مسدد، عليه دين، له رصيد
enum CustomerStatus { settled, debt, credit }

// بيانات العميل
class CustomerModel {
  const CustomerModel({
    required this.name,
    this.phone,
    this.id,
    this.balanceAgorot = 0,
    this.isArchived = false,
    this.transactions = const [],
  });

  final String name;
  final String? phone;
  final String? id;
  final int balanceAgorot;
  final bool isArchived;
  final List<TransactionModel> transactions;

  // قراءة العميل من قاعدة البيانات
  factory CustomerModel.fromMap(Map data) {
    return CustomerModel(
      id: data['id'] as String,
      name: data['name'] as String,
      phone: data['phone'] as String?,
      balanceAgorot: data['balance'] as int,
      isArchived: data['isArchived'] as bool,
    );
  }

  String get balance => Shekel.format(balanceAgorot).replaceFirst('-', '');

  CustomerStatus get status {
    if (balanceAgorot > 0) return CustomerStatus.debt;
    if (balanceAgorot < 0) return CustomerStatus.credit;
    return CustomerStatus.settled;
  }

  // نسخة من العميل مع سجل معاملاته
  CustomerModel withHistory(List<TransactionModel> history, {int? balance}) {
    return CustomerModel(
      id: id,
      name: name,
      phone: phone,
      balanceAgorot: balance ?? balanceAgorot,
      isArchived: isArchived,
      transactions: history,
    );
  }

  // نسخة من العميل باسم أو رقم جديد
  CustomerModel withContact({required String name, required String? phone}) {
    return CustomerModel(
      name: name,
      phone: phone,
      id: id,
      balanceAgorot: balanceAgorot,
      isArchived: isArchived,
      transactions: transactions,
    );
  }

  // نسخة من العميل مؤرشفة أو نشطة
  CustomerModel withArchiveStatus(bool archived) {
    return CustomerModel(
      name: name,
      phone: phone,
      id: id,
      balanceAgorot: balanceAgorot,
      isArchived: archived,
      transactions: transactions,
    );
  }
}
