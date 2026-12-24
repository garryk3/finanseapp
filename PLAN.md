# PLAN.md — FinanseApp

Живой трекер разработки. Завершённые этапы архивирует `release-manager` после релиза;
нумерация задач и ссылки на бизнес-правила сохраняются.

## Как выполнять задачу

1. Найти только свою секцию (`grep -n -E '^### NN\.' PLAN.md`), прочитать указанные
   архитектурные документы и `Files`. Не переписывать чужие контракты.
2. Сначала написать перечисленный failing test и убедиться в причине падения, затем
   реализовать минимальный объём до pass. Не менять ожидание под ошибочную реализацию.
3. `Files: Create/Modify/Test` — исчерпывающий expected diff, кроме generated l10n/Drift,
   schema dump и обязательной регистрации в DI/router. Не создавать пустые заглушки.
4. Все UI-строки — `lib/l10n/app_ru.arb`, raw Material wrappers — только `lib/uikit/`.
   Domain не импортирует Flutter/Drift/signals; ViewModel получает зависимости конструктором.
5. Общий DoD: format; `flutter analyze --fatal-infos`; `dart analyze lib --fatal-infos`;
   `flutter test`; `flutter build apk --release`; generated файлы проверены; `git diff --check`;
   статус задачи `[x]` + дата до PR. Ревью — **один раз на релиз** по диффу
   `origin/main...release/<version>` (перед слиянием в `main`): `task-reviewer`, при UI — также
   `design-reviewer`; DO NOT SHIP/REDESIGN REQUIRED блокирует, не закрытые `High` из
   APPROVE WITH FIXES обязательны до слияния в `main`. Короткий `android-tester`
   (append-only `TEST_PLAN.md`) — пачкой на этап перед релизным ревью.
6. Каждая задача — ветка `task/<NN.NN>-<slug>` **из `release/<version>`** (PR в `release/<version>`),
   sync только `git merge origin/release/<version>`. Слияние `release/<version>` → `main` — после
   релизного ревью и `plan-review`. Commit message ниже — предложение, не разрешение на commit.
   **Перед PR исполнитель обязан отдельно спросить владельца, запускать ли
   `flutter test integration_test -d linux`.**
7. Если контракт невозможно выполнить, остановиться и зафиксировать blocker; не заменять
   архитектуру молча и не уменьшать тестовое покрытие.

## Индекс этапов

| Этап | Название | Задачи | Статус | Дата |
|---|---|---|---|---|
| 1 | Базовый каркас приложения | 1.1–1.3 | ✅ | 2026-11-15 |
| 2 | Архитектурный комплект и контракты | 2.1–2.5 | ✅ | 2026-11-16 |
| 3 | Ядро, БД, UIKit и навигация | 3.1–3.6 | ✅ | 2026-11-18 |
| 4 | Справочники и курсы валют | 4.1–4.3 | ✅ | 2026-11-18 |
| 5 | Активы и оценки | 5.1–5.4 | ✅ | 2026-11-19 |
| 6 | Транзакции, переводы и аудит | 6.1–6.3 | ✅ | 2026-11-18 |
| 7 | Доходы, расходы и связь со счетами | 7.1–7.4 | ✅ | 2026-11-19 |
| 8 | Финансовые цели | 8.1–8.2 | ✅ | 2026-11-19 |
| 9 | Аналитика и графики | 9.1–9.4 | ✅ | 2026-11-19 |
| 10 | Dashboard, настройки, backup и updates | 10.1–10.6 | ✅ | 2026-11-20 |
| 11 | Сквозное качество и release readiness | 11.1–11.11 | ✅ | 2026-11-20: 11.9 — ручные проверки, не блокировали v1 |
| 12 | Расширения после v1 | 12.1–12.7 | ✅ | 2026-11-21 |
| 13 | Исправления по полному QA-прогону v1 | 13.1–13.9 | ✅ | 2026-11-21 |
| 14 | Инфраструктура релиза | 14.1 | ✅ | 2026-11-21 |
| 15 | Регулярные платежи и капитализация вкладов | 15.1–15.5 | ✅ | 2026-11-22: QA recheck TC-143…145 PASS; короткий QA 10 SKIP, полный QA v0.1.2 не проводился (решение владельца) |
| 16 | Видео-заставка при запуске | 16.1 | ✅ | 2026-11-22 |
| 17 | Числовые поля форм без стартового нуля | 17.1–17.2 | ✅ | 2026-11-22 |
| 18 | Мультивалютные инвестиции, заблокированные активы, аналитика (v0.9.0) | 18.1–18.9 | ✅ | 2026-11-23 |
| 19 | Главная: отступы, подушка безопасности, просроченные счета, разбивка капитала | 19.1–19.4 | ✅ | 2026-11-23 |
| 20 | Исправления по полному QA release candidate v0.9.0 | 20.1–20.2 | ✅ | 2026-11-23 |
| 21 | Смешанные цели, переводы с инвестициями, курсы, приватность сумм, налог, биометрия | 21.1–21.8 | ✅ | 2026-11-27 |
| 22 | Миграция дизайн-системы на shadcn_flutter + доработки по TASKS.md | 22.1–22.82 | ✅ | 2026-12-12…2026-12-21: все 22.1–22.82 закрыты (`[x]`+дата в секциях), PR #98–#184 влиты в `release/0.11.0` |
| 23 | Компактность UI, фильтры, списки и уведомления по TASKS.md | 23.1–23.11 | ✅ | 2026-12-22: все 23.1–23.11 закрыты (`[x]`+дата), PR #186–#196 влиты в `release/0.12.0` |
| 24 | Навигация, компактность, фильтры и перекомпоновка Главной по TASKS.md | 24.1–24.16 | ✅ | 2026-12-23: все 24.1–24.16 закрыты (`[x]`+дата), PR #198–#215 влиты в `release/0.13.0` |
| 25 | UI-фиксы по скриншотам: заголовки, обрезка текстов, график месяцев, scroll-aware, отступ бара | 25.1–25.5 | ✅ | 2026-12-23: все 25.1–25.5 закрыты (`[x]`+дата), PR #217 влит в `main` (релиз v0.13.1) |
| 26 | Цвета сущностей, размеры контролов, аналитика, scroll-aware, скрытие сумм, налог с ЦБ, фиксы Главной и фильтра активов | 26.1–26.9 | ⏳ | — |

Завершённые этапы 1–25 — `PLAN_ARCHIVE.md`.

## Этап 26 — Цвета сущностей, размеры контролов, аналитика, scroll-aware, скрытие сумм, налог с ЦБ, фиксы Главной и фильтра активов

Источник — 9 задач из `TASKS.md` (2026-12-24): выбор цвета категории/банка/брокера
и его влияние на иконки; увеличение размеров кнопок/селектов/табов с 32 до 36;
иконка аналитики в нижнем баре; перекомпоновка экрана аналитики; scroll-aware
шапка без фиксированной пустой полосы; позиционирование маски скрытия сумм
слева/справа; расчёт налога на вклады с необлагаемым лимитом по ключевой ставке
ЦБ РФ, загрузка/вывод/редактирование ставок; исключение области тултипа из
ссылки заблокированных активов на Главной; нижние кнопки попапа фильтра активов
не должны перекрываться навигационным баром. Нумерация продолжает этап 25;
порядок: 26.1 (миграция v8) → 26.2 → 26.3 → 26.4 → 26.5 → 26.6 → 26.7
(миграция v9) → 26.8 → 26.9. Уточнения владельца по налогу: ставку налога
задаёт пользователь вручную (прогрессия 13/15% и нерезиденты не моделируются),
расчёт только для налоговых резидентов РФ.

### 26.1 Цвет категории/банка/брокера и цвет иконки везде — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Добавить возможность выбора цвета при создании
  категории, брокера, банка — использовать shadcn_flutter ColorPicker.
  Соответственно к уже добавленным сущностям нужно иметь возможность добавить
  цвет. Соответственно переименовать пункт редактирования названия в
  редактировании с возможностью выбора цвета. То есть при создании новой
  сущности, например банка, пользователь вводит не только название, но и может
  выбрать цвет (по умолчанию — текущий). Выбранный цвет влияет на цвет иконки
  везде где используется этот актив — в операциях и тд».
- **Диагноз:** `Categories.colorKey` уже есть (nullable text), но хранит только
  allowlist-ключи (`primary|secondary|tertiary|surfaceContainerHighest`), а
  `resolveCategoryColor` понимает лишь их; у `Subgroups` колонки цвета нет
  вовсе (`Subgroup` без `colorKey`). Формы создания/редактирования категорий и
  подгрупп меняют только имя, `AppColorPicker` в uikit отсутствует, а
  `AppOperationListTile`/`AppAssetListTile`/иконки категорий в списках не
  принимают цвет сущности (иконки операций задаются видом операции, а не
  категорией/активом).
- **Суть:** хранить пользовательский цвет как hex-строку `#RRGGBB` в
  `colorKey` (для категорий — без новой колонки; для банков/брокеров добавить
  `Subgroups.colorKey` nullable text миграцией схемы v7→v8, dump
  `drift_schemas/drift_schema_v8.json`, перегенерировать Drift). Расширить
  `resolveCategoryColor` (переименовать/вынести в общий uikit-резолвер
  `resolveEntityColor`): hex `#RRGGBB` → `Color`, legacy allowlist-ключи
  сохранены, неизвестное/пустое → нейтральный `onSurfaceVariant`/текущий
  дефолт вида. Добавить uikit-обёртку `AppColorPicker` (и/или поле
  `AppColorPickerField` с превью-свотчем и открытием палитры shadcn
  `ColorPicker` в поповере/диалоге) — единственное место для raw `ColorPicker`.
  В `CategoryFormScreen` (создание категории) добавить выбор цвета с дефолтом
  текущего цвета категории/нейтрального; в `CategoriesScreen` заменить пункт
  «редактировать название» (`_CategoryAction.rename`, `_NameDialog`) на
  «Редактировать» с полями имени и цвета (`updateCategoryAppearance`/rename уже
  поддерживают `colorKey`; использовать их вместе); обновить l10n-ключи.
  В `SubgroupsScreen` (`SubgroupsViewModel`, `SubgroupRepository`,
  `SubgroupRepositoryImpl`, `ReferencesDao`) добавить `colorKey` в
  `Subgroup`/создание/редактирование: форма создания и редактирование
  названия+цвета (дефолт — текущий цвет вида: банк/брокер), `create`/`rename`
  (или `update`) принимают цвет. Пробросить цвет в отображение:
  `AppCategoryChip`, `AppCategorySelect` (иконка/точка опции), список
  категорий (`CategoriesScreen`), `SubgroupsScreen` (иконка строки),
  `AppOperationListTile` (новый параметр `iconColor`, проброшенный в
  `Icon`), операции доходов/расходов (`CashflowScreen`,
  `TransactionsScreen`, `DashboardRecentOperations`, детали операций
  `CashflowDetailsScreen`) — иконка категории/актива окрашивается цветом
  категории или банка/брокера актива; карточки/детали активов и
  `AppAssetListTile` (цвет иконки по цвету банка/брокера актива; для этого
  резолвить `Subgroup` по `bankId`/`brokerId` в VM/экранах —
  `AssetsViewModel`/`AssetsScreen`, `AccountDetailsScreen`,
  `InvestmentDetailsScreen`, `AccountFormScreen`/`InvestmentFormScreen` с
  опциями селектов); аналитика (`CategoryTotalsSection`, `CashflowDetails`).
  Учесть, что у операций `AppOperationListTile` уже есть цветовой тон суммы —
  цвет сущности применять именно к иконке. Обновить `DESIGN.md`/доки uikit.
- **Files:** Create: `lib/uikit/app_color_picker.dart`, `lib/uikit/app_entity_color.dart`,
  `drift_schemas/drift_schema_v8.json`, `test/core/database/migration_v7_v8_test.dart`.
  Modify: `lib/core/database/app_database.dart`,
  `lib/core/database/tables/subgroups.dart`, `lib/core/database/daos/references_dao.dart`,
  `lib/core/features/assets/domain/subgroup.dart`,
  `lib/core/features/assets/domain/subgroup_repository.dart`,
  `lib/core/features/assets/data/subgroup_repository_impl.dart`,
  `lib/core/features/references/ui/subgroups_screen.dart`,
  `lib/core/features/references/ui/subgroups_view_model.dart`,
  `lib/core/features/categories/domain/cashflow_category.dart`,
  `lib/core/features/categories/ui/category_form_screen.dart`,
  `lib/core/features/categories/ui/category_form_view_model.dart`,
  `lib/core/features/categories/ui/categories_screen.dart`,
  `lib/core/features/categories/ui/categories_view_model.dart`,
  `lib/core/features/assets/ui/account_details_screen.dart`,
  `lib/core/features/assets/ui/account_details_view_model.dart`,
  `lib/core/features/assets/ui/account_form_screen.dart`,
  `lib/core/features/assets/ui/investment_form_screen.dart`,
  `lib/core/features/assets/ui/assets_screen.dart`,
  `lib/core/features/assets/ui/assets_view_model.dart`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/cashflow/ui/cashflow_view_model.dart`,
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/transactions/ui/transactions_view_model.dart`,
  `lib/core/features/dashboard/ui/dashboard_recent_operations.dart`,
  `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `lib/core/features/dashboard/ui/dashboard_view_model.dart`,
  `lib/core/features/analytics/ui/category_totals_section.dart`,
  `lib/core/features/analytics/ui/cashflow_details_screen.dart`,
  `lib/core/features/analytics/ui/cashflow_details_view_model.dart`,
  `lib/uikit/app_category_select.dart`, `lib/uikit/app_operation_list_tile.dart`,
  `lib/uikit/app_asset_list_tile.dart`, `lib/uikit/app_select.dart`,
  `lib/uikit/uikit.dart`, `lib/app/router.dart`, `lib/main.dart`,
  `lib/core/di/register_core_services.dart`, `lib/l10n/app_ru.arb`,
  `DESIGN.md`, `lib/uikit/design/{README,finance,inputs,primitives}.md`.
  Test: `test/core/database/app_database_test.dart`,
  `test/core/database/migration_v6_v7_test.dart`,
  `test/core/features/assets/data/subgroup_repository_test.dart`,
  `test/core/features/categories/data/category_repository_test.dart`,
  `test/core/features/categories/ui/categories_screen_test.dart`,
  `test/core/features/references/ui/subgroups_screen_test.dart`,
  `test/core/features/assets/ui/{account_screens,investment_screens}_test.dart`,
  `test/core/features/analytics/ui/category_totals_section_test.dart`,
  `test/core/features/transactions/ui/transactions_view_model_test.dart`,
  `test/uikit/{primitives,finance}_test.dart`.
- **DoD:** общий DoD; миграция v7→v8 сохраняет данные и добавляет nullable
  `Subgroups.colorKey`; цвет выбирается при создании и редактировании
  категории/банка/брокера, дефолт — текущий цвет; пользовательский hex-цвет
  сохраняется/читается и окрашивает иконку сущности в списках, формах,
  операциях, карточках активов и аналитике; legacy allowlist-ключи и
  нейтральный fallback работают; пункт редактирования названия переименован в
  редактирование с цветом; l10n/Drift сгенерированы; тесты зелёные.

### 26.2 Размеры кнопок, селектов, табов и контролов: 32 → 36 — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Увеличить размеры кнопок, селектов, табов и тд с
  32 до 36».
- **Диагноз:** базовые размеры контролов зашиты в `AppSpacing.controlHeight =
  32` и `AppSpacing.compactButtonHeight = 32`; от них зависят визуальные высоты
  `AppButton`, полей/селектов (`AppSelectField`, `AppSelectControl`,
  `AppMultiSelect`, `AppSearchField`, `AppTextField`), табов/сегментов
  (`AppSegmentedControl`), фильтров (`AppFilterField`, `AppFilterBar`,
  `AppFilterChip`), `AppPeriodField`, `AppDatePickerField` и др.; часть
  контролов имеет собственные фиксированные 32.
- **Суть:** поднять `AppSpacing.controlHeight` и
  `AppSpacing.compactButtonHeight` до 36dp и проверить все места с зашитым 32dp
  для контролов (включая `AppBottomSheet` только если это высота контрола, а не
  ширина ручки/индикатора), чтобы кнопки, селекты, табы, поля, фильтры,
  мультиселекты и дата/период-поля были визуально 36dp; hit-зона
  `minTouchTarget` 48dp сохраняется. Убедиться, что нет обрезки текстов
  (регрессия 25.2) и переполнений на 360dp с `AdaptiveScaling`/textScale 1.3.
  Обновить документацию размеров (`DESIGN.md`, `lib/uikit/design/*.md`) и
  тесты, фиксирующие 32dp.
- **Files:** Modify: `lib/app/theme/app_spacing.dart` (`controlHeight` и
  `compactButtonHeight` → 36dp; uikit-контролы наследуют через токены),
  `DESIGN.md`, `lib/uikit/design/foundations.md`, `lib/uikit/design/inputs.md`.
  Test: `test/uikit/primitives_test.dart`, `test/uikit/inputs_test.dart`,
  `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/transactions/ui/transactions_journal_test.dart`.
- **DoD:** общий DoD; все перечисленные контролы имеют визуальную высоту 36dp,
  хит-зона не меньше 48dp; тексты не обрезаются; layout-тесты и доки обновлены;
  тесты зелёные.

### 26.3 Иконка аналитики в нижнем баре навигации — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Добавить иконку аналитики в бар навигации».
- **Диагноз:** аналитика доступна только внутри ветки «Ещё»
  (`/more/analytics`, `name: 'analytics'` в `router.dart`), а в
  `ShellScreen._destinations`/`AppNavigationBar` 5 пунктов (Главная, Операции,
  Активы, Цели, Ещё); в `app_ru.arb` нет ключа `navAnalytics`.
- **Суть:** вынести маршрут `analytics` (и его дочерние `analytics/details`) в
  отдельную `StatefulShellBranch` shell-навигации, добавить пункт «Аналитика»
  в `_destinations` (иконка графика, напр. `LucideIcons.chartNoAxesCombined` /
  `chartLine`), ключ `navAnalytics` в `app_ru.arb`, обновить `AppRoutes`
  (`analytics` путь остаётся, переходы/крошки/ссылки на аналитику — на
  корневой путь ветки), порядок 6 пунктов в баре (Главная, Операции, Активы,
  Аналитика, Цели, Ещё) и `AppNavigationBar` (spaceEvenly, тултипы, Semantics,
  активная ветка, 6 пунктов на узкой ширине без переполнения). Проверить
  сохранение истории/возврат с деталей аналитики и deep-link.
- **Files:** Modify: `lib/app/router.dart`, `lib/core/features/settings/ui/more_screen.dart`,
  `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `lib/core/features/analytics/ui/cashflow_details_screen.dart`,
  `lib/uikit/app_navigation_bar.dart`, `lib/l10n/app_ru.arb`,
  `DESIGN.md`, `lib/uikit/design/primitives.md`
  (`AppRoutes.analytics`/`analyticsDetails` сохранены).
  Test: `test/app_test.dart`, `test/app/shell_screen_test.dart`,
  `test/core/features/settings/ui/settings_screens_test.dart`.
- **DoD:** общий DoD; в нижнем баре 6 пунктов с «Аналитика», тап открывает
  аналитику, активное состояние/тултип/Semantics корректны, детали аналитики
  открываются внутри ветки, «Ещё» и остальные пункты не сломаны; l10n
  сгенерирован; тесты зелёные.

### 26.4 Экран аналитики: детализация вниз, итоги под график, единый фильтр — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Экран аналитика. Детализацию перенести в самый низ.
  Итоги по категориям под график денежный поток. Убрать у итогов фильтр —
  доходы и расходы. И привязать к фильтру все/доходы/расходы денежного
  потока».
- **Диагноз:** в `AnalyticsScreen` порядок: net worth график →
  `_cashflowFilters` → `CashflowChartSection` → `AppListTile` «Детализация» →
  `CategoryTotalsSection`; `CategoryTotalsSection` имеет собственные табы
  (`AppSegmentedControl<CashflowKind>`, `selectedKind`/`onKindChanged`) и
  скрывает их при заданном `cashflowKind`, а `AnalyticsScreen._categoryKind`
  хранит отдельное состояние. Из-за этого итоги не следуют фильтру денежного
  потока и расположены ниже детализации.
- **Суть:** переставить блоки: график net worth → фильтры денежного потока →
  график денежного потока → `CategoryTotalsSection` (сразу под графиком) →
  «Детализация» последним блоком в самом низу. Убрать из
  `CategoryTotalsSection` собственный фильтр/табы и параметры
  `selectedKind`/`onKindChanged`; итоги привязать к выбранному
  `cashflowKind` (фильтр «Все операции/Доходы/Расходы»): при «Доходы» —
  только доходы, при «Расходы» — только расходы, при «Все операции» —
  показывать оба типа (доходы и расходы раздельными группами с подписями /
  единым списком с сохранением kind-идентичности, без внутреннего
  переключателя). Удалить/актуализировать ставшее неиспользуемым состояние
  `_categoryKind` и l10n-ключи, обновить запросы/VM при необходимости
  (`categoryTotals`, `cashflowByCategory`, `cashflowKind`). Проверить,
  что «Детализация» открывает экран детализации с тем же фильтром и находится
  в самом низу прокрутки.
- **Files:** Modify: `lib/core/features/analytics/ui/analytics_screen.dart`,
  `lib/core/features/analytics/ui/category_totals_section.dart`.
  Test: `test/core/features/analytics/ui/analytics_screen_test.dart`,
  `test/core/features/analytics/ui/category_totals_section_test.dart`.
- **DoD:** общий DoD; порядок блоков на экране аналитики соответствует
  требованию (итоги под графиком денежного потока, детализация в самом низу);
  у итогов нет собственного фильтра, они следуют фильтру денежного потока для
  всех трёх значений; тесты обновлены и зелёные; l10n сгенерирован.

### 26.5 Scroll-aware шапка: зарезервированное место скроллится вместе с контентом — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Пустое пространство на месте фильтров, при скрытии
  фильтров пространство остается фиксированным наверху, а не пропадает»;
  уточнение владельца: проверить похожие реализации — при скролле, когда бары
  перестают быть видимыми, они скрываются, но их место резервируется; при
  скролле вверх они появляются в фиксированной позиции как сейчас, а пустое
  место должно скроллиться вместе с остальным контентом (скрытая шапка не
  оставляет фиксированную пустую полосу над списком).
- **Диагноз:** `AppScrollAwareHeader` держит элемент в `Column` над
  `Expanded`-скроллом (`AppScrollAwareSection` = `Column([header,
  Expanded(child)])`) и сохраняет высоту в layout (`ClipRect` +
  `FractionalTranslation`), поэтому при скрытии на месте шапки остаётся
  фиксированная пустая полоса, а не прокручиваемое пространство.
- **Суть:** переработать `AppScrollAwareHeader`/`AppScrollAwareSection`/
  `AppScrollAwareArea` так, чтобы шапка была overlay-слоем поверх скролла
  (`Stack`): зарезервированное место высотой шапки добавляется внутрь
  прокручиваемого контента (верхний отступ/sliver) и уезжает вверх при
  скролле; сама шапка при видимости фиксирована сверху как сейчас, при скролле
  вниз скрывается (сдвиг/прозрачность, без hit-test и семантики), при скролле
  вверх возвращается в фиксированную позицию; высота вьюпорта/scroll offset не
  должны скакать, `forceVisible`/`disableAnimations` и API для всех ~14
  экранов сохраняются (потребители не переписываются, либо минимальная
  адаптация). Проверить экраны с `AppScrollAwareSection`/`AppScrollAwareArea`
  (analytics, transactions, cashflow, categories, subgroups, assets,
  currencies, exchange_rate_history и др.). Обновить
  `lib/uikit/design/primitives.md`.
- **Files:** Modify: `lib/uikit/app_scroll_aware_header.dart`,
  `lib/uikit/app_list_view.dart`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/currencies/ui/exchange_rate_history_screen.dart`,
  `lib/core/features/currencies/ui/currencies_screen.dart`,
  `lib/core/features/recurring/ui/recurring_rules_screen.dart`,
  `lib/core/features/assets/ui/assets_screen.dart`,
  `lib/core/features/categories/ui/categories_screen.dart`,
  `lib/core/features/references/ui/subgroups_screen.dart`,
  `lib/uikit/design/primitives.md`, `lib/uikit/design/patterns.md`.
  Test: `test/uikit/scroll_aware_header_test.dart`.
- **DoD:** общий DoD; при скрытии шапки место не остаётся фиксированным —
  прокручиваемое пространство уходит вместе с контентом; при скролле вверх
  шапка появляется в фиксированной позиции; высота контента/scroll offset
  стабильны, шапка не ловит тапы и исключена из семантики в скрытом состоянии;
  тесты зелёные.

### 26.6 Скрытие сумм: позиционирование звёздочек/точек как исходной суммы — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Звёздочки скрытия сумм не позиционируются как
  оригинальные суммы — добавить позиционирование — лево — право».
- **Диагноз:** `AppAmountBlur`/`_DotsMask` учитывает `textAlign` исходной
  суммы (center/right-end/start), но `_FallbackDotsMask` жёстко выровнен по
  `AlignmentDirectional.centerStart`; `AppMoneyText` принимает `textAlign`, но
  часть денежных виджетов/экранов не пробрасывает выравнивание (по умолчанию
  `start`), а маска/fallback не поддерживают все варианты left/right/center/end
  и RTL-направление.
- **Суть:** научить `_DotsMask`/`_FallbackDotsMask` (и `AppAmountBlur`) точно
  повторять выравнивание оригинала: `TextAlign.start/end/left/right/center`
  (с учётом `Directionality`), позиционирование группы звёздочек/точек
  left/right/center относительно той же ширины/строки, что и сумма, без
  смещения при скрытии/показе; убедиться, что `AppMoneyText` и все места
  показа сумм (списки/карточки и трейлинг, где сумма выровнена справа/по
  центру) пробрасывают `textAlign`, и что маска получает его через
  `AppMoneyVisibility`/`AppMoneyText`; суммы, выровненные по start
  (`DashboardTaxEstimate`, `DashboardLockedAssets`), не требовали правок.
  Обновить `primitives.md`.
- **Files:** Modify: `lib/uikit/app_amount_blur.dart`, `lib/uikit/app_money_text.dart`,
  `lib/uikit/app_asset_list_tile.dart`, `lib/uikit/app_operation_list_tile.dart`,
  `lib/core/features/analytics/ui/category_totals_section.dart`,
  `lib/core/features/analytics/ui/net_worth_chart_section.dart`,
  `lib/core/features/dashboard/ui/dashboard_net_worth.dart`,
  `lib/core/features/dashboard/ui/dashboard_recent_operations.dart`,
  `lib/core/features/goals/ui/goals_screen.dart`,
  `lib/core/features/notifications/ui/notifications_screen.dart`,
  `lib/core/features/recurring/ui/recurring_rules_screen.dart`,
  `lib/core/features/recurring/ui/recurring_rules_section.dart`,
  `lib/uikit/design/finance.md`, `lib/uikit/design/primitives.md`.
  Test: `test/uikit/app_money_visibility_test.dart`.
- **DoD:** общий DoD; при скрытии сумм звёздочки/точки позиционируются
  так же, как оригинальная сумма (слева/справа/по центру, с учётом RTL),
  переключение скрытия не меняет занимаемую область/выравнивание; тесты
  зелёные.

### 26.7 Налог на вклады: необлагаемый лимит по ключевой ставке ЦБ, загрузка и редактирование ставок — [x] 2026-12-24

- **Источник:** `TASKS.md` (подробная памятка): налог на вклады считается не с
  суммы вклада, а только с процентного дохода и только с части, превышающей
  необлагаемый лимит = 1 000 000 ₽ × максимальная ключевая ставка ЦБ РФ из
  действовавших на 1-е число каждого месяца календарного года (для дохода
  2025 года — 21% → 210 000 ₽, для 2026 — 16% → 160 000 ₽). «На главной
  неправильно считается налог. Надо получить ставку ЦБ для расчета налога.
  Проанализируй как это сделать. Добавить вывод ставки в тултип описания
  предполагаемого налога. На экран настройки добавить функционал вывода
  загруженных ставок ЦБ с возможностью его редактирования при ошибке
  загрузки. Реализовать по аналогии с загрузкой курсов валют. Там уже
  загружаются курсы с сайта Банка России, получить и ставку. Отработать
  ситуацию, что не нужно грузить ставку при каждом заходе в приложение, только
  если нет информации для расчета (ранее не была загружена ставка для текущего
  месяца)». Уточнено владельцем: ставка налога задаётся пользователем вручную
  (прогрессивная шкала 13/15% и нерезиденты 15% не моделируются), расчёт
  только для налоговых резидентов РФ. Исключения (вклады со ставкой ≤1%,
  эскроу, иностранные банки без вычета лимита) в текущей модели активов не
  выделяются — зафиксировать ограничение в описании/доке, не обещать расчёт
  этих исключений.
- **Диагноз:** `TaxEstimate.calculate` считает `round(base × ratePercent / 100)`
  без необлагаемого лимита и ставки ЦБ; `DashboardTaxEstimate` показывает
  базу, ручную ставку `taxRatePercent` (13%, `SettingsRepository`/`SettingsDao`)
  и налог, а инфо-диалог `dashboardTaxInfoBody` описывает старую формулу.
  `DashboardViewModel._reloadTax` берёт сумму процентов по системной категории
  вкладов за год (1 янв — сегодня). Клиент ЦБ
  (`CbrExchangeRateClient` — `XML_daily.asp`) и `RateRefreshService` работают
  только с курсами валют; ключевая ставка отдаётся SOAP
  `DailyInfo.asmx` (`SOAPAction: "http://web.cbr.ru/KeyRate"`, тело
  `<KeyRate xmlns="http://web.cbr.ru/"><fromDate>…</fromDate><ToDate>…</ToDate></KeyRate>`,
  ответ `<KR><DT>DD.MM.YYYY</DT><Rate>…</Rate></KR>`), парсера/таблицы/DAO
  ставок ЦБ и экрана истории ставок в настройках нет.
- **Суть:**
  1. **БД и загрузка ставок:** миграция схемы v8→v9 — таблица ключевых
     ставок ЦБ (дата `LocalDate`/text + ставка, уникальность по дате, как
     `exchange_rates`), DAO/репозиторий, клиент `CbrKeyRateClient` (SOAP
     KeyRate) + XML-парсер + refresh-сервис по аналогии с
     `RateRefreshService`/`CbrExchangeRateClient`/`CbrXmlParser`, DI в
     `register_core_services.dart`. Загружать ставки только если в БД нет
     ставки за текущий месяц (или данных, нужных для расчёта года) — не при
     каждом запуске/заходе; при наличии не ходить в сеть. Ошибки сети
     отрабатывать без падения (ставка недоступна → понятное состояние,
     ручное редактирование).
  2. **Расчёт налога:** `TaxEstimate.calculate` принимает базу (процентный
     доход за год), ручную ставку налога (`ratePercent`, 13% по умолчанию) и
     максимальную ключевую ставку ЦБ на 1-е числа месяцев календарного года
     (для расчётного года); `nonTaxableLimit = 1 000 000 ₽ × maxKeyRate / 100`
     (в minor units, BigInt/Decimal без потери точности),
     `taxable = max(0, base − limit)`, `tax = round(taxable × ratePercent /
     100)`. Если ставка ЦБ за нужный год/месяцы недоступна — не считать налог
     как 0/старую формулу, а показать состояние «нет ставки ЦБ»/ошибку и
     предложить загрузить/исправить ставку в настройках. Вычислять максимум
     ставок на 1-е число каждого месяца года (до текущего месяца/за год
     дохода) из БД; для 2025 (21%) → 210 000, 2026 (16%) → 160 000.
  3. **Главная/тултип:** `DashboardViewModel` слушает ставки ЦБ и ручную
     ставку, пересчитывает `TaxEstimate`; `DashboardTaxEstimate` и
     инфо-диалог показывают формулу с лимитом и **выводят загруженную
     ключевую ставку ЦБ** (максимальную ставку года / ставку на 1-е число,
     напр. «Ключевая ставка ЦБ: 16% (лимит 160 000 ₽)»), новую базу/лимит/
     налог; обновить l10n-ключи (`dashboardTaxInfoBody`, новые ключи для
     ставки/лимита/ошибки).
  4. **Настройки:** добавить в `SettingsScreen`/`SettingsViewModel` вывод
     загруженных ставок ЦБ (по аналогии с
     `ExchangeRateHistoryScreen`/`ExchangeRateHistoryViewModel` и
     `ManualRateDialog`): список дат и ставок, возможность ручного
     редактирования/добавления ставки при ошибке загрузки, сохранение в
     БД и пересчёт налога; оформить секцию/экран в стиле uikit, l10n.
  5. Зафиксировать в доке/описании, что расчёт для резидентов и без
     исключений (≤1%, эскроу, иностранные банки) из-за отсутствия этих
     признаков в модели; ставка налога — ручная (13% по умолчанию).
- **Files:** Create: `lib/core/database/tables/cbr_key_rates.dart`,
  `lib/core/database/daos/cbr_key_rates_dao.dart`,
  `lib/core/features/currencies/domain/cbr_key_rate.dart`,
  `lib/core/features/currencies/domain/cbr_key_rate_repository.dart`,
  `lib/core/features/currencies/data/cbr_key_rate_client.dart`,
  `lib/core/features/currencies/data/cbr_key_rate_repository_impl.dart`,
  `lib/core/features/currencies/logic/key_rate_refresh_service.dart`,
  `lib/core/features/settings/ui/key_rates_screen.dart`,
  `lib/core/features/settings/ui/key_rates_view_model.dart`,
  `drift_schemas/drift_schema_v9.json`,
  `test/core/database/migration_v8_v9_test.dart`,
  `test/core/features/currencies/data/cbr_key_rate_client_test.dart`,
  `test/core/features/currencies/logic/key_rate_refresh_service_test.dart`,
  `test/core/features/settings/ui/key_rates_screen_test.dart`,
  `test/fixtures/cbr_key_rate.xml`.
  Modify: `lib/core/database/app_database.dart`,
  `lib/core/features/dashboard/logic/tax_estimate.dart`,
  `lib/core/features/dashboard/ui/dashboard_tax_estimate.dart`,
  `lib/core/features/dashboard/ui/dashboard_view_model.dart`,
  `lib/core/features/settings/ui/settings_screen.dart`,
  `lib/core/di/register_core_services.dart`, `lib/app/app.dart`,
  `lib/app/router.dart`, `lib/app/routes.dart`, `lib/main.dart`,
  `lib/core/domain/common/result.dart`, `lib/l10n/app_ru.arb`,
  `docs/PROJECT.md`.
  Test: `test/app/test_app_locator.dart`,
  `test/core/database/app_database_test.dart`,
  `test/core/database/migration_v7_v8_test.dart`,
  `test/core/features/dashboard/logic/tax_estimate_test.dart`,
  `test/core/features/dashboard/ui/dashboard_tax_estimate_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`.
- **DoD:** общий DoD; налог = `round(max(0, процентный доход − 1 000 000 ×
  maxKeyRate / 100) × ручная ставка / 100)`, лимит и ставка ЦБ корректны для
  2025/2026; ставка ЦБ загружается только при отсутствии данных за текущий
  месяц, сохраняется в БД и редактируется в настройках при ошибке; ставка ЦБ
  и формула видны в тултипе/описании налога на Главной; миграция v9 и
  generated-файлы проверены; l10n обновлён; тесты зелёные; ограничения
  (резидент, ручная ставка, исключения) зафиксированы.

### 26.8 Главная: тултип заблокированных активов не должен срабатывать как ссылка — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Главная, блок заблокированные активы — клик по
  тултипу срабатывает как ссылка. Нужно исключить область тултипа из области
  ссылки».
- **Диагноз:** в `DashboardLockedAssets` ветка `embedded` (используется на
  `DashboardScreen`) оборачивает весь `Row` (включая `infoButton =
  AppIconButton(icon: LucideIcons.info, tooltip: …)`) в `AppInkWell(onTap:
  onTap)`, поэтому тап по info-кнопке/тултипу одновременно уводит на карточку
  активов (`AppRoutes.assets`).
- **Суть:** исключить область info-кнопки (и её тултипа) из области ссылки:
  разделить `Row` так, чтобы `AppInkWell(onTap: onTap)` оборачивал только
  текстовую/контентную часть (`Expanded` с заголовком/значением), а
  `infoButton` находился вне `AppInkWell` (при необходимости
  `GestureDetector`/`AbsorbPointer`/порядок слоёв, чтобы тап по кнопке
  открывал только диалог информации, а не переход). Аналогично проверить
  не-embedded вариант карточки. Добавить/обновить тест: тап по info открывает
  инфо-диалог и не вызывает `onTap`/не меняет маршрут; тап по остальной
  области вызывает `onTap`.
- **Files:** Modify: `lib/core/features/dashboard/ui/dashboard_locked_assets.dart`.
  Test: `test/core/features/dashboard/ui/dashboard_locked_assets_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`.
- **DoD:** общий DoD; клик по info/тултипу открывает только информацию и не
  переходит на карточку активов; клик по остальной части блока по-прежнему
  работает как ссылка; тесты зелёные.

### 26.9 Фильтр «Активы» в Операциях: попап не перекрывается навигационным баром — [x] 2026-12-24

- **Источник:** `TASKS.md`: «Блок операции, фильтр активы — по клику попап с
  выбором актива. Нижние кнопки перекрываются навигацией баром».
- **Диагноз:** `TransactionsScreen` открывает фильтр активов через
  `AppMultiSelect<int>` → `showAppAnchoredPopup`/`_AppMenuLayout` (в
  `lib/uikit/app_popup_menu.dart`), который рассчитывает размер/позицию
  оверлея без учёта плавающего `AppNavigationBar` и FAB; `_MultiSelectPanel`
  (`lib/uikit/app_select.dart`) — `Column` с `Flexible`-списком и футером
  кнопок, `minWidth: 220`, без нижнего inset/учёта
  `AppScaffold.bottomContentInsetOf(context)`. В итоге футер попапа уходит
  под навигационный бар и кнопки недоступны.
- **Суть:** в `showAppAnchoredPopup`/`_AppMenuLayout` и/или
  `_MultiSelectPanel`/`AppMultiSelect` учитывать нижний content inset
  scaffold'а (`AppScaffold.bottomContentInsetOf(context)` / высоту бара,
  `AppBottomInset`, FAB) при расчёте максимальной высоты/смещения попапа:
  панель должна целиком помещаться над навигационным баром либо
  ограничиваться по высоте с прокручиваемым списком, футер с кнопками —
  всегда выше бара и кликабелен; учесть `MediaQuery.viewPadding`/SafeArea,
  клавиатуру/малую высоту экрана, якорь у верхней/нижней части. Проверить
  другие использования `AppMultiSelect`/попапов в `AppFilterBar`, чтобы
  поведение было общим для uikit. Добавить регрессионный тест с
  `AppScaffold` и `AppNavigationBar`, открывающий фильтр активов в
  `TransactionsScreen` и проверяющий, что нижние кнопки попапа находятся выше
  бара и hit-testable.
- **Files:** Modify: `lib/uikit/app_popup_menu.dart`,
  `lib/uikit/design/inputs.md`.
  Test: `test/core/features/transactions/ui/transactions_journal_test.dart`.
- **DoD:** общий DoD; попап выбора активов и его нижние кнопки не
  перекрываются навигационным баром/FAB, список прокручивается в пределах
  доступной высоты, кнопки нажимаются; общий механизм применяется ко всем
  `AppMultiSelect`/anchored-popup; тесты зелёные.
