import 'package:flutter/material.dart';

import '../common/custom_text_field.dart';

// خانة البحث عن عميل
class CustomerSearchField extends StatelessWidget {
  const CustomerSearchField({
    super.key,
    required this.onChanged,
    this.hint = 'ابحث عن عميل بالاسم',
  });

  final ValueChanged<String> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomTextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      hint: hint,
      prefixIcon: Icon(Icons.search_rounded, color: colors.onSurface),
      side: BorderSide(color: colors.outline, width: 0.5),
    );
  }
}
