import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../models/customer_model.dart';
import '../../models/voice_parse_result.dart';

class FatoraVoiceApi {
  FatoraVoiceApi({HttpClient? client, String? baseUrl})
    : _client = client ?? HttpClient(),
      _baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'FATORA_VOICE_BASE_URL',
            defaultValue: 'http://10.0.2.2:8080',
          );

  static const _apiKey = String.fromEnvironment('FATORA_VOICE_API_KEY');
  static const _failureMessage =
      'تعذّر الاتصال بخدمة تحليل المعاملة. أكمل البيانات يدويًا.';

  final HttpClient _client;
  final String _baseUrl;

  // أي خطأ يرجع نتيجةً برسالة، ليكمل المستخدم البيانات بنفسه.
  Future<VoiceParseResult> parseText(
    String text,
    Iterable<CustomerModel> customers,
  ) async {
    try {
      return await _sendText(text, customers);
    } catch (_) {
      return const VoiceParseResult.failed(_failureMessage);
    }
  }

  Future<VoiceParseResult> _sendText(
    String text,
    Iterable<CustomerModel> customers,
  ) async {
    final baseUrl = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final request = await _client
        .postUrl(Uri.parse('$baseUrl/api/v1/voice/parse-text'))
        .timeout(const Duration(seconds: 10));
    request.headers.contentType = ContentType.json;
    if (_apiKey.isNotEmpty) request.headers.set('X-API-Key', _apiKey);
    request.write(
      jsonEncode({
        'text': text,
        'dialect': 'palestinian',
        'customers': [
          for (final customer in customers)
            if (!customer.isArchived && customer.id != null)
              {'id': customer.id, 'name': customer.name},
        ],
      }),
    );

    final response = await request.close().timeout(const Duration(seconds: 25));
    final body = await utf8.decoder
        .bind(response)
        .join()
        .timeout(const Duration(seconds: 5));
    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      throw const FormatException('استجابة خدمة الصوت غير صالحة');
    }

    final data = Map<String, dynamic>.from(decoded);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return VoiceParseResult.failed(
        data['messageAr'] as String? ?? _failureMessage,
      );
    }
    return VoiceParseResult.fromMap(data);
  }

  void close() {
    _client.close(force: true);
  }
}
