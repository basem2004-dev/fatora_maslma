import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/utils/shekel.dart';
import '../models/customer_model.dart';
import '../models/recent_transaction.dart';
import '../models/transaction_entry.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';
import '../models/voice_parse_result.dart';

// التعامل مع قاعدة البيانات المحفوظة على الجهاز
class FatoraRepository {
  static const _channel = MethodChannel('fatora/room');

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final customers = <CustomerModel>[];
  final recent = <RecentTransaction>[];

  // إجمالي ديون العملاء غير المؤرشفين
  String get totalDebt {
    int total = 0;
    for (final customer in customers) {
      if (!customer.isArchived && customer.balanceAgorot > 0) {
        total += customer.balanceAgorot;
        if (total < 0) return '—';
      }
    }
    return Shekel.format(total);
  }

  // تحميل العملاء وآخر المعاملات
  Future<void> load() async {
    final data = await _channel.invokeMapMethod<String, List>('load');
    _applyData(data!);
  }

  void _applyData(Map<String, List> data) {
    final loadedCustomers = <CustomerModel>[];
    for (final Map row in data['customers']!) {
      loadedCustomers.add(CustomerModel.fromMap(row));
    }
    _updateRecent(data['recent']!, loadedCustomers);
    customers.clear();
    customers.addAll(loadedCustomers);
  }

  void _updateRecent(List rows, List<CustomerModel> customerList) {
    final customerNames = <String, String>{};
    for (final customer in customerList) {
      customerNames[customer.id!] = customer.name;
    }
    final loadedRecent = <RecentTransaction>[];
    for (final Map row in rows) {
      final customerId = row['customerId'] as String;
      final transaction = RecentTransaction(
        customerId: customerId,
        customerName: customerNames[customerId]!,
        type: TransactionType.values.byName(row['type'] as String),
        amount: Shekel.format(row['amount'] as int),
      );
      loadedRecent.add(transaction);
    }

    recent.clear();
    recent.addAll(loadedRecent);
  }

  // حفظ نسخة احتياطية
  Future<bool> exportBackup() async {
    return await _channel.invokeMethod<bool>('exportBackup') == true;
  }

  // اختيار ملف النسخة الاحتياطية
  Future<String?> pickBackup() => _channel.invokeMethod<String>('pickBackup');

  // استيراد النسخة الاحتياطية
  Future<void> importBackup() async {
    final data = await _channel.invokeMapMethod<String, List>('importBackup');
    _applyData(data!);
  }

  // حذف كل البيانات
  Future<void> deleteAllData() async {
    await _channel.invokeMethod<void>('deleteAllData');
    customers.clear();
    recent.clear();
  }

  // تحميل كل المعاملات
  Future<List<TransactionEntry>> loadAllTransactions() async {
    final rows = await _channel.invokeListMethod<Map>('allTransactions');
    final byId = <String, CustomerModel>{};
    final balances = <String, int>{};
    for (final customer in customers) {
      final id = customer.id!;
      byId[id] = customer;
      balances[id] = customer.balanceAgorot;
    }
    final entries = <TransactionEntry>[];
    for (final row in rows!) {
      final id = row['customerId'] as String;
      final balance = balances[id]!;
      final transaction = TransactionModel.fromMap(row, balance);
      entries.add(
        TransactionEntry(customer: byId[id]!, transaction: transaction),
      );
      // حساب رصيد العميل قبل هذه المعاملة
      balances[id] =
          balance - Shekel.change(transaction.type, row['amount'] as int);
    }
    return entries;
  }

  // تعديل معاملة
  Future<void> updateTransaction(
    CustomerModel customer,
    TransactionModel transaction,
  ) async {
    final data = await _channel.invokeMapMethod<String, List>(
      'updateTransaction',
      {
        'customerId': customer.id!,
        'transactionId': transaction.id!,
        'type': transaction.type.name,
        'amount': Shekel.normalize(transaction.amount),
        'description': transaction.description,
        'createdAt': transaction.createdAt.millisecondsSinceEpoch,
      },
    );
    _applyData(data!);
  }

  // حذف معاملة
  Future<void> deleteTransaction(String transactionId) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'deleteTransaction',
      {'transactionId': transactionId},
    );
    final customerId = result!['customerId'] as String;
    final newBalance = result['balance'] as int;
    final index = customers.indexWhere((customer) => customer.id == customerId);
    // نفرّغ السجل حتى يُحمّل بالأرصدة الجديدة
    customers[index] = customers[index].withHistory(
      const [],
      balance: newBalance,
    );
    _updateRecent(result['recent'] as List, customers);
  }

  // إضافة عميل
  Future<CustomerModel> addCustomer(String name, String? phone) async {
    final data = await _channel.invokeMapMethod<String, dynamic>(
      'addCustomer',
      {'name': name, 'phone': phone},
    );
    final customer = CustomerModel.fromMap(data!);
    customers.insert(0, customer);
    return customer;
  }

  // تعديل اسم العميل ورقمه
  Future<CustomerModel> updateCustomer(
    CustomerModel customer,
    String name,
    String? phone,
  ) async {
    final id = customer.id!;
    await _channel.invokeMethod<void>('updateCustomer', {
      'customerId': id,
      'name': name,
      'phone': phone,
    });

    final index = customers.indexWhere((item) => item.id == id);
    final updated = customers[index].withContact(name: name, phone: phone);
    customers[index] = updated;
    for (var i = 0; i < recent.length; i++) {
      final item = recent[i];
      if (item.customerId == id) {
        recent[i] = RecentTransaction(
          customerId: id,
          customerName: name,
          type: item.type,
          amount: item.amount,
        );
      }
    }
    return updated;
  }

  // أرشفة العميل أو استعادته
  Future<void> setArchived(CustomerModel customer, bool archived) async {
    await _channel.invokeMethod<void>(archived ? 'archive' : 'restore', {
      'customerId': customer.id!,
    });
    final index = customers.indexWhere((item) => item.id == customer.id);
    customers[index] = customers[index].withArchiveStatus(archived);
  }

  // تحميل سجل معاملات العميل
  Future<void> loadHistory(CustomerModel customer) async {
    final rows = await _channel.invokeListMethod<Map>('history', {
      'customerId': customer.id!,
    });
    var balance = customer.balanceAgorot;
    final history = <TransactionModel>[];
    for (final row in rows!) {
      final transaction = TransactionModel.fromMap(row, balance);
      history.add(transaction);
      balance -= Shekel.change(transaction.type, row['amount'] as int);
    }
    final index = customers.indexWhere((item) => item.id == customer.id);
    customers[index] = customer.withHistory(history);
  }

  // تحليل كلام المستخدم، وعند الفشل تظهر رسالة ويكمل المستخدم يدويًا
  Future<VoiceParseResult> parseVoice(String text) async {
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>(
        'parseVoice',
        {'text': text},
      );
      return VoiceParseResult.fromMap(data!);
    } catch (error) {
      final reason = error is PlatformException ? error.message : null;
      return VoiceParseResult(
        message: reason ?? 'تعذّر تحليل المعاملة. أكمل البيانات يدويًا.',
      );
    }
  }

  // إضافة معاملة
  Future<void> addTransaction(
    CustomerModel customer,
    TransactionType type,
    String amount,
    String description,
  ) async {
    final data = await _channel.invokeMapMethod<String, dynamic>(
      'addTransaction',
      {
        'customerId': customer.id!,
        'type': type.name,
        'amount': Shekel.normalize(amount),
        'description': description,
      },
    );
    final balance = data!['balance'] as int;
    final saved = TransactionModel.fromMap(data, balance);
    final index = customers.indexWhere((item) => item.id == customer.id);
    final current = customers[index];
    customers[index] = current.withHistory([
      saved,
      ...current.transactions,
    ], balance: balance);
    recent.insert(
      0,
      RecentTransaction(
        customerId: current.id,
        customerName: current.name,
        type: saved.type,
        amount: saved.amount,
      ),
    );
    if (recent.length > 2) recent.removeLast();
  }
}
