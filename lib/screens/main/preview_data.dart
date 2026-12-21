import '../../models/customer_model.dart';
import '../../models/recent_transaction.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_type.dart';

// أمثلة ثابتة لعرض حالات الواجهة، ولا تتغير الأرصدة عند تجربة النماذج.
abstract final class PreviewData {
  static const totalDebt = '445';

  static const recentTransactions = [
    RecentTransaction(
      customerName: 'أبو محمد',
      type: TransactionType.debt,
      amount: '85',
    ),
    RecentTransaction(
      customerName: 'أبو محمد',
      type: TransactionType.payment,
      amount: '150',
    ),
  ];

  static final customers = [
    CustomerModel(
      name: 'أبو محمد',
      phone: '059 123 4567',
      balance: '250',
      status: CustomerStatus.debt,
      archivePrompt: ArchivePrompt.debtWarning,
      transactions: [
        TransactionModel(
          type: TransactionType.debt,
          amount: '85',
          description: 'سكر و أرز',
          createdAt: DateTime(2026, 12, 12, 10),
          balanceAfter: '250',
        ),
        TransactionModel(
          type: TransactionType.payment,
          amount: '150',
          description: '',
          createdAt: DateTime(2026, 12, 10, 14),
          balanceAfter: '165',
        ),
        TransactionModel(
          type: TransactionType.paid,
          amount: '40',
          description: 'قهوة وشاي',
          createdAt: DateTime(2026, 12, 8, 9),
          balanceAfter: '315',
        ),
        TransactionModel(
          type: TransactionType.debt,
          amount: '315',
          description: 'زيت وطحين',
          createdAt: DateTime(2026, 12, 2, 16),
          balanceAfter: '315',
        ),
      ],
    ),
    const CustomerModel(
      name: 'سعيد العطار',
      phone: '056 765 4321',
      balance: '120',
      status: CustomerStatus.debt,
      archivePrompt: ArchivePrompt.debtWarning,
    ),
    const CustomerModel(
      name: 'فاطمة حسن',
      phone: '056 222 3344',
      balance: '30',
      status: CustomerStatus.credit,
      archivePrompt: ArchivePrompt.creditWarning,
    ),
    const CustomerModel(
      name: 'يوسف النجار',
      phone: '059 555 0101',
      balance: '75',
      status: CustomerStatus.debt,
      archivePrompt: ArchivePrompt.debtWarning,
    ),
    CustomerModel(
      name: 'أم خالد',
      phone: '059 987 6543',
      isArchived: true,
      transactions: [
        TransactionModel(
          type: TransactionType.payment,
          amount: '85',
          description: '',
          createdAt: DateTime(2026, 12, 10, 11),
          balanceAfter: '0',
        ),
        TransactionModel(
          type: TransactionType.debt,
          amount: '85',
          description: 'سكر و أرز',
          createdAt: DateTime(2026, 12, 8, 10),
          balanceAfter: '85',
        ),
      ],
    ),
  ];
}
