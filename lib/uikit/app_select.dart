// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_bottom_sheet.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Хром поля-триггера select/date: контейнер в стиле shadcn-поля (border,
/// радиус [AppRadii.input]), отображаемое значение, опциональные leading/
/// trailing, inline error/helper снизу. Touch target ≥48dp.
///
/// Общий для `AppSelect`/`AppAssetSelect`/`AppCategorySelect`/
/// `AppCurrencySelect`/`AppDatePickerField` — цвета берутся из material-токенов
/// (dual-режим), shadcn-часть (`Clickable`) заключена в локальный скоуп.
class AppSelectField extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.valueText,
    this.onTap,
    this.leading,
    this.trailing,
    this.errorText,
    this.helperText,
  });

  final String valueText;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final String? errorText, helperText;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final below = errorText ?? helperText;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Clickable(
            onPressed: onTap,
            decoration: WidgetStatePropertyAll<Decoration>(
              BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                border: Border.all(
                  color: errorText == null ? scheme.outline : scheme.error,
                ),
                borderRadius: AppRadii.input,
              ),
            ),
            padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
              const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
            ),
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: AppText(
                    valueText,
                    style: theme.textTheme.bodyLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  IconTheme(
                    data: IconThemeData(color: scheme.onSurfaceVariant),
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
          if (below != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            AppText(
              below,
              style: errorText == null
                  ? theme.textTheme.bodySmall
                  : theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

/// Элемент generic select: значение, подпись, опциональные subtitle/icon;
/// disabled элементы видны, но не выбираются.
class AppSelectItem<T> {
  const AppSelectItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool enabled;
}

/// Показывает bottom sheet с поиском (опционально) и списком опций.
/// Возвращает выбранное значение через `Navigator.pop`.
///
/// Экраны: все select-поля форм — выбор валюты, категории, актива, базовой
/// валюты, видов из справочников.
Future<T?> showAppSelectSheet<T>({
  required BuildContext context,
  required List<AppSelectItem<T>> items,
  T? selectedValue,
  String? title,
  bool searchable = false,
  String searchLabel = 'Поиск',
}) {
  return showAppBottomSheet<T>(
    context: context,
    builder: (sheetContext) => _AppSelectSheet<T>(
      items: items,
      selectedValue: selectedValue,
      title: title,
      searchable: searchable,
      searchLabel: searchLabel,
    ),
  );
}

class _AppSelectSheet<T> extends StatefulWidget {
  const _AppSelectSheet({
    required this.items,
    this.selectedValue,
    this.title,
    this.searchable = false,
    this.searchLabel = 'Поиск',
  });

  final List<AppSelectItem<T>> items;
  final T? selectedValue;
  final String? title;
  final bool searchable;
  final String searchLabel;

  @override
  State<_AppSelectSheet<T>> createState() => _AppSelectSheetState<T>();
}

class _AppSelectSheetState<T> extends State<_AppSelectSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final query = _query.trim().toLowerCase();
    final items = widget.searchable && query.isNotEmpty
        ? widget.items
              .where(
                (item) =>
                    item.label.toLowerCase().contains(query) ||
                    (item.subtitle?.toLowerCase().contains(query) ?? false),
              )
              .toList()
        : widget.items;

    return AppShadcnLocalTheme(
      child: AppBottomSheet(
        title: widget.title,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.searchable) ...<Widget>[
              AppSearchField(
                controller: _searchController,
                label: widget.searchLabel,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = item.value == widget.selectedValue;
                  return Clickable(
                    onPressed: item.enabled
                        ? () => Navigator.of(context).pop(item.value)
                        : null,
                    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
                      const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        if (item.icon != null) ...<Widget>[
                          Icon(
                            item.icon,
                            size: 20,
                            color: item.enabled
                                ? scheme.onSurfaceVariant
                                : scheme.outline,
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              AppText(
                                item.label,
                                style: textTheme.bodyLarge,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                softWrap: true,
                              ),
                              if (item.subtitle != null)
                                AppText(
                                  item.subtitle!,
                                  style: textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(LucideIcons.check, color: scheme.primary),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Generic select: поле с выбранным значением, открывает список опций в
/// bottom sheet. Отсутствие value среди items — assert в debug и безопасный
/// hint в production (inputs.md §2).
///
/// Экраны: редко напрямую — формы предпочитают специализированные selects;
/// BaseCurrencyScreen (выбор из enabled-валют), справочники.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.searchable = false,
    this.searchLabel = 'Поиск',
  });

  final String label;
  final List<AppSelectItem<T>> items;
  final ValueChanged<T> onChanged;
  final T? value;
  final String? hint, errorText;
  final bool enabled, searchable;
  final String searchLabel;

  @override
  Widget build(BuildContext context) {
    assert(value == null || items.any((item) => item.value == value));
    final textTheme = AppTheme.of(context).textTheme;
    final selectedItem = items.where((item) => item.value == value).firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(label, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.xxs),
        AppSelectField(
          valueText: selectedItem?.label ?? hint ?? '—',
          errorText: errorText,
          trailing: const Icon(LucideIcons.chevronsUpDown),
          onTap: enabled
              ? () async {
                  final result = await showAppSelectSheet<T>(
                    context: context,
                    items: items,
                    selectedValue: value,
                    title: label,
                    searchable: searchable,
                    searchLabel: searchLabel,
                  );
                  if (result != null) onChanged(result);
                }
              : null,
        ),
      ],
    );
  }
}
