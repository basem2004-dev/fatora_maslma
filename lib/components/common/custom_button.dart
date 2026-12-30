import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import 'custom_text.dart';

// الزر المستخدم في كل التطبيق
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onTap,
    this.width,
    this.height = 56,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    this.color,
    this.textColor,
    this.textStyle = AppTextStyles.button,
    this.icon,
    this.iconSize = 24,
    this.outlined = false,
    this.side,
  });

  final String text;
  final VoidCallback? onTap;
  final double? width;
  final double height;
  final EdgeInsets padding;
  final Color? color;
  final Color? textColor;
  final TextStyle textStyle;
  final IconData? icon;
  final double iconSize;
  final bool outlined;
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    var background = color ?? (outlined ? Colors.transparent : colors.primary);
    var foreground =
        textColor ?? (outlined ? colors.onSurface : colors.onPrimary);
    var border = side ?? BorderSide(color: colors.outline);
    // ألوان الزر المعطّل
    if (onTap == null) {
      background = colors.onSurface.withValues(alpha: 0.1);
      foreground = colors.onSurface.withValues(alpha: 0.5);
      border = BorderSide(color: colors.outlineVariant);
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          constraints: BoxConstraints(minHeight: height),
          padding: padding,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: outlined ? Border.fromBorderSide(border) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: CustomText(
                  text: text,
                  style: textStyle,
                  color: foreground,
                  textAlign: TextAlign.center,
                ),
              ),
              if (icon != null) ...[
                const Gap(8),
                Icon(icon, size: iconSize, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
