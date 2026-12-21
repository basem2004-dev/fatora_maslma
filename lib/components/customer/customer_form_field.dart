import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

class CustomerFormField extends StatelessWidget {
  const CustomerFormField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.hint,
    this.isRequired = false,
    this.isPhone = false,
    this.editing = false,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String? hint;
  final bool isRequired;
  final bool isPhone;
  final bool editing;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (isRequired)
              Text(
                '*  ',
                style: AppTextStyles.fieldLabel.copyWith(color: colors.error),
              ),
            Expanded(child: Text(label, style: AppTextStyles.fieldLabel)),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            keyboardType: isPhone ? TextInputType.phone : TextInputType.name,
            textInputAction: isPhone
                ? TextInputAction.done
                : TextInputAction.next,
            textDirection: isPhone ? TextDirection.ltr : TextDirection.rtl,
            onFieldSubmitted: onSubmitted,
            style: AppTextStyles.customerName,
            decoration: InputDecoration(
              hintText: hint,
              hintTextDirection: TextDirection.rtl,
              contentPadding: editing
                  ? const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: editing
                    ? BorderSide(color: colors.outlineVariant, width: 3)
                    : BorderSide(color: colors.outline, width: 0.5),
              ),
            ),
            errorBuilder: (context, message) => Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 22,
                  color: colors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.fieldLabel.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
