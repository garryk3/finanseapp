// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:flutter/services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Текстовое поле: label над input (DESIGN.md §5), hint, helper, inline
/// error (связан с input Semantics), prefix/suffix. Disabled не стирает
/// controller.
///
/// Экраны: все формы — название актива/категории/цели, комментарии
/// операций, адрес квартиры, ставка счёта (AccountForm, CategoryForm,
/// TransactionForm, CashflowForm, GoalForm, PropertyForm, CurrencyForm).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffix,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint, helperText, errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled, readOnly, obscureText, autofocus;
  final int maxLines;
  final int? minLines, maxLength;
  final IconData? prefixIcon;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    final below = errorText ?? helperText;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(label, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          // Высота одиночного поля — компактные 32dp, как у селектов,
          // поиска и фильтров (24.2). Минимум (не фикс): многострочное поле
          // и helper/error снизу могут расти по контенту.
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: maxLines == 1 ? AppSpacing.controlHeight : 0,
            ),
            child: TextField(
              // Контроллер может смениться на той же позиции в списке полей
              // (например, при условных полях формы). shadcn вызывает
              // `onChanged` из `didUpdateWidget` при смене контроллера — это
              // setState во время build. Ключ пересоздаёт состояние поля.
              key: controller == null ? null : ObjectKey(controller),
              // Единый радиус полей форм (22.41) — как у селектов.
              borderRadius: AppRadii.input,
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              enabled: enabled,
              readOnly: readOnly,
              obscureText: obscureText,
              // Явный компактный padding для однострочного поля (24.2):
              // дефолтный padding shadcn (densityGap) при масштабе 1.25
              // поднимал высоту выше компактных 32dp.
              padding: maxLines == 1
                  ? const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    )
                  : null,
              // Текст одиночного поля по центру высоты 32dp (24.2);
              // без этого растянутый минимум уводит текст вверх на ~4dp.
              textAlignVertical: maxLines == 1
                  ? TextAlignVertical.center
                  : null,
              maxLines: maxLines,
              minLines: minLines,
              maxLength: maxLength,
              autofocus: autofocus,
              hintText: hint,
              features: <InputFeature>[
                if (prefixIcon != null) InputLeadingFeature(Icon(prefixIcon)),
                if (suffix != null) InputTrailingFeature(suffix!),
                if (below != null)
                  InputAboveBelowFeature.below(
                    AppText(
                      below,
                      style: errorText == null
                          ? textTheme.bodySmall
                          : textTheme.bodySmall.copyWith(
                              color: theme.colorScheme.error,
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
