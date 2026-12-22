// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Полноширинное поле фильтров: вид и высота поля-селекта, внутри — чипы
/// выбранных фильтров (22.77).
///
/// Пусто — [placeholder] приглушённым текстом с иконкой; выбрано что-то —
/// чипы в `Wrap`, блок растёт по высоте. Вся область, кроме крестиков чипов,
/// открывает попап фильтров через [onTap].
///
/// Экраны: Операции → Доходы и расходы (общий фильтр).
class AppFilterField extends StatelessWidget {
  const AppFilterField({
    super.key,
    required this.placeholder,
    required this.semanticLabel,
    this.chips = const <Widget>[],
    this.onTap,
    this.icon = LucideIcons.filter,
  });

  /// Подпись пустого поля («Все фильтры»).
  final String placeholder;

  /// Семантика триггера (кнопка открытия фильтров).
  final String semanticLabel;

  /// Чипы выбранных фильтров; пустой список — плейсхолдер.
  final List<Widget> chips;

  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final empty = chips.isEmpty;
    return AppShadcnLocalTheme(
      child: Semantics(
        container: true,
        button: true,
        label: semanticLabel,
        // Пустое поле: подпись кнопки — «Фильтры», плейсхолдер не дублируем
        // в семантике. С чипами — читаются и значения (22.77).
        excludeSemantics: empty,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Clickable(
            onPressed: onTap,
            decoration: WidgetStatePropertyAll<Decoration>(
              BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                border: Border.all(color: scheme.outline),
                borderRadius: AppRadii.input,
              ),
            ),
            // Padding как у селекта (22.61) с компактным текстом 23.2;
            // чипы растягивают блок.
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
            ),
            child: empty
                ? Row(
                    children: <Widget>[
                      Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppText(
                          placeholder,
                          style: theme.textTheme.bodyLarge.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: chips,
                  ),
          ),
        ),
      ),
    );
  }
}
