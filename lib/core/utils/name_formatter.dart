import 'package:flutter/widgets.dart';

class NameFormatter {
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length > 1) {
      return '${words.first.characters.first}${words[1].characters.first}';
    }
    return words.first.characters.take(2).join();
  }
}
