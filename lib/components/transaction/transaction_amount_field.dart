import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import 'package:flutter/services.dart';

import '../../core/theme/app_text_styles.dart';

class TransactionAmountField extends StatefulWidget {
  const TransactionAmountField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<TransactionAmountField> createState() => _TransactionAmountFieldState();
}

class _TransactionAmountFieldState extends State<TransactionAmountField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '*  ',
              style: AppTextStyles.fieldLabel.copyWith(color: colors.error),
            ),
            const Expanded(
              child: Text('المبلغ بالشيكل', style: AppTextStyles.fieldLabel),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _focusNode.requestFocus,
          behavior: HitTestBehavior.opaque,
          child: ListenableBuilder(
            listenable: _focusNode,
            builder: (context, _) => InputDecorator(
              isFocused: _focusNode.hasFocus,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                constraints: BoxConstraints(
                  minHeight: AppSpacing.controlHeight,
                ),
              ),
              // الرمز بجانب الرقم ويبقى خارج النص المدخل.
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: TextDirection.ltr,
                children: [
                  Flexible(
                    child: IntrinsicWidth(
                      child: Semantics(
                        label: 'المبلغ بالشيكل',
                        child: TextField(
                          controller: widget.controller,
                          onChanged: widget.onChanged,
                          focusNode: _focusNode,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.balance,
                          decoration: const InputDecoration(
                            isCollapsed: true,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: '0',
                            hintStyle: AppTextStyles.balance,
                          ),
                          inputFormatters: [
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final pattern = RegExp(
                                r'^[0-9٠-٩۰-۹]*([.,٫،][0-9٠-٩۰-۹]{0,2})?$',
                              );
                              return pattern.hasMatch(newValue.text)
                                  ? newValue
                                  : oldValue;
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('₪', style: AppTextStyles.sectionTitle),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
