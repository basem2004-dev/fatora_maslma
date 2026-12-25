import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/core/utils/shekel.dart';
import 'package:fatora/models/customer_model.dart';
import 'package:fatora/models/transaction_entry.dart';
import 'package:fatora/models/transaction_model.dart';
import 'package:fatora/models/transaction_type.dart';
import 'package:fatora/repositories/fatora_repository.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:fatora/screens/sales/sales_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

TransactionEntry entry(
  String name,
  TransactionType type,
  int amount,
  DateTime date,
) {
  return TransactionEntry(
    customer: CustomerModel.fromMap({
      'id': name,
      'name': name,
      'balance': 0,
      'isArchived': false,
    }),
    transaction: TransactionModel(
      type: type,
      amount: Shekel.format(amount),
      description: '',
      createdAt: date,
      balanceAfter: '0',
    ),
  );
}

void main() {
  Future<void> open(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(393, 852),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 10);
  final yesterday = DateTime(now.year, now.month, now.day - 1, 10);
  final lastMonth = DateTime(now.year, now.month - 1, 15);

  testWidgets('كشف اليوم يحسب الصافي ويصفّي حسب النوع ويتنقل بين الأيام', (
    tester,
  ) async {
    final entries = [
      entry('أحمد', TransactionType.debt, 3550, today),
      entry('خالد', TransactionType.payment, 2000, today),
      entry('سارة', TransactionType.paid, 700, today),
      entry('فاطمة', TransactionType.payment, 500, yesterday),
    ];
    await open(
      tester,
      SalesReportScreen(loadTransactions: () async => entries),
    );
    expect(find.text('عدد العمليات: 3'), findsOneWidget);
    expect(find.text('الصافي:'), findsOneWidget);
    expect(find.text('15.50 ₪'), findsOneWidget);
    expect(find.text('فاطمة'), findsNothing);

    await tester.tap(find.text('مدفوع').first);
    await tester.pumpAndSettle();
    expect(find.text('عدد العمليات: 1'), findsOneWidget);
    expect(find.text('المجموع:'), findsOneWidget);
    expect(find.text('أحمد'), findsNothing);

    await tester.tap(find.text('الكل'));
    await tester.tap(find.byTooltip('اليوم السابق'));
    await tester.pumpAndSettle();
    expect(find.text('فاطمة'), findsOneWidget);
    expect(find.text('-5 ₪'), findsOneWidget);

    await tester.tap(find.byTooltip('اليوم السابق'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد معاملات في هذه الفترة'), findsOneWidget);

    // التنقل يتوقف عند اليوم الحالي حتى مع الضغط الزائد.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('اليوم التالي'));
      await tester.pumpAndSettle();
    }
    expect(find.text('أحمد'), findsOneWidget);
  });

  testWidgets('كشف الشهر يعرض معاملات الشهر المختار فقط', (tester) async {
    final entries = [
      entry('أحمد', TransactionType.debt, 1000, today),
      entry('سارة', TransactionType.debt, 2500, lastMonth),
    ];
    await open(
      tester,
      SalesReportScreen(loadTransactions: () async => entries),
    );
    await tester.tap(find.text('حسب الشهر'));
    await tester.pumpAndSettle();
    expect(find.text('التاريخ'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('سارة'), findsNothing);

    await tester.tap(find.byTooltip('الشهر السابق'));
    await tester.pumpAndSettle();
    expect(find.text('أحمد'), findsNothing);
    expect(find.text('سارة'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('الشهر التالي'));
      await tester.pumpAndSettle();
    }
    expect(find.text('أحمد'), findsOneWidget);
  });

  testWidgets('عمود العميل يبقى ثابتًا عند التمرير والملاحظات آخر عمود', (
    tester,
  ) async {
    await open(
      tester,
      SalesReportScreen(
        loadTransactions: () async => [
          entry('أحمد', TransactionType.debt, 1000, today),
        ],
      ),
    );
    final customer = tester.getTopLeft(find.text('أحمد'));
    final amount = tester.getTopLeft(find.text('10 ₪').last);
    final notes = tester.getTopLeft(find.text('ملاحظات'));
    expect(notes.dx, lessThan(tester.getTopLeft(find.text('النوع')).dx));

    await tester.drag(find.text('أحمد'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('أحمد')), customer);
    expect(
      tester.getTopLeft(find.text('10 ₪').last).dx,
      greaterThan(amount.dx),
    );
    expect(tester.getTopLeft(find.text('ملاحظات')).dx, greaterThan(34));
  });

  testWidgets('الكشف الطويل يعمل على شاشة قصيرة، وفشل التحميل يمكن إعادته', (
    tester,
  ) async {
    var loads = 0;
    await open(
      tester,
      SalesReportScreen(
        loadTransactions: () async {
          if (++loads == 1) throw PlatformException(code: 'allTransactions');
          return List.generate(
            200,
            (index) => entry('عميل $index', TransactionType.debt, 100, today),
          );
        },
      ),
      size: const Size(640, 360),
    );
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('عدد العمليات: 200'), findsOneWidget);
    expect(find.text('200 ₪'), findsOneWidget);
    expect(find.text('عميل 199'), findsNothing);
  });

  testWidgets('الإعدادات تفتح كشف المبيعات من بيانات المستودع', (tester) async {
    const channel = MethodChannel('fatora/room');
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'allTransactions') {
        return [
          {
            'id': 't1',
            'customerId': 'a',
            'type': 'debt',
            'amount': 1250,
            'createdAt': today.millisecondsSinceEpoch,
          },
        ];
      }
      expect(call.method, 'load');
      return {
        'customers': [
          {'id': 'a', 'name': 'أحمد', 'balance': 1250, 'isArchived': false},
        ],
        'recent': [],
      };
    });
    SharedPreferences.setMockInitialValues({'storeName': 'متجر الاختبار'});
    expect(FatoraRepository.supported, isTrue);
    await open(tester, const MainScreen());
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كشف المبيعات'));
    await tester.pumpAndSettle();
    expect(find.text('عدد العمليات: 1'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
  });
}
