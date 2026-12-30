import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../models/voice_parse_result.dart';
import 'firebase_options.dart';

// تحليل كلام المستخدم باستخدام Gemini
class VoiceParser {
  const VoiceParser({this.askModel = _askGemini});

  final Future<String?> Function(String text) askModel;

  // رمز لنسخة التجربة فقط، يُمرَّر وقت البناء
  static const _debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

  static bool _ready = false;

  // إرسال الكلام للتحليل، وعند الفشل تظهر رسالة ويكمل المستخدم يدويًا
  Future<VoiceParseResult> parse(String text) async {
    try {
      final reply = await askModel(text).timeout(const Duration(seconds: 20));
      return VoiceParseResult.fromMap(jsonDecode(reply!) as Map);
    } on QuotaExceeded {
      return const VoiceParseResult(
        message: 'وصلت خدمة التحليل إلى حدّها المجاني. أكمل البيانات يدويًا.',
      );
    } catch (_) {
      return const VoiceParseResult(
        message: 'تعذّر تحليل المعاملة. أكمل البيانات يدويًا.',
      );
    }
  }

  // الاتصال بخدمة Gemini
  static Future<String?> _askGemini(String text) async {
    if (!_ready) {
      await Firebase.initializeApp(options: firebaseOptions);
      await FirebaseAppCheck.instance.activate(
        providerAndroid: _debugToken.isEmpty
            ? const AndroidPlayIntegrityProvider()
            : const AndroidDebugProvider(debugToken: _debugToken),
      );
      _ready = true;
    }

    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(_instructions),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _schema,
      ),
    );
    final response = await model.generateContent([Content.text(text)]);
    return response.text;
  }

  // البيانات المطلوبة من Gemini
  static final _schema = Schema.object(
    properties: {
      'type': Schema.enumString(
        enumValues: ['debt', 'payment', 'paid'],
        nullable: true,
      ),
      'amount': Schema.string(nullable: true),
      'customerName': Schema.string(nullable: true),
      'product': Schema.string(nullable: true),
    },
  );

  // التعليمات التي يتبعها Gemini
  static const _instructions = '''
أنت تستخرج معاملة مالية واحدة من كلام صاحب محل فلسطيني يحكي بالعامية.
النص مكتوب من تسجيل صوتي، فقد تكون فيه أخطاء إملائية.

type نوع المعاملة:
- debt: أخذ العميل أغراضًا ولم يدفع. «سجّل على أبو أحمد 35 شيكل سكر»، «حط عالدفتر لرامي عشرين».
- payment: دفع العميل من دين سابق. «سامي دفع عشرين من حسابه»، «محمد رجّعلي عشرة».
- paid: اشترى العميل ودفع في نفس الوقت. «أم محمد اشترت خبز بعشرة ودفعت كاش».
- إذا لم يتضح النوع فاجعله null. ذكر الاسم والمبلغ وحدهما لا يكفي.

amount المبلغ بالشيكل أرقامًا فقط:
- «خمسة وثلاثين» تصبح 35، و«عشرين ونص» تصبح 20.50، و«خمسين أغورة» تصبح 0.50.
- لا تحسب ولا تخمّن. إذا لم يُذكر المبلغ فاجعله null.

customerName اسم العميل كما ذُكر، مع الكنية مثل «أبو أحمد»، ومن دون حروف الجر. إذا لم يُذكر فاجعله null.

product الأغراض أو الملاحظة فقط، من دون الاسم والمبلغ وطريقة الدفع. إذا لم تُذكر فاجعلها null.
''';
}
