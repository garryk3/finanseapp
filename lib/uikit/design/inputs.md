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

Generic select — композиция поверх shadcn `Select` (`AppSelectControl`: триггер,
попап `SelectItemButton` без `follow` — трекинг якоря ломает `pumpAndSettle` в тестах;
адаптивная конверсия в mobile-шторку `DrawerConfiguration` включается только
при наличии `DrawerOverlay` в дереве: у `RawDialogRoute` его нет, поэтому в модалке
«Все фильтры» на Android выбор падал с assertion — внутри диалога попап идёт
anchored-слоем поверх диалога (тап вне закрывает только попап, значение
применяется сразу), вне диалога мобильный drawer и закрытие по BACK сохранены (24.4);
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
    this.enabled = true, this.searchable = true,
  });
  final String label;
  final List<AppAssetOption> items;
  final ValueChanged<int> onChanged;
  final int? valueId;
  final String? errorText;
  final bool enabled, searchable;
}
```

Options архивных объектов допустимы только для historical current value; onChanged для
archived не вызывается. Длинный список searchable фильтрует по name/code без сети.
`disabledReason` доступен Semantics и визуально под currency lock.

## 4. Segments и filters

Общий фильтр Операций — `AppFilterField` (28.2):

```dart
class AppFilterField extends StatelessWidget {
  const AppFilterField({
    super.key, required this.placeholder, required this.semanticLabel,
    this.chips = const <Widget>[], this.onTap,
    this.onReset, this.resetTooltip = 'Сбросить фильтры',
    this.icon = LucideIcons.filter,
  });
  final String placeholder, semanticLabel, resetTooltip;
  final List<Widget> chips;
  final VoidCallback? onTap, onReset;
  final IconData icon;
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

## 5. Input tests

- Amount: `1000`, `1000,25`, `1000.25`; reject `1e3`, `-5`, третий знак при 2 digits;
  error/helper и disabled reason читаются Semantics.
- Date limits и RU locale; returned date один раз. Select empty/value missing/long list,
  archived disabled и search.
- Keyboard done/next, clear button width 48dp (height 36dp в поле), error restoration после исправления.
- Segments single selection не становится empty; filters Reset сбрасывает один callback.
- Все inputs: light/dark, font scale 1.3, 320dp, длинный label/error без overflow.
