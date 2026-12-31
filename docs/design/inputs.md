# Inputs, select и фильтры

## 1. Text fields

```dart
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key, required this.label, this.controller, this.focusNode,
    this.hint, this.helperText, this.errorText, this.keyboardType,
    this.textInputAction, this.onChanged, this.onSubmitted,
    this.enabled = true, this.readOnly = false, this.obscureText = false,
    this.maxLines = 1, this.minLines, this.maxLength,
    this.prefixIcon, this.suffix, this.autofocus = false,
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
}

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key, required this.controller, required this.label,
    this.hint, this.onChanged, this.onClear, this.enabled = true,
  });
  final TextEditingController controller;
  final String label;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool enabled;
}

class AppAmountField extends StatelessWidget {
  const AppAmountField({
    super.key, required this.controller, required this.label,
    required this.currencySuffix, this.errorText, this.helperText,
    this.onChanged, this.enabled = true, this.autofocus = false,
    this.allowZero = false, this.maxFractionDigits = 2,
  });
  final TextEditingController controller;
  final String label, currencySuffix;
  final String? errorText, helperText;
  final ValueChanged<String>? onChanged;
  final bool enabled, autofocus, allowZero;
  final int maxFractionDigits;
}
```

`AppAmountField` принимает digits и обе `.`/`,` как decimal separator, не допускает
экспоненту и более maxFractionDigits. Он не конвертирует в Money и не округляет: parsing
и ошибки выполняет feature logic. Суффикс валюты не является частью returned string.
Error связывается с input Semantics, keyboard numeric с decimal option, enabled=false
не стирает controller.

## 2. Date и generic select

```dart
class AppDatePickerField extends StatelessWidget {
  const AppDatePickerField({
    super.key, required this.label, required this.valueText,
    required this.firstDate, required this.lastDate, required this.onChanged,
    this.errorText, this.helperText, this.enabled = true,
  });
  final String label, valueText;
  final DateTime firstDate, lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? errorText, helperText;
  final bool enabled;
}

class AppSelectItem<T> {
  const AppSelectItem({
    required this.value, required this.label,
    this.subtitle, this.icon, this.colorKey, this.enabled = true,
    this.group,
  });
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final String? colorKey;
  final bool enabled;
  final String? group;
}

class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key, required this.label, required this.items,
    required this.onChanged, this.value, this.hint, this.errorText,
    this.enabled = true, this.searchable = false, this.searchLabel = 'Поиск',
  });
  final String label;
  final List<AppSelectItem<T>> items;
  final ValueChanged<T> onChanged;
  final T? value;
  final String? hint, errorText;
  final bool enabled, searchable;
  final String searchLabel;
}

/// Мультиселект (22.13): триггер-поле + якорный попап со строкой-чекбоксом
/// на опцию; выбор применяется сразу, панель не закрывается; футер —
/// сброс набора. Пустой набор — placeholder триггера.
class AppMultiSelect<T> extends StatefulWidget {
  const AppMultiSelect({
    super.key, required this.items, required this.values,
    required this.onChanged, required this.placeholder,
    this.resetLabel = 'Сбросить', this.doneLabel = 'Готово',
    this.showReset = true, this.minSelected = 0, this.maxSelected,
    this.enabled = true,
  });
  final List<AppSelectItem<T>> items;
  final Set<T> values;
  final ValueChanged<Set<T>> onChanged;
  final String placeholder;
  final String resetLabel;
  final String doneLabel;
  final bool showReset;
  final int minSelected;
  final int? maxSelected;
  final bool enabled;
}
```

Футер попапа `AppMultiSelect` — «Сбросить» слева и «Готово» справа на одном
уровне (28.5); «Готово» закрывает попап, сохраняя применённый на лету выбор.
`showReset: false` скрывает сброс слева, когда пустой набор недопустим
(сравнение активов, 28.6). `minSelected`/`maxSelected` не дают снять выбор
ниже минимума и отметить сверх максимума — прямо в попапе, без расхождения
состояния панели и ViewModel.

Date picker (shadcn `DatePicker` внутри `AppDatePickerField`) возвращает DateTime без
бизнес-конвертации; ViewModel преобразует LocalDate. Диапазон `firstDate..lastDate`
кладётся в `stateBuilder` календаря: вне диапазона даты disabled. Поле read-only,
отображаемое значение — готовый `valueText` из feature (placeholder-подпись).
На узком портретном экране диалог календаря подгоняется под доступную ширину
(сначала сокращается padding диалога, затем scaling), чтобы все 7 столбцов дат
оставались в границах `CalendarGrid` и правый столбец был кликабелен.

### AppPeriodField (period / date range filter)

```dart
enum AppPeriodPreset { month, year, all, custom }

final class AppDateRange {
  AppDateRange({required DateTime start, required DateTime end});
  factory AppDateRange.between(DateTime a, DateTime b);
  final DateTime start, end; // date-only, inclusive, start <= end
  bool contains(DateTime date);
}

final class AppPeriodSelection {
  const AppPeriodSelection({required this.range, required this.preset});
  final AppDateRange range;
  final AppPeriodPreset preset;
}

class AppPeriodField extends StatelessWidget {
  const AppPeriodField({
    super.key, required this.value, required this.today, this.earliest,
    required this.formatDate, this.onChanged, this.onSelected,
    this.label, this.enabled = true,
    this.fromLabel, this.toLabel,
  }) : assert(onChanged != null || onSelected != null);
  final AppDateRange value;
  final DateTime today;
  final DateTime? earliest;
  final String Function(DateTime date) formatDate;
  final ValueChanged<AppDateRange>? onChanged;
  final ValueChanged<AppPeriodSelection>? onSelected;
  final String? label;
  final bool enabled;
  final String? fromLabel, toLabel;
}

Future<AppPeriodSelection?> showAppPeriodDialog(
  BuildContext context, {
  required AppDateRange value,
  required DateTime today,
  DateTime? earliest,
  required String Function(DateTime date) formatDate,
  double? anchorLeft,
  String? fromLabel,
  String? toLabel,
});
```

Поле показывает точный диапазон «дата–дата» (готовые строки через
`formatDate`; компонент не форматирует бизнес-даты сам) и по тапу открывает
диалог: пресеты «Месяц» (1-е число текущего месяца…`today`), «Год» (1 января…`today`),
«Всё время» (`earliest`…`today`, без `earliest` — `today`…`today`) и произвольный
диапазон из двух `AppDatePickerField`. Границы `AppDateRange` включительные и
нормализуются `AppDateRange.between`; выбор пресета сразу возвращает
`AppPeriodSelection` и закрывает диалог, «Готово» возвращает `custom` с черновиком.
Поля custom-диапазона ограничены `earliest ?? 1900-01-01`…`today` (будущие даты
и даты вне `earliest` disabled; `today` — верхняя граница). Заголовок диалога —
`titleLarge`; на ширине <300dp или text scale >1.15 пресеты складываются в
столбец, а поля диапазона — в столбец при ширине <340dp или text scale >1.15,
чтобы подписи не обрезались. Подписи `«С»/«По»` по умолчанию берутся из
`UIKitStrings.periodFrom/periodTo` (переопределяются `fromLabel`/`toLabel`).
Триггер — `AppFilterField` с семантикой «подпись/диапазон», значением
`bodyLarge/onSurface` (не приглушённым placeholder-ом), `Semantics(button: true,
enabled: enabled)` и tap-action; при `enabled: false` поле визуально и
семантически disabled и не открывает диалог. Нужен хотя бы один из
`onChanged`/`onSelected` (assert). Если задан `onSelected`, вызывается только он
и получает и диапазон, и пресет (`AppPeriodSelection`); `onChanged` в этом
случае не вызывается.

Пример использования (диапазон и пресет хранятся в состоянии экрана):

```dart
AppPeriodField(
  label: 'Период',
  value: period.range,
  today: DateTime.now(),
  earliest: DateTime(2020, 1, 1),
  formatDate: (date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}',
  onSelected: (selection) => setState(() => period = selection),
)
```

Если пресет не нужен, достаточно `onChanged`:

```dart
AppPeriodField(
  value: range,
  today: DateTime.now(),
  formatDate: formatDate,
  onChanged: (next) => setState(() => range = next),
)
```

Generic select — композиция поверх shadcn `Select` (`AppSelectControl`: триггер,
попап `SelectItemButton` без `follow` — трекинг якоря ломает `pumpAndSettle` в тестах;
адаптивная конверсия в mobile-шторку `DrawerConfiguration` отключена
(`adaptiveOverlay: false`): на всех платформах и в любом контексте, вне и внутри
диалога, селект открывается anchored-попапом у поля (тап вне закрывает только попап,
значение применяется сразу; у `RawDialogRoute` нет `DrawerOverlay`, и раньше в модалке
на Android адаптивный drawer падал с assertion — 24.4);
`showAppSelectSheet` помечен `@Deprecated`, шторка — только совместимость).
Generic value сравнивается по equality; отсутствие value среди items — assert в debug
и безопасный hint, не crash в production. `AppSelectItem.colorKey` (hex `#RRGGBB`
или legacy allowlist) окрашивает иконку опции в попапе и иконку триггера через
`resolveEntityColor`; без `icon` для категорий рисуется точка цвета.
Попап у якоря (`showAppAnchoredPopup`) учитывает нижний inset `AppScaffold`
(плавающий `AppNavigationBar`/FAB), SafeArea и клавиатуру (26.9): панель целиком
помещается над баром, длинный список скроллится, футер с кнопками всегда
доступен для тапа.

## 3. Финансовые selects — только presentation options

```dart
class AppCurrencyOption {
  const AppCurrencyOption({
    required this.code, required this.name, this.fractionDigits = 2,
    this.enabled = true,
  });
  final String code, name;
  final int fractionDigits;
  final bool enabled;
}

class AppCurrencySelect extends StatelessWidget {
  const AppCurrencySelect({
    super.key, required this.label, required this.items,
    required this.onChanged, this.valueCode, this.errorText,
    this.enabled = true, this.disabledReason,
  });
  final String label;
  final List<AppCurrencyOption> items;
  final ValueChanged<String> onChanged;
  final String? valueCode, errorText, disabledReason;
  final bool enabled;
}

class AppCategoryOption {
  const AppCategoryOption({
    required this.id, required this.name, this.icon,
    this.colorKey, this.archived = false,
  });
  final int id;
  final String name;
  final IconData? icon;
  final String? colorKey;
  final bool archived;
}

class AppCategorySelect extends StatelessWidget {
  const AppCategorySelect({
    super.key, required this.label, required this.items,
    required this.onChanged, this.valueId, this.errorText,
    this.enabled = true, this.kindLabel, this.archivedLabel,
  });
  final String label;
  final List<AppCategoryOption> items;
  final ValueChanged<int> onChanged;
  final int? valueId;
  final String? errorText, kindLabel, archivedLabel;
  final bool enabled;
}

class AppAssetOption {
  const AppAssetOption({
    required this.id, required this.name, required this.kindLabel,
    required this.currencyCode, this.archived = false,
  });
  final int id;
  final String name, kindLabel, currencyCode;
  final bool archived;
}

class AppAssetSelect extends StatelessWidget {
  const AppAssetSelect({
    super.key, required this.label, required this.items,
    required this.onChanged, this.valueId, this.errorText,
    this.enabled = true, this.searchable = true, this.archivedLabel,
  });
  final String label;
  final List<AppAssetOption> items;
  final ValueChanged<int> onChanged;
  final int? valueId;
  final String? errorText;
  final bool enabled, searchable;
  final String? archivedLabel;
}
```

Options архивных объектов допустимы только для historical current value; onChanged для
archived не вызывается, а сами архивные опции остаются видимыми и disabled в попапе.
`archivedLabel` — подпись для архивных опций в попапе (если `null`, показывается без
подписи; закрытые акцентом подписи остаются на усмотрение вызывающего кода).
Длинный список searchable фильтрует по name/code без сети.
`disabledReason` доступен Semantics и визуально под currency lock ровно одной
семантической подписью (без дублирования текста).

## 4. Segments и filters

Общий фильтр Операций — `AppFilterField` (28.2):

```dart
class AppFilterField extends StatelessWidget {
  const AppFilterField({
    super.key, required this.placeholder, required this.semanticLabel,
    this.chips = const <Widget>[], this.onTap,
    this.onReset, this.resetTooltip = 'Сбросить фильтры',
    this.icon = LucideIcons.filter,
    this.enabled = true,
    this.placeholderAsValue = false,
  });
  final String placeholder, semanticLabel, resetTooltip;
  final List<Widget> chips;
  final VoidCallback? onTap, onReset;
  final IconData icon;
  final bool enabled, placeholderAsValue;
}
```

Пустое поле — 36dp с плейсхолдером; с чипами — `Wrap` выбранных значений.
Для чипсов в поле используется `AppChip(compact: true)` высотой
`AppSpacing.filterChipHeight` (28dp): один ряд чипсов и крестик общего сброса
(хит-зона 48×36dp, видимая иконка 18dp) дают ровно 36dp, как у пустого поля
(этап 29); при переносе на несколько строк поле растёт, зазоры `Wrap` — 8dp
(`AppSpacing.xs`). Удаляемый `AppChip` в компактном поле имеет крестик 28dp
(≥24dp WCAG 2.2), вне компактного — 48dp ширины.
`onReset` добавляет крестик общего сброса в правом краю поля рядом с чипами
(отступ `AppSpacing.xs`); тап по нему не открывает попап фильтров.
Поле экспортирует `Semantics(button: true, enabled: enabled, onTap: ...)`:
включённый триггер имеет `SemanticsAction.tap`, disabled — `enabled: false`, без
tap-action и с приглушёнными фоном/рамкой/текстом/иконкой. Крестик `onReset`
также уважает `enabled` (disabled не вызывает callback и не имеет tap-action) и
отдаёт `SemanticsAction.tap` во включённом состоянии. `placeholderAsValue`
показывает текст значением (`bodyLarge/onSurface`) вместо placeholder;
используется `AppPeriodField`.

```dart
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

class AppSegmentedControl<T> extends StatefulWidget {
  const AppSegmentedControl({
    super.key, required this.segments, required this.selected,
    required this.onSelectionChanged, this.expanded = true,
  });
  final List<AppSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;

  /// `false` — (устаревший) горизонтальный скролл, контрастный scrollbar с track,
  /// edge-fade и автоподвод выбранного сегмента только по горизонтали
  /// (длинные подписи на узких экранах).
  final bool expanded;
}

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key, required this.label, required this.selected,
    required this.onSelected, this.icon, this.count,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;
  final int? count;
}

class AppFilterBar extends StatelessWidget {
  const AppFilterBar({
    super.key, required this.children, this.onReset, this.resetLabel,
    this.activeCount = 0,
  });
  final List<Widget> children;
  final VoidCallback? onReset;
  final String? resetLabel;
  final int activeCount;
}

class AppCollapsibleFilterPanel extends StatelessWidget {
  const AppCollapsibleFilterPanel({
    super.key, required this.expanded, required this.onExpandedChanged,
    required this.showLabel, required this.hideLabel, this.activeCount = 0,
    this.countLabelBuilder, this.leading, this.minContentExtent = 120,
    this.panelPadding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    required this.child,
  });
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final String showLabel, hideLabel;
  final int activeCount;
  final String Function(int activeCount)? countLabelBuilder;
  final Widget? leading;
  final double minContentExtent;
  final EdgeInsetsGeometry panelPadding;
  final Widget child;
}

class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key, required this.title, required this.children,
    this.subtitle, this.errorText,
  });
  final String title;
  final String? subtitle, errorText;
  final List<Widget> children;
}
```

Single-select control запрещает пустой selected; multi-select используется только filters.
При 320dp сегменты делят ширину поровну; не влезающая подпись обрезается с ellipsis и прокручивается `OverflowMarquee` по наведению (22.72/22.80).
FilterBar использует horizontal scroll/Wrap и показывает Reset только при activeCount>0.
FormSection задаёт компактный rhythm 12dp, errors не сдвигают label за пределы viewport.
Компактные фильтры/поля/сегменты — единая высота 36dp (`AppSpacing.controlHeight`, 24.2 → 36dp в 26.2).
Внутренний отступ трека сегментов — 2dp, вертикальный padding сегмента — 4dp
(`AppSpacing.xxs`): подписи (включая мобильный масштаб шрифта) не обрезаются снизу
в светлой и тёмной темах (24.3). Радиус подсветки активного сегмента концентричен
треку: `AppRadii.md` (12dp) минус внутренний отступ 2dp = 10dp (24.1.1).
Вкладки Операций показывают под табами только переключатель «Показать все фильтры» /
«Скрыть фильтры» (семантика expanded); вид операции — `AppSelect` в раскрываемой
панели: «Доходы и расходы» — «Все»/«Доход»/«Расход» (24.5), «Операции по активам» —
«Все»/«Пополнение»/«Снятие»/«Перевод исх.»/«Перевод вх.» (24.6), рядом с поиском,
периодом/активами. Счётчик на свёрнутой кнопке включает вид операции и остальные
активные фильтры; «Все» — non-null sentinel, сбрасывающий фильтр (ранее вид операции
был сегментом под табами, 23.3).

### AppCollapsibleFilterPanel

Сворачиваемая панель фильтров объединяет необязательный `leading` (табы/сегменты
над переключателем), кнопку `AppButton` с иконкой `chevronDown/chevronUp` и
раскрываемый `child` — готовые поля фильтров потребителя. Переключатель обёрнут
в `MergeSemantics` + `Semantics(expanded: expanded)`; при `activeCount > 0` и
заданном `countLabelBuilder` подпись свёрнутой кнопки берётся из него, иначе
используется `showLabel`; раскрытая кнопка всегда показывает `hideLabel`.
`onExpandedChanged(!expanded)` вызывается один раз на тап.

В ограниченном по высоте контексте (`AppScrollAwareSection`, тело экрана)
`LayoutBuilder` + `Flexible` ограничивают раскрытую панель остатком высоты после
`leading`/переключателя минус `minContentExtent`, сохраняя минимальную высоту для
контента под шапкой (не меньше `AppSpacing.minTouchTarget`, чтобы на коротком
экране панель не сжималась до нуля); панель прокручивается внутри через
`SingleChildScrollView` с `panelPadding`, а её `ScrollNotification` гасятся и не
всплывают к `AppScrollAwareArea`. Свёрнутый `child` остаётся в дереве через
`Offstage`/`TickerMode`/`ExcludeFocus`, поэтому неконтролируемые поля сохраняют
введённое состояние, но скрыты от семантики/тапов и теряют фокус при
сворачивании. В неограниченном контексте (например,
внутри `AppListView`) панель не ограничивает высоту и растёт по содержимому.
Анимация `AnimatedSize` отключается при `MediaQuery.disableAnimationsOf`
(рендерится без `AnimatedSize`).
В паре с `AppScrollAwareSection` передавайте `forceVisible: expanded`, чтобы
раскрытая панель не скрывалась при скролле списка (фокус внутри шапки
удерживается секцией автоматически).

Пример:

```dart
AppScrollAwareSection(
  forceVisible: filtersExpanded,
  header: AppCollapsibleFilterPanel(
    expanded: filtersExpanded,
    onExpandedChanged: (value) => setState(() => filtersExpanded = value),
    showLabel: 'Show all filters',
    hideLabel: 'Hide filters',
    activeCount: activeFilters,
    countLabelBuilder: (count) => 'Show all filters ($count)',
    leading: AppSegmentedControl<String>(
      segments: const [
        AppSegment(value: 'all', label: 'All'),
        AppSegment(value: 'transactions', label: 'Transactions'),
      ],
      selected: {kind},
      onSelectionChanged: (values) => setState(() => kind = values.first),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelect<String>(
          label: 'Type',
          value: selectedType,
          items: typeItems,
          onChanged: setSelectedType,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchField(
          controller: searchController,
          label: 'Search',
          onChanged: setQuery,
        ),
      ],
    ),
  ),
  child: AppListView(children: rows),
)
```

Если панель живёт внутри `AppSection` (который уже даёт горизонтальные отступы),
передайте `panelPadding: EdgeInsets.zero`, чтобы не удваивать inset.

## 5. Input tests

- Amount: `1000`, `1000,25`, `1000.25`; reject `1e3`, `-5`, третий знак при 2 digits;
  error/helper и disabled reason читаются Semantics.
- Date limits и RU locale; returned date один раз. Select empty/value missing/long list,
  archived disabled и search.
- Keyboard done/next, clear button width 48dp (height 36dp в поле), error restoration после исправления.
- Segments single selection не становится empty; filters Reset сбрасывает один callback.
- Все inputs: light/dark, font scale 1.3, 320dp, длинный label/error без overflow.
