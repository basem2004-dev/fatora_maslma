import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'custom_text.dart';

// رسالة الخطأ أسفل الشاشة
void showErrorSnackBar(BuildContext context, String message, {Object? error}) {
  final reason = error is PlatformException ? error.message : null;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: Theme.of(context).colorScheme.error,
      content: CustomText(text: reason ?? message),
    ),
  );
}
