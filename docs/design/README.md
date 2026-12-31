# glfuikit — контракты компонентов

Этот каталог содержит контракты дизайн-системы. Реализация — `lib/src/theme/*.dart`
и `lib/src/widgets/*.dart`, публичный вход — `package:glfuikit/glfuikit.dart`
(ядро — `ShadcnApp` из пакета `shadcn_flutter`). Публичный вход реэкспортирует
потребительские символы ядра (`ShadcnApp`, `ThemeMode`, `LucideIcons`,
`ThemeData`, `ColorScheme`, `Typography`), поэтому приложению не нужна прямая
зависимость от `shadcn_flutter`. При расхождении контракта и кода контракт
правится в той же задаче, что меняет сигнатуру.

## Для пользователей пакета

Начните с [`guide.md`](guide.md) — человекочитаемого гайда: установка, первое
приложение, тема и токены, локализация, каталог компонентов, рецепты экранов,
пример и разработка. Остальные файлы этого каталога — подробные контракты
API и дизайн-правила для разработчиков пакета и агентов.

## Порядок чтения

1. `guide.md` — обзор пакета, настройка, рецепты и каталог компонентов.
2. `foundations.md` — токены темы (`AppTheme.of`, `AppColorScheme`), палитры `AppThemePalette`/`AppThemePaletteScope`, spacing, shapes, semantic colors, типографика.
3. `primitives.md` — базовые обёртки, layout, кнопки, навигация, feedback.
4. `inputs.md` — поля, select, filters и form sections.
5. `finance.md` — деньги, активы, операции, цели и summary.
6. `charts.md` — presentation models, line/cashflow charts и доступная альтернатива.
7. `patterns.md` — loading/empty/error/confirm, inline-сообщения, scroll-aware фильтры и обязательные widget-тесты.

## Обязательные правила

- Chrome-строки компонентов (дефолтные подписи поиска/сброса, семантические
  статусы «Выполняется»/«Загрузка»/«Ошибка», подписи серий графиков) имеют
  русские значения по умолчанию и **всегда переопределяемы** optional-параметрами
  (`searchLabel`, `resetLabel`, `pendingLabel`, `clearTooltip`, `errorLabel`,
  `archivedLabel`, `incomeLabel/expenseLabel/netLabel` и т.п.). Приложение
  передаёт итоговые строки; компоненты не являются словарём.
- Строки, которые компонент показывает самостоятельно (tooltip «Назад», barrier
  label, «Отмена»/«Готово», значения color picker), берутся из `UIKitStrings`.
  Пакет содержит русские значения по умолчанию (`RuUIKitStrings`); приложение
  может зарегистрировать свой `LocalizationsDelegate<UIKitStrings>` или
  переопределить строки через `UIKitStrings`.
- Public API принимает только immutable presentation values (`String`, `bool`, `num`,
  `DateTime`, опции/модели пакета) и callbacks. Доменные модели, repositories, DAO,
  локализация приложения и service locator запрещены.
- Все видимые labels приходят готовыми строками из feature-слоя приложения.
  Компоненты не форматируют бизнес-дату/курс/деньги по собственным правилам.
- Компоненты читают тему через `AppTheme.of(context)` (токены `AppColorScheme`/
  `AppTextTheme` поверх shadcn-темы) и `AppSemanticColors.of(context)`. Прямые
  `Color(...)`, `Colors.*`, самодельные shadows/gradients запрещены даже внутри
  новых виджетов; `AppTheme.defaultSeedColor` (или переданный в
  `AppShadcnTheme.light/dark(seedColor: ...)` цвет), палитра акцентов и chart
  tokens находятся в `lib/src/theme/`.
- Сырые виджеты дизайн-систем (`package:flutter/`, `package:shadcn_flutter/`)
  существуют только внутри соответствующей обёртки и theme-зоны
  (`lib/src/**`, тесты). Приложение-потребитель может включить собственный
  analyzer guard, запрещающий сырые виджеты вне пакета.
- Touch targets минимум 48×48dp, соседние targets разнесены минимум на 8dp. Icon-only
  action обязан иметь `tooltip`/`semanticLabel`.
- Каждый компонент проверяется light/dark, enabled/disabled/pending/error где применимо,
  320dp width, font scale 1.3 и длинным русским текстом. Не полагаться на golden как на
  единственный тест: callbacks и Semantics проверяются отдельно.
- При `MediaQuery.disableAnimations` или доступном Reduce motion индикаторы и transitions
  не содержат бесконечной декоративной анимации. Skeleton не читается TalkBack как текст.
- В сигнатурах ниже тела намеренно опущены. Дополнительные optional параметры можно
  добавлять только обратно совместимо; обязательные параметры нельзя удалять без
  обновления контракта, README и тестов.

## Карта компонентов

| Компонент | Назначение |
|---|---|
| `AppScaffold`, `AppTopAppBar`, `AppBreadcrumbs` | Каркас экрана, шапка, хлебные крошки |
| `AppBottomInset`, `AppBottomSheet` | Единый нижний отступ над плавающим баром/FAB; шторка |
| `AppScrollAwareArea`/`AppScrollAwareHeader`, `AppScrollAwareSection`, `AppCollapsibleFilterPanel` | Закреплённые фильтры/табы, скрывающиеся при скролле; сворачиваемая панель фильтров с внутренним скроллом |
| `AppAdaptiveGrid`, `AppEqualHeightRow`, `AppInfoGrid`, `AppListView`, `AppGridView` | Адаптивная и список/сетка layout-обёртки, информационная карточка-сетка |
| `AppSection`/`AppSectionHeader`, `AppCard`, `AppInkWell` | Секции и поверхности контента |
| `AppListTile`, `AppListCard`, `AppFormSection` | Строки списков, карточка-группа строк и группировка форм |
| `AppRevisionItem`, `AppRevisionList` | Append-only список ревизий с diff |
| `AppNavigationBar`, `AppNavigationDestination`, `AppNavigationBackScope` | Универсальная нижняя навигация с произвольными иконками/destinations/callback |
| `AppButton`, `AppIconButton`, `AppFloatingActionButton` | Кнопки, icon actions, FAB |
| `AppDialog`, `AppBottomSheet`, `showAppDialog`, `showAppBottomSheet`, `showAppSnackBar` | Подтверждения, выборы, тосты |
| `AppSpinner`, `AppSkeleton`, `AppSkeletonList`, `AppProgress` | Loading-состояния |
| `AppChip`, `AppCategoryChip`, `AppTooltip`, `AppDivider`, `AppBadge`-роли | Бейджи, подсказки, разделители |
| `AppSwitch`, `AppCheckbox`, `AppRadioListTile`, `AppSegmentedControl` | Переключатели и сегменты |
| `AppPinDots`, `AppPinKeypad` | Индикатор и цифровая клавиатура PIN-кода |
| `AppPopupMenu`, `showAppAnchoredPopup` | Anchored-меню и попапы |
| `AppRefreshIndicator` | Pull-to-refresh |
| `AppTextField`, `AppSearchField`, `AppAmountField`, `AppDatePickerField` | Поля ввода и даты |
| `AppSelect`, `AppMultiSelect`, `AppSelectField` | Универсальные селекты и мультиселекты |
| `AppCurrencySelect`, `AppCategorySelect`, `AppAssetSelect` | Финансовые presentation-селекты |
| `AppColorPicker`, `parseEntityHexColor`, `resolveEntityColor`, `resolveCategoryColor`, `contrastOnEntityColor`, `resolveCategoryPaletteColor` | Выбор цвета сущностей и производные цвета |
| `AppFilterChip`, `AppFilterBar`, `AppFilterField`, `AppPeriodField` (+ `AppDateRange`, `AppPeriodPreset`, `AppPeriodSelection`, `showAppPeriodDialog`) | Фильтры и выбор периода: пресеты Месяц/Год/Всё время + произвольный диапазон |
| `AppMoneyText`, `AppMoneyDelta`, `AppExchangeRateText`, `AppAmountBlur`, `AppMoneyVisibility` | Денежные presentation-виджеты |
| `AppMetric`, `AppSummaryCard`, `AppCashflowSummary` | Метрики и сводки |
| `AppAssetListTile`, `AppOperationListTile`, `AppDateHeader`, `AppGoalCard` | Строки и карточки финансовых сущностей |
| `AppBreakdownItem`, `AppBreakdownGroup`, `AppBreakdownSection` | Разбивка сумм по категориям с кольцевой диаграммой и строками |
| `AppEmptyState`, `AppErrorState`, `AppWarningBanner`, `AppInlineMessage`, `AppConfirmDialog` | Состояния, inline-сообщения и подтверждения |
| `AppChartFrame`, `AppChartLegend`, `AppChartTooltip`, `AppLineChart`, `AppCashflowChart`, `AppPieChart` | Графики и доступная альтернатива |

## Общие тестовые фикстуры

Тестовый host использует `ShadcnApp` (темы `AppShadcnTheme.light()`/`dark()` —
пресеты Zinc с брендовым primary; локальная обёртка `AppShadcnLocalTheme` для
точечных host'ов), `UIKitStrings.delegate` и bounded 320×640/800×600 размеры.
Длинная строка: «Очень длинное название финансовой операции, которое должно
полностью переноситься без обрезки». Проверяются:

- отсутствие `RenderFlex overflow` и `FlutterError`;
- читаемый semantics label/value и отсутствие смысла только в цвете;
- один callback на один tap, отсутствие callback в disabled/pending;
- клавиатура/focus там, где есть input, и system insets для dialogs/sheets;
- numeric values полностью доступны, если на узком экране применяется visual ellipsis.
