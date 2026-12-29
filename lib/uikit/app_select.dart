// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_bottom_sheet.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_checkbox.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_popup_menu.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Хром поля-триггера select/date: контейнер в стиле shadcn-поля (border,
/// радиус [AppRadii.input]), отображаемое значение, опциональные leading/
/// trailing, inline error/helper снизу. Компактная высота 32dp (24.2).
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
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.controlHeight,
            ),
            child: Clickable(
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
                // Компактная высота поля 32dp, как у инпута/селекта (24.2).
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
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
/// disabled элементы видны, но не выбираются. [colorKey] окрашивает иконку
/// сущности (категория/банк/брокер) через общий резолвер UIKit.
class AppSelectItem<T> {
  const AppSelectItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.colorKey,
    this.enabled = true,
    this.group,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final String? colorKey;
  final bool enabled;

  /// Заголовок секции в мультиселекте: соседние пункты с одинаковой
  /// группой рендерятся под одним заголовком (22.22).
  final String? group;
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
class AppSelectControl<T> extends StatefulWidget {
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
              color: !item.enabled
                  ? scheme.outline
                  : item.colorKey != null
                  ? resolveEntityColor(context, item.colorKey)
                  : scheme.onSurfaceVariant,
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
  State<AppSelectControl<T>> createState() => _AppSelectControlState<T>();
}

class _AppSelectControlState<T> extends State<AppSelectControl<T>> {
  OverlayCompleter<dynamic>? _openCompleter;

  void _handleOpen(OverlayCompleter<dynamic> completer) {
    if (!mounted) return;
    setState(() => _openCompleter = completer);
  }

  void _handleClosed(OverlayCompleter<dynamic> completer) {
    if (!mounted || !identical(_openCompleter, completer)) return;
    setState(() => _openCompleter = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final below = widget.errorText ?? widget.helperText;
    return AppShadcnLocalTheme(
      // Builder: densityGap нужен из shadcn-темы внутри локального скоупа.
      child: Builder(
        builder: (context) {
          final shadcnTheme = Theme.of(context);
          final densityGap = shadcnTheme.density.baseGap * shadcnTheme.scaling;
          // Единый вид селекта во всех контекстах и на всех платформах:
          // только anchored-попап у поля. Адаптивная конверсия shadcn в
          // drawer отключена — иначе на Android селект открывался бы
          // шторкой вне диалога и попапом внутри диалога (24.4).
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PopScope(
                canPop: _openCompleter == null,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) _openCompleter?.close();
                },
                child: Select<T>(
                  value: widget.value,
                  enabled: widget.enabled,
                  // Триггер не ниже компактной высоты полей 32dp (24.2).
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.controlHeight,
                  ),
                  onChanged: widget.enabled
                      ? (selected) {
                          // null — легитимный выбор пункта со значением
                          // null («Все») у nullable-селектов (22.62);
                          // у не-nullable T (такого пункта нет) null
                          // означает отмену и не пробрасывается.
                          if (selected != null ||
                              widget.items.any((item) => item.value == null)) {
                            widget.onChanged(selected as T);
                          }
                        }
                      : null,
                  placeholder: AppText(
                    widget.placeholder,
                    style: theme.textTheme.bodyLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Иконка 16dp: дефолтные 24dp + padding поднимали триггер
                  // выше компактных 32dp (24.2).
                  expandIcon: const Icon(LucideIcons.chevronsUpDown, size: 16),
                  theme: SelectTheme(
                    // Всегда anchored-попап: без adaptive-конверсии в шторку
                    // (единое поведение вне и внутри диалогов на Android).
                    adaptiveOverlay: false,
                    // Дефолтная конфигурация попапа Select, но без follow:
                    // follow тикает каждый кадр за якорем, и на desktop
                    // `pumpAndSettle` с открытым списком не завершается.
                    // Обёртка отслеживает открытый попап, чтобы системный
                    // BACK закрывал именно его (PopScope выше).
                    overlayConfiguration: _TrackedSelectPopoverConfiguration(
                      onOpen: _handleOpen,
                      onClosed: _handleClosed,
                      follow: false,
                      offset: Offset(0, densityGap),
                      alignment: Alignment.topCenter,
                      widthConstraint: PopoverConstraint.anchorFixedSize,
                      overlayBarrier: OverlayBarrier(
                        padding: EdgeInsets.symmetric(vertical: densityGap),
                        borderRadius: BorderRadius.circular(
                          shadcnTheme.radiusLg,
                        ),
                      ),
                    ),
                    borderRadius: AppRadii.input,
                    // Padding триггера (24.2); нижняя граница высоты
                    // 32dp — constraints выше.
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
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
                          color: widget.errorText == null
                              ? scheme.outline
                              : scheme.error,
                        ),
                        borderRadius: AppRadii.input,
                      );
                    },
                  ),
                  itemBuilder: (context, itemValue) {
                    final item = widget._itemFor(itemValue);
                    final icon = item == null
                        ? null
                        : widget.triggerIcon?.call(item);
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
                                : (widget.triggerLabel?.call(item) ??
                                      item.label),
                            style: theme.textTheme.bodyLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                  popup: SelectPopup<T>.builder(
                    // shrinkWrap: попап подстраивается под высоту контента —
                    // при малом числе пунктов нет пустого хвоста до дефолтных
                    // 240dp (22.35); потолок maxHeight пакета при этом
                    // сохраняется, длинные списки так же скроллятся.
                    shrinkWrap: true,
                    enableSearch: widget.searchable,
                    searchPlaceholder: AppText(widget.searchLabel, maxLines: 1),
                    builder: (context, query) {
                      final normalized = (query ?? '').trim().toLowerCase();
                      final filtered = normalized.isEmpty
                          ? widget.items
                          : widget.items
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
                            (widget.popupItem ?? widget._defaultPopupItem)(
                              context,
                              item,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (below != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                AppText(
                  below,
                  style: widget.errorText == null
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

/// Конфигурация попапа селекта, сообщающая владельцу о его открытии и
/// закрытии: `PopScope` в [AppSelectControl] по BACK закрывает именно попап.
class _TrackedSelectPopoverConfiguration extends PopoverConfiguration {
  _TrackedSelectPopoverConfiguration({
    required this.onOpen,
    required this.onClosed,
    required super.alignment,
    super.follow,
    super.offset,
    super.widthConstraint,
    super.overlayBarrier,
  });

  final ValueChanged<OverlayCompleter> onOpen;
  final ValueChanged<OverlayCompleter> onClosed;

  @override
  OverlayCompleter<T?> show<T>(BuildContext context, WidgetBuilder builder) {
    final completer = super.show<T>(context, builder);
    onOpen(completer);
    completer.future.whenComplete(() => onClosed(completer));
    return completer;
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
        const SizedBox(height: AppSpacing.labelGap),
        AppSelectControl<T>(
          items: items,
          value: value,
          enabled: enabled,
          onChanged: onChanged,
          placeholder: hint ?? '—',
          errorText: errorText,
          searchable: searchable,
          searchLabel: searchLabel,
          triggerIcon: (item) => item.icon == null
              ? null
              : Icon(
                  item.icon,
                  size: 18,
                  color: item.colorKey != null
                      ? resolveEntityColor(context, item.colorKey)
                      : AppTheme.of(context).colorScheme.onSurfaceVariant,
                ),
        ),
      ],
    );
  }
}

/// Мультиселект: триггер в стиле поля select, попап со строкой-чекбоксом
/// на опцию. Выбор применяется сразу при каждом переключении (панель не
/// закрывается), пустой набор — placeholder-триггер («все»). Кнопка
/// сброса в футере очищает выбор.
///
/// Экраны: фильтр по видам активов (22.13), Фильтры Операций (22.22).
class AppMultiSelect<T> extends StatefulWidget {
  const AppMultiSelect({
    super.key,
    required this.items,
    required this.values,
    required this.onChanged,
    required this.placeholder,
    this.resetLabel = 'Сбросить',
    this.doneLabel = 'Готово',
    this.showReset = true,
    this.minSelected = 0,
    this.maxSelected,
    this.enabled = true,
  });

  final List<AppSelectItem<T>> items;
  final Set<T> values;
  final ValueChanged<Set<T>> onChanged;
  final String placeholder;
  final String resetLabel;

  /// Кнопка закрытия попапа в правом нижнем углу футера (28.5).
  final String doneLabel;

  /// Показывать ли кнопку сброса слева от «Готово» (28.6: в сравнении
  /// активов минимум 2 выбранных, сброс в пустой набор недопустим).
  final bool showReset;

  /// Минимум/максимум выбранных пунктов (28.6): при минимуме выбранный
  /// пункт нельзя снять, при максимуме невыбранный нельзя отметить.
  final int minSelected;
  final int? maxSelected;
  final bool enabled;

  @override
  State<AppMultiSelect<T>> createState() => _AppMultiSelectState<T>();
}

class _AppMultiSelectState<T> extends State<AppMultiSelect<T>> {
  final GlobalKey _anchorKey = GlobalKey();

  String _summary() {
    if (widget.values.isEmpty) return widget.placeholder;
    return widget.items
        .where((item) => widget.values.contains(item.value))
        .map((item) => item.label)
        .join(', ');
  }

  Future<void> _open() async {
    await showAppAnchoredPopup<void>(
      context: context,
      anchorKey: _anchorKey,
      builder: (routeContext) => _MultiSelectPanel<T>(
        items: widget.items,
        values: widget.values,
        resetLabel: widget.resetLabel,
        doneLabel: widget.doneLabel,
        showReset: widget.showReset,
        minSelected: widget.minSelected,
        maxSelected: widget.maxSelected,
        onChanged: widget.onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final selected = widget.values.isNotEmpty;
    return AppShadcnLocalTheme(
      child: Semantics(
        button: true,
        enabled: widget.enabled,
        label: _summary(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.controlHeight,
          ),
          child: Clickable(
            key: _anchorKey,
            onPressed: widget.enabled ? _open : null,
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              // Компактная высота поля 32dp, как у инпута/селекта (24.2).
              EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
            ),
            decoration: WidgetStatePropertyAll<Decoration>(
              BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                border: Border.all(color: scheme.outline),
                borderRadius: AppRadii.input,
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AppText(
                    _summary(),
                    style: theme.textTheme.bodyLarge.copyWith(
                      color: selected
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  LucideIcons.chevronsUpDown,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Панель мультиселекта: чекбокс-строки + футер со сбросом. Локальное
/// состояние синхронизируется с родителем при каждом переключении.
class _MultiSelectPanel<T> extends StatefulWidget {
  const _MultiSelectPanel({
    required this.items,
    required this.values,
    required this.resetLabel,
    required this.doneLabel,
    required this.showReset,
    required this.minSelected,
    required this.maxSelected,
    required this.onChanged,
  });

  final List<AppSelectItem<T>> items;
  final Set<T> values;
  final String resetLabel, doneLabel;
  final bool showReset;
  final int minSelected;
  final int? maxSelected;
  final ValueChanged<Set<T>> onChanged;

  @override
  State<_MultiSelectPanel<T>> createState() => _MultiSelectPanelState<T>();
}

class _MultiSelectPanelState<T> extends State<_MultiSelectPanel<T>> {
  late Set<T> _selected = {...widget.values};

  bool _enabled(AppSelectItem<T> item) {
    if (!item.enabled) return false;
    final checked = _selected.contains(item.value);
    if (checked) return _selected.length > widget.minSelected;
    return widget.maxSelected == null || _selected.length < widget.maxSelected!;
  }

  void _toggle(T value, bool checked) {
    if (checked) {
      if (widget.maxSelected != null &&
          _selected.length >= widget.maxSelected!) {
        return;
      }
    } else if (_selected.length <= widget.minSelected) {
      return;
    }
    setState(() {
      if (checked) {
        _selected.add(value);
      } else {
        _selected.remove(value);
      }
    });
    widget.onChanged(Set<T>.unmodifiable(_selected));
  }

  void _reset() => _toggleAll(<T>{});

  void _toggleAll(Set<T> next) {
    setState(() => _selected = {...next});
    widget.onChanged(Set<T>.unmodifiable(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    return AppShadcnLocalTheme(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 220),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Длинный список (много активов + группы) ограничивается
              // высотой попапа и скроллится; футер сброса остаётся
              // закреплённым (22.80).
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (var i = 0; i < widget.items.length; i++) ...[
                        if (widget.items[i].group != null &&
                            (i == 0 ||
                                widget.items[i - 1].group !=
                                    widget.items[i].group))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.md,
                              AppSpacing.xxs,
                            ),
                            child: AppText(
                              widget.items[i].group!,
                              style: AppTheme.of(context).textTheme.labelSmall
                                  .copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        // Внутренний отступ попапа: сам AppCheckbox идёт от
                        // краёв (22.56).
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: AppCheckbox(
                            value: _selected.contains(widget.items[i].value),
                            label: widget.items[i].subtitle == null
                                ? widget.items[i].label
                                : '${widget.items[i].label} · ${widget.items[i].subtitle}',
                            onChanged: _enabled(widget.items[i])
                                ? (checked) => _toggle(
                                    widget.items[i].value,
                                    checked ?? false,
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xxs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: widget.showReset
                            ? AppButton(
                                label: widget.resetLabel,
                                variant: AppButtonVariant.text,
                                onPressed: _selected.isEmpty ? null : _reset,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppButton(
                      label: widget.doneLabel,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
