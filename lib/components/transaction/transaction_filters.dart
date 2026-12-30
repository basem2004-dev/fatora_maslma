import 'package:flutter/material.dart';

import '../../models/transaction_type.dart';
import '../common/custom_text.dart';
import 'transaction_style.dart';

// أزرار التصفية: الكل، دين، دفعة، مدفوع
class TransactionFilters extends StatelessWidget {
  const TransactionFilters({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final TransactionType? selectedType;
  final ValueChanged<TransactionType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const types = [null, ...TransactionType.values];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(types.length, (index) {
          final type = types[index];
          final selected = type == selectedType;
          final label = type == null
              ? 'الكل'
              : TransactionStyle.label(type, short: true);
          return Semantics(
            button: true,
            selected: selected,
            inMutuallyExclusiveGroup: true,
            child: GestureDetector(
              onTap: () => onChanged(type),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: EdgeInsetsDirectional.only(
                  end: index == types.length - 1 ? 0 : 6,
                  top: 4,
                  bottom: 4,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected ? colors.primaryContainer : colors.surface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.outline,
                  ),
                ),
                child: CustomText(
                  text: label,
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
