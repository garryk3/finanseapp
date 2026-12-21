// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Checkbox с кликабельной подписью — одна target ≥48dp. Disabled сохраняет
/// читаемый label. [tristate] включает промежуточное состояние. Бокс и
/// подпись идут от краёв контейнера (без внутреннего горизонтального
/// отступа), иначе текст съезжает вправо от соседних пунктов (22.56).
///
/// Экраны: GoalForm (multi-select активов цели), фильтры Аудита/Операций,
/// подтверждения в формах.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.label,
    this.onChanged,
    this.tristate = false,
  });

  final bool? value;
  final String label;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: Semantics(
        label: label,
        checked: value ?? false,
        enabled: onChanged != null,
        child: Clickable(
          onPressed: onChanged == null ? null : () => onChanged!(value != true),
          decoration: WidgetStatePropertyAll<Decoration>(
            BoxDecoration(borderRadius: AppRadii.input),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(vertical: AppSpacing.xs),
          ),
          child: Row(
            children: <Widget>[
              Checkbox(
                state: switch (value) {
                  null => CheckboxState.indeterminate,
                  true => CheckboxState.checked,
                  false => CheckboxState.unchecked,
                },
                tristate: tristate,
                onChanged: onChanged == null
                    ? null
                    : (CheckboxState? state) => onChanged!(switch (state) {
                        CheckboxState.checked => true,
                        CheckboxState.unchecked => false,
                        _ => null,
                      }),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppText(
                  label,
                  style: AppTheme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
