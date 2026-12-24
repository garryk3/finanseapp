// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_text.dart';

export 'package:finanseapp/uikit/app_entity_color.dart'
    show parseEntityHexColor, resolveCategoryColor, resolveEntityColor;

/// Категория дохода/расхода как presentation-опция.
/// [colorKey] — `#RRGGBB` или legacy semantic key
/// (`primary|secondary|tertiary|surfaceContainerHighest`), иначе neutral.
class AppCategoryOption {
  const AppCategoryOption({
    required this.id,
    required this.name,
    this.icon,
    this.colorKey,
    this.archived = false,
  });

  final int id;
  final String name;
  final IconData? icon;
  final String? colorKey;
  final bool archived;
}

/// Выбор категории дохода/расхода. Архивные категории видны только как
/// текущее historical value и не выбираются (inputs.md §3).
///
/// Экраны: CashflowForm (категория записи), фильтры журнала Операций,
/// фильтры Аналитики (по категориям).
class AppCategorySelect extends StatelessWidget {
  const AppCategorySelect({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.valueId,
    this.errorText,
    this.enabled = true,
    this.kindLabel,
    this.archivedLabel,
  });

  final String label;
  final List<AppCategoryOption> items;
  final ValueChanged<int> onChanged;
  final int? valueId;
  final String? errorText, kindLabel;

  /// Подпись архивных опций — приходит из feature View.
  final String? archivedLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    AppCategoryOption? optionFor(int id) =>
        items.where((item) => item.id == id).firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(label, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.labelGap),
        AppSelectControl<int>(
          items: <AppSelectItem<int>>[
            for (final item in items)
              AppSelectItem<int>(
                value: item.id,
                label: item.name,
                subtitle: item.archived ? archivedLabel : kindLabel,
                icon: item.icon,
                enabled: !item.archived,
              ),
          ],
          value: valueId,
          enabled: enabled,
          onChanged: onChanged,
          placeholder: '—',
          errorText: errorText,
          helperText: kindLabel,
          searchable: true,
          triggerIcon: (item) {
            final option = optionFor(item.value);
            if (option == null) return null;
            final color = resolveCategoryColor(context, option.colorKey);
            if (option.icon == null) {
              if (option.colorKey == null) return null;
              return _CategoryColorDot(color: color);
            }
            return Icon(option.icon, size: 18, color: color);
          },
          popupItem: (popupContext, item) {
            final theme = AppTheme.of(popupContext);
            final option = optionFor(item.value);
            return SelectItemButton<int>(
              value: item.value,
              enabled: item.enabled,
              child: Row(
                children: <Widget>[
                  if (item.icon != null)
                    Icon(
                      item.icon,
                      size: 20,
                      color: resolveCategoryColor(
                        popupContext,
                        option?.colorKey,
                      ),
                    )
                  else if (option?.colorKey != null)
                    _CategoryColorDot(
                      color: resolveCategoryColor(
                        popupContext,
                        option?.colorKey,
                      ),
                    ),
                  if (item.icon != null || option?.colorKey != null)
                    const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AppText(
                          item.label,
                          style: theme.textTheme.bodyLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                        ),
                        if (item.subtitle != null)
                          AppText(
                            item.subtitle!,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Точка цвета категории, когда у категории нет собственной иконки.
class _CategoryColorDot extends StatelessWidget {
  const _CategoryColorDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
