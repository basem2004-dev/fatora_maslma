import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/models/transaction_type.dart';
import 'package:fatora/repositories/fatora_repository.dart';
import 'package:fatora/screens/main/main_screen.dart';
import 'package:fatora/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fatoraChannel = MethodChannel('fatora/room');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_fatoraChannel, null);
  });

  testWidgets('اسم فاتورة يظهر في السبلاش بالوضعين', (tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: const SplashScreen(),
        ),
      );

      expect(find.text('فاتورة'), findsOneWidget);
      expect(find.text('يعمل بدون إنترنت'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('زر عميل جديد يبقى ظاهرًا أثناء تمرير القائمة', (tester) async {
    SharedPreferences.setMockInitialValues({'storeName': 'متجر الاختبار'});
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_fatoraChannel, (call) async {
            if (call.method == 'allTransactions') return [];
            if (call.method != 'load') throw MissingPluginException();
            return {
              'customers': List.generate(
                24,
                (index) => {
                  'id': 'customer-$index',
                  'name': 'عميل $index',
                  'balance': 0,
                  'isArchived': false,
                },
              ),
              'recent': [],
            };
          });
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const MainScreen()),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.person_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();

      final addButton = find.text('عميل جديد');
      expect(addButton, findsOneWidget);
      final startPosition = tester.getTopLeft(addButton);

      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();

      expect(addButton, findsOneWidget);
      expect(tester.getTopLeft(addButton), startPosition);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('الربط يحمّل العميل ويعدّل اسمه ويسجّل معاملة', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_fatoraChannel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'load':
                return {
                  'customers': [
                    {
                      'id': 'customer-1',
                      'name': 'أحمد',
                      'phone': '0590000000',
                      'isArchived': false,
                      'balance': 0,
                    },
                  ],
                  'recent': <Map<String, Object>>[],
                };
              case 'updateCustomer':
                return null;
              case 'addTransaction':
                return {
                  'customerId': 'customer-1',
                  'type': 'debt',
                  'amount': 2500,
                  'description': 'بضاعة',
                  'createdAt': 1000,
                  'balance': 2500,
                };
              default:
                throw MissingPluginException('طلب غير متوقع: ${call.method}');
            }
          });

      final repository = FatoraRepository();
      await repository.load();
      expect(repository.customers, hasLength(1));
      expect(repository.customers.first.name, 'أحمد');

      final updated = await repository.updateCustomer(
        repository.customers.first,
        'محمد',
        null,
      );
      expect(updated.name, 'محمد');
      expect(calls[1].method, 'updateCustomer');
      expect(calls[1].arguments['customerId'], 'customer-1');
      expect(calls[1].arguments['name'], 'محمد');

      await repository.addTransaction(
        updated,
        TransactionType.debt,
        '25',
        'بضاعة',
      );
      expect(calls.last.method, 'addTransaction');
      expect(calls.last.arguments['amount'], '25');
      expect(repository.customers.first.balanceAgorot, 2500);
      expect(repository.recent.first.customerName, 'محمد');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
