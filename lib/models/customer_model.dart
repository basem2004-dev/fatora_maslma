import '../core/utils/shekel.dart';
import 'transaction_model.dart';

enum CustomerStatus { settled, debt, credit }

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
