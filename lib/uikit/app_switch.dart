// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Switch с кликабельной подписью — одна target ≥48dp. Подпись и
/// переключатель идут от краёв контейнера (без внутреннего
/// горизонтального отступа), иначе текст съезжает вправо от
/// соседних элементов (22.52). Высота — 48dp, как у остальных
/// фильтров/полей (22.79).
///
/// Экраны: Настройки (опции), CashflowForm (явная опция «влияет на баланс»),
/// формы с булевыми флагами.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.label,
    this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: Semantics(
        label: label,
        toggled: value,
        enabled: onChanged != null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Clickable(
            onPressed: onChanged == null ? null : () => onChanged!(!value),
            decoration: WidgetStatePropertyAll<Decoration>(
              BoxDecoration(borderRadius: AppRadii.input),
            ),
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              EdgeInsets.symmetric(vertical: AppSpacing.xs),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AppText(
                    label,
                    style: AppTheme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
