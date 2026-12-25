import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fatora/components/transaction/transaction_type_selector.dart';
import 'package:fatora/components/transaction/voice_parse_dialog.dart';
import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/models/transaction_type.dart';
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

// سيرفر وهمي: يحفظ الطلبات، ولا يرد إلا عند استدعاء reply.
class FakeServer extends HttpOverrides {
  final requests = <Map>[];
  final _response = Completer<HttpClientResponse>();

  void reply(int status, Map body) {
    _response.complete(FakeResponse(status, utf8.encode(jsonEncode(body))));
  }

  void disconnect() {
    _response.completeError(const SocketException('no server'));
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) => FakeClient(this);
}

class FakeClient extends Fake implements HttpClient {
  FakeClient(this.server);

  final FakeServer server;

  @override
  Future<HttpClientRequest> postUrl(Uri url) async => FakeRequest(server);

  @override
  void close({bool force = false}) {}
}

class FakeRequest extends Fake implements HttpClientRequest {
  FakeRequest(this.server);

  final FakeServer server;

  @override
  final HttpHeaders headers = FakeHeaders();

  @override
  void write(Object? object) => server.requests.add(jsonDecode('$object'));

  @override
  Future<HttpClientResponse> close() => server._response.future;
}

class FakeHeaders extends Fake implements HttpHeaders {
  @override
  set contentType(ContentType? value) {}
}

class FakeResponse extends StreamView<List<int>> implements HttpClientResponse {
  FakeResponse(this.statusCode, List<int> body) : super(Stream.value(body));

  @override
  final int statusCode;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, Object?> result({
  bool success = true,
  String? type = 'DEBT',
  String? customerId,
  String? customerName = 'خالد',
  String message = '',
}) {
  return {
    'success': success,
    'messageAr': message,
    'transaction': {
      'type': type,
      'amount': 3500,
      'amountInShekels': '35.00',
      'product': 'سكر',
      'customerName': customerName,
      'matchedCustomerId': customerId,
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final form = find.byType(RecordTransactionScreen);
  final waiting = find.byType(VoiceParseDialog);
  late FakeServer server;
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
        ],
        'recent': [],
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  // نغلق شاشة الصوت بالنص مباشرة لأن الميكروفون غير متاح في الاختبار.
  Future<void> speak(WidgetTester tester, String? text) async {
    final original = HttpOverrides.current;
    server = FakeServer();
    HttpOverrides.global = server;
    addTearDown(() => HttpOverrides.global = original);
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

  testWidgets('التسجيل اليدوي يفتح النموذج فورًا دون الاتصال بالسيرفر', (
    tester,
  ) async {
    await speak(tester, '');
    expect(form, findsOneWidget);
    expect(waiting, findsNothing);
    expect(server.requests, isEmpty);
    expect(selectedType(tester), TransactionType.debt);
    expect(find.textContaining('تعذّر الاتصال'), findsNothing);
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
    expect(server.requests, isEmpty);
  });

  testWidgets('يظهر الانتظار ثم تُعبّأ البيانات ويمكن تغيير العميل', (
    tester,
  ) async {
    await speak(tester, words);
    expect(waiting, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(form, findsNothing);
    expect(server.requests.single['text'], words);
    // العميل المؤرشف لا يُرسل.
    expect(server.requests.single['customers'], [
      {'id': 'a', 'name': 'أحمد'},
      {'id': 'b', 'name': 'سامي'},
    ]);

    server.reply(
      200,
      result(type: 'PAYMENT', customerId: 'a', customerName: 'احمد'),
    );
    await tester.pumpAndSettle();
    expect(waiting, findsNothing);
    expect(form, findsOneWidget);
    expect(selectedType(tester), TransactionType.payment);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('35.00'), findsOneWidget);
    expect(find.text('سكر'), findsOneWidget);

    await tap(tester, 'أحمد');
    await tap(tester, 'سامي');
    expect(find.text('أحمد'), findsNothing);
    expect(find.text('سامي'), findsOneWidget);
  });

  testWidgets(
    'المتابعة يدويًا لا تنتظر السيرفر والرد المتأخر لا يغلق النموذج',
    (tester) async {
      await speak(tester, words);
      await tester.tap(find.text('المتابعة يدويًا'));
      await tester.pump();
      // الرد يصل أثناء إغلاق نافذة الانتظار.
      server.reply(200, result(customerId: 'a'));
      await tester.pumpAndSettle();
      expect(waiting, findsNothing);
      expect(form, findsOneWidget);
      expect(find.text(words), findsOneWidget);
    },
  );

  testWidgets('اسم العميل غير المسجّل يظهر ويُعبّأ عند إضافته', (tester) async {
    await speak(tester, words);
    server.reply(200, result(success: false, message: 'اختر العميل الصحيح'));
    await tester.pumpAndSettle();
    expect(find.textContaining('اختر العميل الصحيح'), findsOneWidget);
    expect(find.textContaining('اسم العميل في التسجيل: خالد'), findsOneWidget);

    await tap(tester, 'اختر العميل');
    await tester.enterText(find.byType(TextField).last, 'خالد');
    await tester.pumpAndSettle();
    await tap(tester, 'إضافة عميل جديد');
    expect(find.text('إضافة عميل'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'خالد'), findsOneWidget);
  });

  testWidgets('إذا لم يرجع السيرفر اسم العميل يبقى الكلام كاملًا', (
    tester,
  ) async {
    await speak(tester, words);
    server.reply(200, result(success: false, customerName: null));
    await tester.pumpAndSettle();
    expect(find.text(words), findsOneWidget);
    expect(find.text('35.00'), findsOneWidget);
  });

  testWidgets('النوع غير الواضح لا يصبح دينًا ويجب اختياره', (tester) async {
    await speak(tester, words);
    server.reply(200, result(success: false, type: null, customerId: 'a'));
    await tester.pumpAndSettle();
    expect(selectedType(tester), isNull);

    await tap(tester, 'متابعة');
    expect(find.text('الرجاء اختيار نوع المعاملة'), findsOneWidget);
    expect(saved, isEmpty);

    await tap(tester, 'شراء مدفوع');
    expect(find.text('الرجاء اختيار نوع المعاملة'), findsNothing);
    expect(selectedType(tester), TransactionType.paid);
  });

  testWidgets('رسالة السيرفر تظهر كما هي ويبقى النص', (tester) async {
    const message = 'طلبات كثيرة جداً في وقت قصير. انتظر لحظة وحاول مرة أخرى.';
    await speak(tester, words);
    server.reply(429, {'success': false, 'messageAr': message});
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expect(find.text(words), findsOneWidget);
    expect(selectedType(tester), isNull);
  });

  testWidgets('انقطاع السيرفر يفتح النموذج مع النص ورسالة واضحة', (
    tester,
  ) async {
    await speak(tester, words);
    server.disconnect();
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذّر الاتصال بخدمة تحليل'), findsOneWidget);
    expect(find.text(words), findsOneWidget);
  });

  testWidgets('السيرفر الذي لا يرد لا يعلّق التطبيق', (tester) async {
    await speak(tester, words);
    await tester.pump(const Duration(seconds: 25));
    await tester.pumpAndSettle();
    expect(waiting, findsNothing);
    expect(form, findsOneWidget);
    expect(find.textContaining('تعذّر الاتصال بخدمة تحليل'), findsOneWidget);
  });
}
