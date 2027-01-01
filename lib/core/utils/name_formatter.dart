import 'dart:math';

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
    final text = name
        .toLowerCase()
        // حذف التشكيل والهمزة المنفردة والرموز المخفية وعلامات الترقيم
        .replaceAll(RegExp('[\u0640\u064B-\u0652\u0621.,،]'), '')
        .replaceAll(RegExp('[\u200B-\u200F\u202A-\u202E\u2066-\u2069]'), '')
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    // «ابا احمد» مثل «ابو احمد»، و«عبد الله» مثل «عبدالله»
    return text
        .replaceFirst(RegExp('^اب[اي] '), 'ابو ')
        .replaceAllMapped(RegExp('(^| )عبد '), (match) => '${match[1]}عبد');
  }

  // هل الاسم المسجّل يحتوي على كل كلمات الاسم المذكور؟
  static bool includes(String name, String spoken) {
    final words = name.split(' ');
    return spoken.split(' ').every(words.contains);
  }

  // الاسم المسجّل أقصر من المذكور، أو يختلف عنه بحرف في الكلمة
  static bool isSimilar(String name, String spoken) {
    var short = name.split(' ');
    var long = spoken.split(' ');
    if (short.length > long.length) (short, long) = (long, short);
    return short.every((word) => long.any((other) => _sameWord(word, other)));
  }

  // «محمد» و«محمود» متقاربتان لأن الفرق بينهما حرف واحد
  static bool _sameWord(String first, String second) {
    if (first == second) return true;
    // الفرق بحرف في كلمتين قصيرتين يعني اسمًا مختلفًا
    if (first.length < 4 && second.length < 4) return false;
    final shorter = min(first.length, second.length);
    var start = 0;
    while (start < shorter && first[start] == second[start]) {
      start++;
    }
    var end = 0;
    while (end < shorter - start &&
        first[first.length - 1 - end] == second[second.length - 1 - end]) {
      end++;
    }
    return max(first.length, second.length) - start - end <= 1;
  }
}
