import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textDirection,
    this.autovalidateMode,
    this.errorBuilder,
    this.prefixIcon,
    this.suffixIcon,
    this.style,
    this.side,
    this.contentPadding,
    this.minHeight = 0,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextDirection? textDirection;
  final AutovalidateMode? autovalidateMode;
  final FormFieldErrorBuilder? errorBuilder;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextStyle? style;
  final BorderSide? side;
  final EdgeInsets? contentPadding;
  final double minHeight;
  final bool autofocus;
  final int? minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textDirection: textDirection,
      autovalidateMode: autovalidateMode,
      errorBuilder: errorBuilder,
      autofocus: autofocus,
      minLines: minLines,
      maxLines: maxLines,
      style: style,
      // باقي الحدود والمسافات تأتي من AppTheme.
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintTextDirection: Directionality.of(context),
        errorMaxLines: 4,
        contentPadding: contentPadding,
        constraints: BoxConstraints(minHeight: minHeight),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        enabledBorder: side == null
            ? null
            : OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: side!,
              ),
      ),
    );
  }
}
