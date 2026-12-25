import 'package:fatora/core/theme/app_theme.dart';
import 'package:fatora/screens/transactions/voice_transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String?>> openVoice(
    WidgetTester tester,
    Future<bool> Function() checkInternet,
  ) async {
    final results = <String?>[];
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      VoiceTransactionScreen(checkInternet: checkInternet),
                ),
              );
              results.add(result);
            },
            child: const Text('ميكروفون'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ميكروفون'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('بدون إنترنت يظهر السبب وينتقل إلى التسجيل اليدوي', (
    tester,
  ) async {
    final results = await openVoice(tester, () async => false);
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    expect(
      find.textContaining('التسجيل بالصوت يحتاج إلى الإنترنت'),
      findsOneWidget,
    );
    await tap(tester, 'تسجيل معاملة يدويًا');
    // النص الفارغ يعني المتابعة يدويًا، أما الإلغاء فيرجع null.
    expect(results, ['']);
  });

  testWidgets('إلغاء شاشة عدم الاتصال لا يفتح التسجيل اليدوي', (tester) async {
    final results = await openVoice(tester, () async => false);
    await tap(tester, 'إلغاء');
    expect(results, [null]);
  });

  testWidgets('إعادة المحاولة تفحص الإنترنت من جديد', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const speechChannels = [
      MethodChannel('plugin.csdcorp.com/speech_to_text'),
      MethodChannel('speech_to_text_windows'),
    ];
    for (final channel in speechChannels) {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method != 'initialize',
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
    var checks = 0;
    await openVoice(tester, () async => ++checks > 1);
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    await tap(tester, 'إعادة المحاولة');
    expect(checks, 2);
    // خدمة الصوت غير متاحة في الاختبار، فيظهر خطؤها بدل خطأ الاتصال.
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);
    expect(find.text('تعذّر التسجيل الصوتي'), findsOneWidget);
  });
}
