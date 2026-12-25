import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/repositories/fatora_repository.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const channel = MethodChannel('fatora/room');

Map<String, Object> customer(
  String id,
  String name,
  int balance, {
  bool archived = false,
}) {
  return {'id': id, 'name': name, 'balance': balance, 'isArchived': archived};
}

Map<String, Object> transaction(
  String id,
  String customerId,
  String type,
  int amount,
) {
  return {
    'id': id,
    'customerId': customerId,
    'type': type,
    'amount': amount,
    'description': 'قهوة',
    'createdAt': DateTime(2026, 12, 12, 10, 5, 23).millisecondsSinceEpoch,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> start(WidgetTester tester, {bool dark = false}) async {
    SharedPreferences.setMockInitialValues({'storeName': 'متجر الاختبار'});
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  test(
    'السجل العام يفصل الأرصدة ويحافظ على المعرّفات عند تشابه الأسماء',
    () async {
      final repository = FatoraRepository();
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'load') {
          return {
            'customers': [
              customer('a', 'أحمد', 750),
              customer('b', 'أحمد', 0, archived: true),
            ],
            'recent': [],
          };
        }
        expect(call.method, 'allTransactions');
        return [
          transaction('t3', 'a', 'payment', 250),
          transaction('t2', 'b', 'paid', 500),
          transaction('t1', 'a', 'debt', 1000),
        ];
      });

      await repository.load();
      final entries = await repository.loadAllTransactions();
      expect(entries.map((e) => e.transaction.id), ['t3', 't2', 't1']);
      expect(entries.map((e) => e.transaction.balanceAfter), [
        '7.50',
        '0',
        '10',
      ]);
      expect(entries[1].customer.isArchived, isTrue);
    },
  );

  testWidgets('تعديل المبلغ يحفظ معرّف المعاملة ويحدّث القائمة والرئيسية', (
    tester,
  ) async {
    var amount = 2500;
    var saves = 0;
    final original = transaction('t1', 'a', 'debt', amount);
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'updateTransaction') {
        saves++;
        expect(call.arguments['transactionId'], 't1');
        expect(call.arguments['customerId'], 'a');
        expect(call.arguments['type'], 'debt');
        expect(call.arguments['amount'], '12.50');
        expect(call.arguments['createdAt'], original['createdAt']);
        expect(call.arguments['description'], 'قهوة');
        amount = 1250;
      } else if (call.method == 'allTransactions') {
        return [
          transaction('t1', 'a', 'debt', amount),
          transaction('t2', 'b', 'paid', 300),
        ];
      } else {
        expect(call.method, 'load');
      }
      return {
        'customers': [
          customer('a', 'أحمد', amount),
          customer('b', 'خالد', 0, archived: true),
        ],
        'recent': [transaction('t1', 'a', 'debt', amount)],
      };
    });
    await start(tester);
    await tap(tester, 'الإعدادات');
    await tap(tester, 'كل المعاملات');
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'أحمد');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    await tester.tap(find.byTooltip('تعديل المعاملة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '١٢٫٥٠');
    await tap(tester, 'حفظ التعديلات');
    expect(saves, 1);
    expect(find.text('+12.50 ₪'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tap(tester, 'الرئيسية');
    expect(find.textContaining('12.50', findRichText: true), findsWidgets);
  });

  testWidgets('اختيار ملف ثم إلغاء التأكيد لا يستورد، والتأكيد يحدّث العملاء', (
    tester,
  ) async {
    var imports = 0;
    var picks = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'allTransactions':
          return imports == 0 ? [] : [transaction('x', 'b', 'debt', 700)];
        case 'pickBackup':
          picks++;
          return picks == 1 ? null : 'Fatora.json';
        case 'importBackup':
          imports++;
          return {
            'customers': [customer('b', 'فاطمة', 700)],
            'recent': [transaction('x', 'b', 'debt', 700)],
          };
        case 'load':
          return {
            'customers': [customer('a', 'أحمد', 0)],
            'recent': [],
          };
        default:
          throw MissingPluginException(call.method);
      }
    });
    await start(tester, dark: true);
    await tap(tester, 'العملاء');
    await tester.enterText(find.byType(TextField), 'أحمد');
    await tester.pumpAndSettle();
    await tap(tester, 'الإعدادات');
    await tap(tester, 'النسخ الاحتياطي');
    await tap(tester, 'اختيار ملف نسخة');
    expect(find.text('نعم، استيراد'), findsNothing);
    await tap(tester, 'اختيار ملف نسخة');
    expect(find.text('Fatora.json'), findsOneWidget);
    await tap(tester, 'إلغاء');
    expect(imports, 0);
    await tap(tester, 'اختيار ملف نسخة');
    await tap(tester, 'نعم، استيراد');
    expect(imports, 1);
    await tap(tester, 'العملاء');
    expect(find.text('أحمد'), findsNothing);
    expect(find.text('فاطمة'), findsOneWidget);
  });

  test('إلغاء التصدير وفشل الاستيراد يحافظان على البيانات الحالية', () async {
    final repository = FatoraRepository();
    var exports = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'load':
          return {
            'customers': [customer('a', 'أحمد', 100)],
            'recent': [],
          };
        case 'exportBackup':
          return ++exports == 2;
        case 'importBackup':
          throw PlatformException(code: 'importBackup');
        default:
          throw MissingPluginException(call.method);
      }
    });
    await repository.load();
    expect(await repository.exportBackup(), isFalse);
    expect(await repository.exportBackup(), isTrue);
    await expectLater(
      repository.importBackup(),
      throwsA(isA<PlatformException>()),
    );
    expect(repository.customers.single.name, 'أحمد');
    expect(repository.totalDebt, '1');
  });
}
