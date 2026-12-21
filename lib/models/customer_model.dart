import 'transaction_model.dart';

enum CustomerStatus { settled, debt, credit }

enum ArchivePrompt { confirm, debtWarning, creditWarning }

class CustomerModel {
  const CustomerModel({
    required this.name,
    this.phone,
    this.balance = '0',
    this.status = CustomerStatus.settled,
    this.archivePrompt = ArchivePrompt.confirm,
    this.isArchived = false,
    this.transactions = const [],
  });

  final String name;
  final String? phone;
  final String balance;
  final CustomerStatus status;
  final ArchivePrompt archivePrompt;
  final bool isArchived;
  final List<TransactionModel> transactions;

  CustomerModel withContact({required String name, required String? phone}) {
    return CustomerModel(
      name: name,
      phone: phone,
      balance: balance,
      status: status,
      archivePrompt: archivePrompt,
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
      archivePrompt: archivePrompt,
      isArchived: archived,
      transactions: transactions,
    );
  }
}
