import 'package:flutter/widgets.dart';

class NameFormatter {
  // أول حرفين يظهران في دائرة المتجر
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length > 1) {
      return '${words.first.characters.first}${words[1].characters.first}';
    }
    return words.first.characters.take(2).join();
  }

  // توحيد الحروف حتى يطابق «ابو احمد» اسم «أبو أحمد»
  static String normalize(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[\u0640\u064B-\u0652]'), '')
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ');
  }
}
