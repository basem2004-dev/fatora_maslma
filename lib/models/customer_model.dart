import 'transaction_model.dart';

enum CustomerStatus { settled, debt, credit }

class CustomerModel {
  const CustomerModel({
    required this.name,
    this.phone,
    this.balance = '0',
    this.status = CustomerStatus.settled,
    this.isArchived = false,
    this.transactions = const [],
  });

  final String name;
  final String? phone;
  final String balance;
  final CustomerStatus status;
  final bool isArchived;
  final List<TransactionModel> transactions;

  CustomerModel withContact({required String name, required String? phone}) {
    return CustomerModel(
      name: name,
      phone: phone,
      balance: balance,
      status: status,
      isArchived: isArchived,
      transactions: transactions,
    );
  }

  CustomerModel withArchiveStatus(bool archived) {
    return CustomerModel(
      name: name,
      phone: phone,
      balance: balance,
      status: status,
      isArchived: archived,
      transactions: transactions,
    );
  }
}
