import 'dart:io';

import 'package:flutter/foundation.dart';

// التأكد من وجود إنترنت
class InternetChecker {
  static Future<bool> isConnected() async {
    if (kIsWeb) return true;
    try {
      final addresses = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return addresses.isNotEmpty;
    } on Exception {
      return false;
    }
  }
}
