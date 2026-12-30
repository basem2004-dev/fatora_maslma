import 'package:fatora/components/transaction/transaction_amount_field.dart';
import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/core/utils/name_formatter.dart';
import 'package:fatora/core/utils/shekel.dart';
import 'package:fatora/models/customer_model.dart';
import 'package:fatora/models/transaction_type.dart';
import 'package:fatora/repositories/fatora_repository.dart';
import 'package:fatora/screens/add_customer/add_customer_screen.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:fatora/screens/transactions/record_transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const channel = MethodChannel('fatora/room');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: screen),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  void expectErrorSnackBar(WidgetTester tester) {
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.backgroundColor, AppTheme.lightTheme.colorScheme.error);
  }

  test('المبلغ يميّز فاصلة الآلاف عن الفاصلة العشرية', () {
    const amounts = {
      '1,000': ('1000', 100000),
      '1,000.50': ('1000.50', 100050),
      '12,345,678': ('12345678', 1234567800),
      '١٬٠٠٠': ('1000', 100000),
      '١،٠٠٠': ('1000', 100000),
      '12,50': ('12.50', 1250),
      '١٢٫٥٠': ('12.50', 1250),
      '25': ('25', 2500),
      '.5': ('.5', 50),
    };
    amounts.forEach((text, expected) {
      expect(Shekel.normalize(text), expected.$1, reason: text);
      expect(Shekel.parse(text), expected.$2, reason: text);
    });
  });

  test('المبلغ غير الواضح مرفوض', () {
    const amounts = [
      '',
      '0,500',
      '1,0000',
      '1,00,000',
      '1000,000',
      '12.',
      '1.000',
      'abc',
    ];
    for (final text in amounts) {
      expect(Shekel.parse(text), isNull, reason: text);
    }
  });

  testWidgets('كتابة الآلاف حرفًا حرفًا لا تغيّر المبلغ', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await open(
      tester,
      Scaffold(body: TransactionAmountField(controller: controller)),
    );
    for (final amount in ['1,000.50', '12,345', '١٬٠٠٠', '١٢٫٥٠']) {
      controller.clear();
      for (var end = 1; end <= amount.length; end++) {
        final text = amount.substring(0, end);
        await tester.enterText(find.byType(TextField), text);
        expect(controller.text, text);
      }
    }
    await tester.enterText(find.byType(TextField), '1,000');
    expect(Shekel.parse(controller.text), 100000);
  });

  testWidgets('التأكيد يعرض 1000 وفشل الحفظ يظهر بلون الخطأ', (tester) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'addTransaction');
      expect(call.arguments['amount'], '1000');
      throw PlatformException(code: 'addTransaction', message: 'فشل الحفظ');
    });
    const customer = CustomerModel(id: 'a', name: 'أحمد');
    await open(
      tester,
      RecordTransactionScreen(
        customers: const [customer],
        initialCustomer: customer,
        repository: FatoraRepository(),
        onAddCustomer: () async => null,
      ),
    );
    await tester.enterText(find.byType(TextField).first, '1,000');
    await tap(tester, 'متابعة');
    expect(find.text('1000 ₪'), findsWidgets);
    await tap(tester, 'تأكيد الحفظ');
    expect(find.text('فشل الحفظ'), findsOneWidget);
    expectErrorSnackBar(tester);
  });

  testWidgets('رصيد العميل الدائن يظهر بكلمة له بدل السالب', (tester) async {
    const customer = CustomerModel(id: 'a', name: 'أحمد', balanceAgorot: -2050);
    await open(
      tester,
      RecordTransactionScreen(
        customers: const [customer],
        initialCustomer: customer,
        initialType: TransactionType.payment,
        repository: FatoraRepository(),
        onAddCustomer: () async => null,
      ),
    );
    expect(find.text('20.50 ₪ له'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '10');
    await tester.pumpAndSettle();
    expect(find.text('30.50 ₪ له'), findsOneWidget);
    await tap(tester, 'متابعة');
    expect(find.text('30.50 ₪ له'), findsNWidgets(2));
    expect(find.textContaining('-'), findsNothing);
  });

  testWidgets('فشل حفظ العميل يظهر بلون الخطأ والعنوان بحجمه الصحيح', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: call.method);
    });
    await open(tester, AddCustomerScreen(repository: FatoraRepository()));
    final title = tester.widget<RichText>(
      find.descendant(of: find.byType(AppBar), matching: find.byType(RichText)),
    );
    expect(title.text.style?.fontSize, 22);
    await tester.enterText(find.byType(TextField).first, 'أحمد');
    await tap(tester, 'إضافة العميل');
    expect(find.text('تعذّر حفظ العميل، حاول مرة أخرى'), findsOneWidget);
    expectErrorSnackBar(tester);
  });

  test('اختصار الاسم يحافظ على الحروف والإيموجي', () {
    expect(NameFormatter.initials('متجر النور'), 'ما');
    expect(NameFormatter.initials(' متجر '), 'مت');
    expect(NameFormatter.initials('🛒 🍎'), '🛒🍎');
    expect(NameFormatter.initials(''), '');
  });

  testWidgets('اسم متجر يبدأ بإيموجي يظهر دون أخطاء', (tester) async {
    SharedPreferences.setMockInitialValues({'storeName': '🛒 متجر'});
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'allTransactions') return [];
      return {'customers': [], 'recent': []};
    });
    await open(tester, const MainScreen());
    expect(find.text('🛒م'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
