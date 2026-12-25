# UIKit FinanseApp — контракты для реализации

Этот каталог содержит проектные контракты компонентов. Реализация — `lib/uikit/*.dart`
(ядро приложения — `ShadcnApp` из пакета `shadcn_flutter`, этап 22); при расхождении
контракта и кода контракт правится в той же задаче, что меняет сигнатуру.

## Порядок чтения

1. `foundations.md` — токены темы (`AppTheme.of`, `AppColorScheme`), spacing, shapes, semantic colors, типографика.
2. `primitives.md` — базовые обёртки, layout, кнопки, навигация, feedback.
3. `inputs.md` — поля, select, filters и form sections.
4. `finance.md` — деньги, активы, операции, цели и summary.
5. `charts.md` — presentation models, line/cashflow charts и доступная альтернатива.
6. `patterns.md` — empty/error/confirm и обязательные widget-тесты.
7. Корневой `DESIGN.md` — визуальные принципы и готовые экранные паттерны.

## Обязательные правила

- Chrome-строки компонентов (дефолтные подписи поиска/сброса, семантические
  статусы «Выполняется»/«Загрузка»/«Ошибка», подписи серий графиков) имеют
  русские значения по умолчанию и **всегда переопределяемы** optional-параметрами
  (`searchLabel`, `resetLabel`, `pendingLabel`, `clearTooltip`, `errorLabel`,
  `archivedLabel`, `incomeLabel/expenseLabel/netLabel` и т.п.). Feature View
  передаёт итоговые строки; UIKit не является словарём.

- Public API принимает только immutable presentation values (`String`, `bool`, `num`,
  `DateTime`, UIKit options/models) и callbacks. `Asset`, `Money`, `Decimal`,
  `CashflowEntry`, repositories, DAO, `AppLocalizations` и `ServiceLocator` запрещены.
- Все видимые labels приходят готовыми русскими строками из feature View. UIKit не
  содержит словарей и не форматирует бизнес-дату/курс по собственным правилам.
- Компоненты читают тему через `AppTheme.of(context)` (токены `AppColorScheme`/
  `AppTextTheme` поверх shadcn-темы) и `AppSemanticColors.of(context)`. Прямые
  `Color(...)`, `Colors.*`, самодельные shadows/gradients запрещены даже внутри
  новых UIKit widgets; разрешённый seed (`AppTheme.seedColor`), палитра акцентов
  и chart tokens находятся в `lib/app/theme/`.
- Сырые виджеты дизайн-систем (`package:flutter/`, `package:shadcn_flutter/`) существуют
  только внутри соответствующей UIKit-обёртки и theme-зон (`lib/uikit/**`,
  `lib/app/theme/**`, тесты): гейт `restrict_raw_flutter` (вендорный форк в
  `vendor/restrict_raw_flutter`), `dart analyze lib --fatal-infos` в CI. Feature
  код не использует ignore-for-file и не обходит analyzer guard.
- Touch targets минимум 48×48dp, соседние targets разнесены минимум на 8dp. Icon-only
  action обязан иметь `tooltip`/`semanticLabel`.
- Каждый компонент проверяется light/dark, enabled/disabled/pending/error где применимо,
  320dp width, font scale 1.3 и длинным русским текстом. Не полагаться на golden как на
  единственный тест: callbacks и Semantics проверяются отдельно.
- При `MediaQuery.disableAnimations` или доступном Reduce motion индикаторы и transitions
  не содержат бесконечной декоративной анимации. Skeleton не читается TalkBack как текст.
- В сигнатурах ниже тела намеренно опущены. Дополнительные optional параметры можно
  добавлять только обратно совместимо; обязательные параметры нельзя удалять без обновления
  контракта, `DESIGN.md`, PLAN и тестов.

## Маппинг «компонент → экраны»

Сводная таблица, где какой компонент использовать при реализации экранов
(та же подпись продублирована doc-комментарием «Экраны: …» у каждого
public API). Экраны — из матрицы `docs/architecture/navigation_and_screens.md` §5.

| Компонент | Экраны |
|---|---|
| AppScaffold, AppTopAppBar | Все экраны (каркас); `large` — Dashboard, Аналитика |
| AppBottomInset | Единый нижний отступ над плавающим баром/FAB: `AppListView` автоматически, `SingleChildScrollView`/футеры — виджетом (25.5) |
| AppScrollAwareArea/AppScrollAwareHeader | Экраны с закреплёнными фильтрами/табами: Операции, Активы, Категории, Валюты, Справочники, Регулярные (24.9) |
| AppAdaptiveGrid | Все master-экраны на fold/планшете: Dashboard, Активы, Цели, Аналитика, Настройки, Ещё; формы — `maxColumns: 1` |
| AppSection/AppSectionHeader | Dashboard, Настройки, детали активов/операций, Аналитика, Ещё |
| AppCard, AppInkWell | Dashboard, Активы, Цели, Аналитика, Настройки, Ещё |
| AppListTile, AppListView | Ещё, Настройки, Валюты, Справочники, Аудит, детали |
| AppNavigationBar | Адаптивный shell (задача 3.5, 24.1) — 5 root-разделов |
| AppButton, AppIconButton, AppFAB | Все экраны: Save/Create, backup, delete, trailing-действия, добавление операции |
| AppDialog, AppBottomSheet, showAppSnackBar | Все подтверждения/выборы/commit-toast — формы, Настройки, Операции |
| AppSpinner, AppSkeleton, AppProgress | Loading-состояния всех экранов; progress — Цели, GoalDetails, импорт |
| AppChip, AppTooltip, AppDivider | Фильтры/бейджи, icon-only действия, Аудит/детали |
| AppSwitch, AppCheckbox, AppRadioListTile | Настройки, CashflowForm, GoalForm, BaseCurrencyScreen, фильтры |
| AppPopupMenu | Trailing-меню списков: Операции, Активы, Цели, Справочники |
| AppRefreshIndicator | Журналы: Операции, Активы, Цели, Валюты |
| AppTextField, AppSearchField, AppAmountField, AppDatePickerField | Все формы и фильтры журналов/аудита |
| AppSelect + showAppSelectSheet | BaseCurrencyScreen, справочники, общие выборы |
| AppCurrencySelect | AccountForm, InvestmentForm, PropertyForm, ValuationForm, CurrencyForm |
| AppCategorySelect | CashflowForm, фильтры Операций/Аналитики |
| AppColorPicker, resolveEntityColor/parseEntityHexColor | Categories, Subgroups (создание/редактирование), иконки сущностей в списках/селектах/тайлах/аналитике |
| AppAssetSelect | TransactionForm, TransferForm, CashflowForm, GoalForm |
| AppSegmentedControl | Хост Операции, Categories, Audit, Subgroups, Аналитика |
| AppFilterChip, AppFilterBar | Операции, Активы, Аналитика, Аудит |
| AppFormSection | Все формы |
| AppMoneyText, AppMoneyDelta, AppExchangeRateText | Dashboard, детали, TransactionDetails, CashflowDetails, Аналитика |
| AppMetric, AppSummaryCard, AppCashflowSummary | Dashboard, Аналитика, GoalDetails, Операции |
| AppAssetListTile | AssetsScreen, Dashboard, GoalForm |
| AppOperationListTile, AppDateHeader | Журналы Операции |
| AppCategoryChip | CashflowForm, фильтры Аналитики/Операций, Categories |
| AppGoalCard | GoalsScreen, Dashboard |
| AppEmptyState, AppErrorState | Все списки/экраны; compact — offline курсы/обновления |
| AppWarningBanner | Главная (резервный курс, BR-C-9); неразрушающие предупреждения поверх данных |
| AppConfirmDialog | Все delete, импорт backup, unsaved back |
| AppChartFrame/Legend/Tooltip, AppLineChart, AppCashflowChart, AppPieChart | Аналитика, Dashboard |

## Общие тестовые фикстуры

Тестовый host использует `ShadcnApp` (темы `AppShadcnTheme.light()`/`dark()` —
пресеты Zinc с брендовым primary; локальная обёртка `AppShadcnLocalTheme` — точечно
под material-host'ами старых тестов), `AppLocalizations` и bounded
320×640/800×600 размеры. Длинная строка: «Очень длинное название финансовой операции,
которое должно полностью переноситься без обрезки». Проверяются:

- отсутствие `RenderFlex overflow` и `FlutterError`;
- читаемый semantics label/value и отсутствие смысла только в цвете;
- один callback на один tap, отсутствие callback в disabled/pending;
- клавиатура/focus там, где есть input, и system insets для dialogs/sheets;
- numeric values полностью доступны, если на узком экране применяется visual ellipsis.
