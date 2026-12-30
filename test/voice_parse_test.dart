import 'dart:async';

import 'package:fatora/components/customer/customer_card.dart';
import 'package:fatora/components/customer/customer_match_dialog.dart';
import 'package:fatora/components/transaction/transaction_type_selector.dart';
import 'package:fatora/components/transaction/voice_parse_dialog.dart';
import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/core/utils/name_formatter.dart';
import 'package:fatora/models/transaction_type.dart';
import 'package:fatora/models/voice_parse_result.dart';
import 'package:fatora/repositories/fatora_repository.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:fatora/screens/transactions/record_transaction_screen.dart';
import 'package:fatora/screens/transactions/voice_transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const channel = MethodChannel('fatora/room');
const words = 'سجل على خالد 35 شيكل سكر';

// يمثّل التحليل في Kotlin: يحفظ ما أُرسل إليه، ولا يرد إلا عند استدعاء reply.
class FakeParser {
  final requests = <Object?>[];
  final _response = Completer<Map>();

  Future<Map> parse(MethodCall call) {
    requests.add(call.arguments);
    return _response.future;
  }

  void reply(Map body) => _response.complete(body);

  void fail(Object error) => _response.completeError(error);
}

Map<String, Object?> result({
  String? type = 'debt',
  int? amount = 3500,
  String? customerName = 'خالد',
}) {
  return {
    'type': type,
    'amount': amount,
    'customerName': customerName,
    'product': 'سكر',
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final form = find.byType(RecordTransactionScreen);
  final waiting = find.byType(VoiceParseDialog);
  late FakeParser parser;
  late List<MethodCall> saved;

  setUp(() {
    saved = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'allTransactions') return [];
      if (call.method == 'parseVoice') return parser.parse(call);
      if (call.method != 'load') saved.add(call);
      return {
        'customers': [
          {'id': 'a', 'name': 'أحمد', 'balance': 0, 'isArchived': false},
          {'id': 'b', 'name': 'سامي', 'balance': 0, 'isArchived': false},
          {'id': 'c', 'name': 'قديم', 'balance': 0, 'isArchived': true},
          {'id': 'f', 'name': 'محمود علي', 'balance': 0, 'isArchived': false},
          {'id': 'g', 'name': 'أبو محمود', 'balance': 0, 'isArchived': false},
          {'id': 'h', 'name': 'محمود سالم', 'balance': 0, 'isArchived': false},
          {'id': 'i', 'name': 'محمود زيد', 'balance': 0, 'isArchived': true},
          {'id': 'j', 'name': 'نور الدين', 'balance': 0, 'isArchived': false},
          {'id': 'k', 'name': 'نور', 'balance': 0, 'isArchived': false},
          {'id': 'd', 'name': 'ليلى', 'balance': 0, 'isArchived': false},
          {
            'id': 'e',
            'name': 'ليلي',
            'phone': '0599000002',
            'balance': 4500,
            'isArchived': false,
          },
        ],
        'recent': [],
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  // نغلق شاشة الصوت بالنص مباشرة لأن الميكروفون غير متاح في الاختبار.
  Future<void> speak(WidgetTester tester, String? text) async {
    parser = FakeParser();
    SharedPreferences.setMockInitialValues({'storeName': 'متجر الاختبار'});
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('تسجيل معاملة بالصوت'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('أملِ المعاملة كاملة'), findsOneWidget);
    expect(find.textContaining('سجّل على أبو أحمد 35 شيكل'), findsOneWidget);
    Navigator.pop(tester.element(find.byType(VoiceTransactionScreen)), text);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // انتهاء مهلة فحص الإنترنت الخاصة بشاشة الصوت.
    await tester.pump(const Duration(seconds: 3));
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  TransactionType? selectedType(WidgetTester tester) => tester
      .widget<TransactionTypeSelector>(find.byType(TransactionTypeSelector))
      .selectedType;

  testWidgets('التسجيل اليدوي يفتح النموذج فورًا دون طلب التحليل', (
    tester,
  ) async {
    await speak(tester, '');
    expect(form, findsOneWidget);
    expect(waiting, findsNothing);
    expect(parser.requests, isEmpty);
    expect(selectedType(tester), TransactionType.debt);
    expect(find.textContaining('تعذّر تحليل'), findsNothing);
  });

  testWidgets('إرشاد الصوت كامل من الرئيسية وللوصف فقط من النموذج', (
    tester,
  ) async {
    await speak(tester, '');
    await tester.tap(find.byTooltip('إملاء وصف المعاملة'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('أملِ وصف المعاملة'), findsOneWidget);
    expect(find.textContaining('أبو أحمد'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('إلغاء شاشة الصوت لا يفتح النموذج', (tester) async {
    await speak(tester, null);
    expect(form, findsNothing);
    expect(parser.requests, isEmpty);
  });

  testWidgets('يظهر الانتظار ثم تُعبّأ البيانات ويمكن تغيير العميل', (
    tester,
  ) async {
    await speak(tester, words);
    expect(waiting, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(form, findsNothing);
    // تُرسل الجملة وحدها دون قائمة العملاء.
    expect(parser.requests, [
      {'text': words},
    ]);

    parser.reply(result(type: 'payment', customerName: 'احمد'));
    await tester.pumpAndSettle();
    expect(waiting, findsNothing);
    expect(form, findsOneWidget);
    expect(selectedType(tester), TransactionType.payment);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
    expect(find.text('سكر'), findsOneWidget);

    await tap(tester, 'أحمد');
    await tap(tester, 'سامي');
    expect(find.text('أحمد'), findsNothing);
    expect(find.text('سامي'), findsOneWidget);
  });

  testWidgets(
    'المتابعة يدويًا لا تنتظر التحليل والرد المتأخر لا يغلق النموذج',
    (tester) async {
      await speak(tester, words);
      await tester.tap(find.text('المتابعة يدويًا'));
      await tester.pump();
      // الرد يصل أثناء إغلاق نافذة الانتظار.
      parser.reply(result(customerName: 'أحمد'));
      await tester.pumpAndSettle();
      expect(waiting, findsNothing);
      expect(form, findsOneWidget);
      expect(find.text(words), findsOneWidget);
    },
  );

  testWidgets('اسم العميل غير المسجّل يظهر ويُعبّأ عند إضافته', (tester) async {
    await speak(tester, words);
    parser.reply(result());
    await tester.pumpAndSettle();
    expect(find.textContaining('اسم العميل في التسجيل: خالد'), findsOneWidget);

    await tap(tester, 'اختر العميل');
    await tester.enterText(find.byType(TextField).last, 'خالد');
    await tester.pumpAndSettle();
    await tap(tester, 'إضافة عميل جديد');
    expect(find.text('إضافة عميل'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'خالد'), findsOneWidget);
  });

  testWidgets('إذا لم يُعرف اسم العميل يبقى الكلام كاملًا', (tester) async {
    await speak(tester, words);
    parser.reply(result(customerName: null));
    await tester.pumpAndSettle();
    expect(find.text(words), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('النوع غير الواضح لا يصبح دينًا ويجب اختياره', (tester) async {
    await speak(tester, words);
    parser.reply(result(type: null, customerName: 'أحمد'));
    await tester.pumpAndSettle();
    expect(selectedType(tester), isNull);
    expect(find.text('أكمل ما لم يتضح: نوع المعاملة.'), findsOneWidget);

    await tap(tester, 'متابعة');
    expect(find.text('الرجاء اختيار نوع المعاملة'), findsOneWidget);
    expect(saved, isEmpty);

    await tap(tester, 'شراء مدفوع');
    expect(find.text('الرجاء اختيار نوع المعاملة'), findsNothing);
    expect(selectedType(tester), TransactionType.paid);
  });

  testWidgets('العميل المؤرشف لا يُختار تلقائيًا', (tester) async {
    await speak(tester, words);
    parser.reply(result(customerName: 'قديم'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerMatchDialog), findsNothing);
    expect(find.text('اختر العميل'), findsOneWidget);
    expect(find.textContaining('اسم العميل في التسجيل: قديم'), findsOneWidget);
  });

  testWidgets('إذا تكرر الاسم يختار المستخدم بين العملاء', (tester) async {
    await speak(tester, words);
    parser.reply(result(customerName: 'ليلى'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerMatchDialog), findsOneWidget);
    expect(find.byType(CustomerCard), findsNWidgets(2));
    expect(find.text('0599000002'), findsOneWidget);
    expect(form, findsNothing);

    await tap(tester, '0599000002');
    expect(find.byType(CustomerMatchDialog), findsNothing);
    final screen = tester.widget<RecordTransactionScreen>(form);
    expect(screen.initialCustomer?.id, 'e');
    expect(screen.notice, isEmpty);
    expect(find.text('35'), findsOneWidget);
    expect(find.text('سكر'), findsOneWidget);
  });

  testWidgets('الأسماء القريبة تُعرض للاختيار والاسم المطابق أولًا', (
    tester,
  ) async {
    const expected = {
      // لا يظهر «أبو محمود» ولا المؤرشف «محمود زيد».
      'محمود': ['f', 'h'],
      'نور': ['k', 'j'],
    };
    for (final MapEntry(key: name, value: ids) in expected.entries) {
      await tester.pumpWidget(const SizedBox());
      await speak(tester, words);
      parser.reply(result(customerName: name));
      await tester.pumpAndSettle();
      expect(find.text('الاسم في التسجيل: $name'), findsOneWidget);
      final cards = tester.widgetList<CustomerCard>(find.byType(CustomerCard));
      expect(cards.map((card) => card.customer.id), ids);

      await tester.tap(find.byType(CustomerCard).last);
      await tester.pumpAndSettle();
      final screen = tester.widget<RecordTransactionScreen>(form);
      expect(screen.initialCustomer?.id, ids.last);
    }
  });

  testWidgets('الاسم الكامل يُختار مباشرة دون نافذة', (tester) async {
    await speak(tester, words);
    parser.reply(result(customerName: 'محمود علي'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerMatchDialog), findsNothing);
    final screen = tester.widget<RecordTransactionScreen>(form);
    expect(screen.initialCustomer?.id, 'f');
  });

  testWidgets('إذا لم يختر أحدًا من الأسماء المكررة يبقى العميل فارغًا', (
    tester,
  ) async {
    await speak(tester, words);
    parser.reply(result(customerName: 'ليلى'));
    await tester.pumpAndSettle();
    await tap(tester, 'عميل آخر');
    expect(find.text('اختر العميل'), findsOneWidget);
    expect(find.textContaining('اسم العميل في التسجيل: ليلى'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('انتهاء الحد المجاني يفتح النموذج مع النص ورسالة واضحة', (
    tester,
  ) async {
    await speak(tester, words);
    parser.fail(
      PlatformException(
        code: 'parseVoice',
        message: 'وصلت خدمة التحليل إلى حدّها المجاني. أكمل البيانات يدويًا.',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('حدّها المجاني'), findsOneWidget);
    expect(find.text(words), findsOneWidget);
    expect(selectedType(tester), isNull);
  });

  testWidgets('انقطاع الاتصال يفتح النموذج مع النص ورسالة واضحة', (
    tester,
  ) async {
    await speak(tester, words);
    parser.fail(PlatformException(code: 'parseVoice'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذّر تحليل المعاملة'), findsOneWidget);
    expect(find.text(words), findsOneWidget);
  });

  test('المبلغ يصل بالأغورات ويُعرض بالشيكل', () {
    const expected = {2050: '20.50', 3500: '35', null: null};
    for (final MapEntry(key: amount, value: shown) in expected.entries) {
      final parsed = VoiceParseResult.fromMap(result(amount: amount));
      expect(parsed.amount, shown, reason: '$amount');
    }
  });

  test('خارج أندرويد يرجع التحليل رسالة بدل خطأ', () async {
    messenger.setMockMethodCallHandler(channel, null);
    final parsed = await FatoraRepository().parseVoice(words);
    expect(parsed.message, startsWith('تعذّر تحليل المعاملة'));
  });

  test('مقارنة الأسماء لا تتأثر بشكل الحروف', () {
    expect(
      NameFormatter.normalize(' ابو  احمد'),
      NameFormatter.normalize('أبُو أحمد'),
    );
    expect(
      NameFormatter.normalize('أحمد'),
      isNot(NameFormatter.normalize('أبو أحمد')),
    );
  });
}
