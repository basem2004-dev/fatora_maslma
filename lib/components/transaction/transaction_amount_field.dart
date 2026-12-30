import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../common/custom_text.dart';

// خانة المبلغ بالشيكل
class TransactionAmountField extends StatefulWidget {
  const TransactionAmountField({
    super.key,
    required this.controller,
    this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<TransactionAmountField> createState() => _TransactionAmountFieldState();
}

class _TransactionAmountFieldState extends State<TransactionAmountField> {
  final _focusNode = FocusNode();
  // شكل المبلغ المسموح كتابته، مثل 1,000 أو 12.50
  static final _amountPattern = RegExp(
    r'^[0-9٠-٩۰-۹]*([,،٬][0-9٠-٩۰-۹]{0,3})*([.٫][0-9٠-٩۰-۹]{0,2})?$',
  );

  TextEditingValue _formatAmount(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _amountPattern.hasMatch(newValue.text) ? newValue : oldValue;
  }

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
            CustomText(
              text: '*  ',
              weight: FontWeight.w600,
              color: colors.error,
            ),
            const Expanded(
              child: CustomText(
                text: 'المبلغ بالشيكل',
                style: AppTextStyles.fieldLabel,
              ),
            ),
          ],
        ),
        const Gap(10),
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
                            TextInputFormatter.withFunction(_formatAmount),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Gap(6),
                  const CustomText(
                    text: '₪',
                    style: AppTextStyles.sectionTitle,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
