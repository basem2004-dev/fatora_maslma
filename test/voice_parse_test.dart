import 'dart:async';
import 'dart:convert';

import 'package:fatora/components/customer/customer_card.dart';
import 'package:fatora/components/customer/customer_match_dialog.dart';
import 'package:fatora/components/transaction/transaction_type_selector.dart';
import 'package:fatora/components/transaction/voice_parse_dialog.dart';
import 'package:fatora/core/network/voice_parser.dart';
import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/core/utils/name_formatter.dart';
import 'package:fatora/models/transaction_type.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:fatora/screens/transactions/record_transaction_screen.dart';
import 'package:fatora/screens/transactions/voice_transaction_screen.dart';
import 'package:firebase_ai/firebase_ai.dart' show QuotaExceeded;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const channel = MethodChannel('fatora/room');
const words = 'سجل على خالد 35 شيكل سكر';

// يحفظ ما أُرسل إلى Gemini، ولا يرد إلا عند استدعاء reply.
class FakeGemini {
  final requests = <String>[];
  final _response = Completer<String?>();

  Future<String?> ask(String text) {
    requests.add(text);
    return _response.future;
  }

  void reply(Map body) => _response.complete(jsonEncode(body));

  void fail(Object error) => _response.completeError(error);
}

Map<String, Object?> result({
  String? type = 'debt',
  String? amount = '35',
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
  late FakeGemini gemini;
  late List<MethodCall> saved;

  setUp(() {
    saved = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'allTransactions') return [];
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
    gemini = FakeGemini();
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
        home: MainScreen(voiceParser: VoiceParser(askModel: gemini.ask)),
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

  testWidgets('التسجيل اليدوي يفتح النموذج فورًا دون الاتصال بـ Gemini', (
    tester,
  ) async {
    await speak(tester, '');
    expect(form, findsOneWidget);
    expect(waiting, findsNothing);
    expect(gemini.requests, isEmpty);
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
    expect(gemini.requests, isEmpty);
  });

  testWidgets('يظهر الانتظار ثم تُعبّأ البيانات ويمكن تغيير العميل', (
    tester,
  ) async {
    await speak(tester, words);
    expect(waiting, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(form, findsNothing);
    // تُرسل الجملة وحدها دون قائمة العملاء.
    expect(gemini.requests, [words]);

    gemini.reply(result(type: 'payment', customerName: 'احمد'));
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
      gemini.reply(result(customerName: 'أحمد'));
      await tester.pumpAndSettle();
      expect(waiting, findsNothing);
      expect(form, findsOneWidget);
      expect(find.text(words), findsOneWidget);
    },
  );

  testWidgets('اسم العميل غير المسجّل يظهر ويُعبّأ عند إضافته', (tester) async {
    await speak(tester, words);
    gemini.reply(result());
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
    gemini.reply(result(customerName: null));
    await tester.pumpAndSettle();
    expect(find.text(words), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('النوع غير الواضح لا يصبح دينًا ويجب اختياره', (tester) async {
    await speak(tester, words);
    gemini.reply(result(type: null, customerName: 'أحمد'));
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
    gemini.reply(result(customerName: 'قديم'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerMatchDialog), findsNothing);
    expect(find.text('اختر العميل'), findsOneWidget);
    expect(find.textContaining('اسم العميل في التسجيل: قديم'), findsOneWidget);
  });

  testWidgets('إذا تكرر الاسم يختار المستخدم بين العملاء', (tester) async {
    await speak(tester, words);
    gemini.reply(result(customerName: 'ليلى'));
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
      gemini.reply(result(customerName: name));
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
    gemini.reply(result(customerName: 'محمود علي'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerMatchDialog), findsNothing);
    final screen = tester.widget<RecordTransactionScreen>(form);
    expect(screen.initialCustomer?.id, 'f');
  });

  testWidgets('إذا لم يختر أحدًا من الأسماء المكررة يبقى العميل فارغًا', (
    tester,
  ) async {
    await speak(tester, words);
    gemini.reply(result(customerName: 'ليلى'));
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
    gemini.fail(QuotaExceeded('quota'));
    await tester.pumpAndSettle();
    expect(find.textContaining('حدّها المجاني'), findsOneWidget);
    expect(find.text(words), findsOneWidget);
    expect(selectedType(tester), isNull);
  });

  testWidgets('انقطاع الاتصال يفتح النموذج مع النص ورسالة واضحة', (
    tester,
  ) async {
    await speak(tester, words);
    gemini.fail(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذّر تحليل المعاملة'), findsOneWidget);
    expect(find.text(words), findsOneWidget);
  });

  testWidgets('تأخر الرد لا يعلّق التطبيق', (tester) async {
    await speak(tester, words);
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(waiting, findsNothing);
    expect(form, findsOneWidget);
    expect(find.textContaining('تعذّر تحليل المعاملة'), findsOneWidget);
  });

  test('المبلغ غير الصالح يبقى فارغًا والصالح يُنسّق', () async {
    const expected = {
      '20.50': '20.50',
      '35.00': '35',
      '٣٥': '35',
      '0': null,
      '-5': null,
      '35 شيكل': null,
      null: null,
    };
    for (final MapEntry(key: amount, value: shown) in expected.entries) {
      final parser = VoiceParser(
        askModel: (_) async => jsonEncode(result(amount: amount)),
      );
      expect((await parser.parse(words)).amount, shown, reason: '$amount');
    }
  });

  test('الرد غير المفهوم يرجع رسالة بدل خطأ', () async {
    for (final reply in [null, '', 'كلام', '[]', '{"amount": 35}']) {
      final parsed = await VoiceParser(askModel: (_) async => reply)
          .parse(words);
      expect(parsed.message, startsWith('تعذّر تحليل المعاملة'));
    }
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
