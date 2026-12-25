import 'dart:io';

import 'package:flutter/foundation.dart';

class InternetChecker {
  static Future<bool> isConnected() async {
    if (kIsWeb) return true;
    try {
      // قد يكون الجهاز متصلًا بشبكة بلا إنترنت، لذلك نجرّب الوصول إلى عنوان فعلي.
      final addresses = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return addresses.isNotEmpty;
    } on Exception {
      return false;
    }
  }
}
