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
/// Хром поля даты (`AppDatePickerField`); селекты с 22.6 — shadcn `Select`
/// (см. `AppSelectControl`).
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
                  : theme.textTheme.bodySmall.copyWith(color: scheme.error),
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
/// С 22.6 селекты переведены на shadcn `Select` (попап вместо шторки);
/// функция оставлена как обёртка совместимости для редких прямых вызовов.
@Deprecated('Селекты на shadcn Select (22.6); шторка — только совместимость')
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

/// Оболочка селекта на shadcn `Select` (22.6): триггер с прежним хромом
/// поля (`AppSelectField`: заливка, бордер, радиус, padding), попап с
/// опциональным поиском; disabled-опции видны, но не выбираются.
/// Сигнатуры специализированных селектов при этом не меняются.
class AppSelectControl<T> extends StatelessWidget {
  const AppSelectControl({
    required this.items,
    required this.value,
    required this.enabled,
    required this.onChanged,
    required this.placeholder,
    this.errorText,
    this.helperText,
    this.searchable = false,
    this.searchLabel = 'Поиск',
    this.triggerLabel,
    this.triggerIcon,
    this.popupItem,
  });

  final List<AppSelectItem<T>> items;
  final T? value;
  final bool enabled, searchable;
  final ValueChanged<T> onChanged;
  final String placeholder, searchLabel;
  final String? errorText, helperText;

  /// Подпись в триггере по выбранной опции (по умолчанию — label).
  final String Function(AppSelectItem<T> item)? triggerLabel;

  /// Leading-иконка триггера по выбранной опции.
  final Widget? Function(AppSelectItem<T> item)? triggerIcon;

  /// Кастомная строка попапа; по умолчанию — label/subtitle/icon опции.
  final Widget Function(BuildContext context, AppSelectItem<T> item)? popupItem;

  AppSelectItem<T>? _itemFor(T itemValue) =>
      items.where((item) => item.value == itemValue).firstOrNull;

  Widget _defaultPopupItem(BuildContext context, AppSelectItem<T> item) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    return SelectItemButton<T>(
      value: item.value,
      enabled: item.enabled,
      child: Row(
        children: <Widget>[
          if (item.icon != null) ...<Widget>[
            Icon(
              item.icon,
              size: 20,
              color: item.enabled ? scheme.onSurfaceVariant : scheme.outline,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final below = errorText ?? helperText;
    return AppShadcnLocalTheme(
      // Builder: densityGap нужен из shadcn-темы внутри локального скоупа.
      child: Builder(
        builder: (context) {
          final shadcnTheme = Theme.of(context);
          final densityGap = shadcnTheme.density.baseGap * shadcnTheme.scaling;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Select<T>(
                value: value,
                enabled: enabled,
                onChanged: enabled
                    ? (selected) {
                        if (selected != null) onChanged(selected);
                      }
                    : null,
                placeholder: AppText(
                  placeholder,
                  style: theme.textTheme.bodyLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                expandIcon: const Icon(LucideIcons.chevronsUpDown),
                theme: SelectTheme(
                  // Дефолтная конфигурация попапа Select, но без follow:
                  // follow тикает каждый кадр за якорем, и на desktop
                  // `pumpAndSettle` с открытым списком не завершается.
                  // На мобильной платформе конверсия в drawer не страдает.
                  overlayConfiguration: PopoverConfiguration(
                    follow: false,
                    offset: Offset(0, densityGap),
                    alignment: Alignment.topCenter,
                    widthConstraint: PopoverConstraint.anchorFixedSize,
                    overlayBarrier: OverlayBarrier(
                      padding: EdgeInsets.symmetric(vertical: densityGap),
                      borderRadius: BorderRadius.circular(shadcnTheme.radiusLg),
                    ),
                  ),
                  borderRadius: AppRadii.input,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: (context, states, decoration) {
                    final base = decoration is BoxDecoration
                        ? decoration
                        : const BoxDecoration();
                    return base.copyWith(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                      border: Border.all(
                        color: errorText == null
                            ? scheme.outline
                            : scheme.error,
                      ),
                      borderRadius: AppRadii.input,
                    );
                  },
                ),
                itemBuilder: (context, itemValue) {
                  final item = _itemFor(itemValue);
                  final icon = item == null ? null : triggerIcon?.call(item);
                  return Row(
                    children: <Widget>[
                      if (icon != null) ...<Widget>[
                        icon,
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Expanded(
                        child: AppText(
                          item == null
                              ? '—'
                              : (triggerLabel?.call(item) ?? item.label),
                          style: theme.textTheme.bodyLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                },
                popup: SelectPopup<T>.builder(
                  enableSearch: searchable,
                  searchPlaceholder: AppText(searchLabel, maxLines: 1),
                  builder: (context, query) {
                    final normalized = (query ?? '').trim().toLowerCase();
                    final filtered = normalized.isEmpty
                        ? items
                        : items
                              .where(
                                (item) =>
                                    item.label.toLowerCase().contains(
                                      normalized,
                                    ) ||
                                    (item.subtitle?.toLowerCase().contains(
                                          normalized,
                                        ) ??
                                        false),
                              )
                              .toList();
                    return SelectItemList(
                      children: <Widget>[
                        for (final item in filtered)
                          (popupItem ?? _defaultPopupItem)(context, item),
                      ],
                    );
                  },
                ),
              ),
              if (below != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                AppText(
                  below,
                  style: errorText == null
                      ? theme.textTheme.bodySmall
                      : theme.textTheme.bodySmall.copyWith(color: scheme.error),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Generic select: поле с выбранным значением, открывает список опций в
/// попапе shadcn `Select`. Отсутствие value среди items — assert в debug и
/// безопасный hint в production (inputs.md §2).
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(label, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.xxs),
        AppSelectControl<T>(
          items: items,
          value: value,
          enabled: enabled,
          onChanged: onChanged,
          placeholder: hint ?? '—',
          errorText: errorText,
          searchable: searchable,
          searchLabel: searchLabel,
        ),
      ],
    );
  }
}
