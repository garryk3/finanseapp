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

## Текущий этап — этап 23: Доработки по TASKS.md (компактность UI, фильтры, списки, уведомления)

Источник — 11 задач владельца в `TASKS.md` (2026-12-22). Нумерация продолжает
этап 22. Рекомендуемый порядок исполнения с учётом зависимостей:
23.2 → 23.5 → 23.3 → 23.1/23.4/23.9/23.10/23.6/23.8/23.7/23.11 (независимые
задачи можно вести параллельно в отдельных ветках). Завершённые этапы 1–22 —
`PLAN_ARCHIVE.md`.

### 23.1 Главная: разница доходов и расходов за 3 месяца — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Добавить на главный экран
  виджет разница доходов и расходов за последние 3 месяца. При положительном
  выводить иконку успеха и надпись насколько доходы превышает расходы. В
  отрицательным тоже, с текстом наснадо увеличивать доходы для выхода в 0.»
- **Приоритет/зависимости:** P1; независимая.
- **Диагноз:** на Главной есть только месячный `DashboardCashflow`
  (`cashflowSummary`/`cashflowPoints`/`cashflowRange = _monthRange`, подписка
  `cashflowRepository.watch(CashflowFilter(period: _monthRange))`, расчёт
  `AnalyticsQueries.cashflow`). Трёхмесячная разница не считается. Аналитика
  уже умеет диапазон `AnalyticsPeriod.threeMonths` (`analyticsRange`: с месяца
  двумя ранее по сегодня) и `CashflowFilter(period: DateRange)`; ошибка курса
  приходит как `DomainErrorCode.rateUnavailable`.
- **Суть:**
  1. В `DashboardViewModel` добавить реактивный расчёт разницы за три
     календарных месяца, включая текущий (диапазон — как
     `AnalyticsPeriod.threeMonths`), в базовой валюте: `income`, `expense`,
     `net = income − expense`; пересчёт при изменении операций, курсов и
     базовой валюты; отдельный сигнал ошибки/загрузки. Не считать при
     недоступном курсе (не показывать ложный ноль).
  2. Новый виджет `DashboardCashflowDifference` на контрактах `lib/uikit/`:
     `AppSection` + `AppCard`, сумма через `AppMoneyText` (маскировка,
     tabular figures, семантика), `AppIcon`, `AppText`. Положительная разница:
     иконка успеха + «Доходы превышают расходы на <сумма>». Отрицательная:
     иконка предупреждения + «Расходы превышают доходы на <сумма>» и строка
     «Надо увеличить доходы для выхода в 0». Ноль: нейтральное «Доходы равны
     расходам». При `rateUnavailable`/ошибке — inline-сообщение как у
     `DashboardCashflow`.
  3. Вставить блок в masonry Главной рядом с денежным потоком; сохранить
     порядок и адаптивность, высота блока не меняется при скрытых суммах
     (`AppMoneyVisibility`).
  4. Строки — в `lib/l10n/app_ru.arb`; тесты: расчёт/знак/валюта, три
     состояния виджета, скрытые суммы, семантика, 360×640 и шрифт 1.3.
- **Files:** Modify: `lib/core/features/dashboard/ui/dashboard_view_model.dart`,
  `dashboard_screen.dart`, `lib/core/features/analytics/logic/analytics_periods.dart`
  (общий helper диапазона при необходимости), `lib/l10n/app_ru.arb`.
  Create: `lib/core/features/dashboard/ui/dashboard_cashflow_difference.dart`.
  Test: `test/core/features/dashboard/ui/dashboard_cashflow_difference_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart` (и/или VM-тест).
- **DoD:** общий DoD; разница за 3 календарных месяца корректна в базовой
  валюте; положительная/отрицательная/нулевая ветки с требуемыми подписями;
  ошибка курса обработана; скрытые суммы не меняют высоту; нет overflow на
  360×640 и масштабе 1.3; `flutter test` зелёный.

### 23.2 Уменьшение шрифтов, межстрочных интервалов и отступов — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Слишком большие шрифты в
  приложении, особенно на главной, нужно уменьшить. В том числе в табах,
  селектах и тд. Цифры великоваты. Заголовки страниц и тд. Все размеры шрифтов
  надо уменьшить. Также соответственно пересмотреть отступы между блоками и
  высоту строк. На телефонах контента очень мало помещается на одном экране».
- **Приоритет/зависимости:** P0; выполнять первой — от неё зависят 23.5 и
  визуальные проверки 23.3/23.7/23.10.
- **Диагноз:** `AppTextTheme.fromShadcn` берёт дефолтный `Typography.geist()`
  без уменьшения: display 48/36/30, headline 30/24/24, title 20/16/14,
  body 16/14/12, labels 14/12/11; сырые shadcn-компоненты в `lib/uikit/`
  (табы-сегменты, селекты, кнопки, диалоги) читают ту же неуменьшенную шкалу из
  `ThemeData.typography`. `AppSectionHeader` — `top: lg(24), bottom: sm(12)`;
  `AppCard` padding по умолчанию 16; `AppListTile` minHeight 56, vertical 8;
  `AppOperationListTile` vertical 12; masonry/секции Главной — крупные
  вертикальные зазоры. На 360×800 помещается мало контента.
- **Суть:**
  1. Ввести компактную типографическую шкалу в одном месте
     (`lib/app/theme/app_text_theme.dart` + `AppShadcnTheme._base`): уменьшить
     `Typography` в `ThemeData` (чтобы сырые shadcn-контролы — табы, селекты,
     кнопки, поля — тоже стали меньше) и выводить `AppTextTheme` из неё.
     Ориентир: заголовки страниц/секций 30→24, 24→20; `titleLarge` 20→17;
     `titleMedium`/`bodyLarge` 16→14; `bodyMedium`/`titleSmall` 14→13;
     `bodySmall`/labels 12→11; display — на шаг ниже; минимальный размер
     текста 11sp, числа (headline/money) уменьшаются вместе с ролями. Убрать
     локальные `copyWith(fontSize: ...)` в пользу ролей.
  2. Задать явные `height` для ролей (title/body 1.25–1.35, labels 1.2),
     чтобы строки становились ниже пропорционально и не обрезались; сохранить
     масштабирование шрифта системы (до 1.3) и контраст WCAG AA.
  3. Пересмотреть вертикальные отступы и высоту строк: `AppSectionHeader`
     (`lg/sm` → `md/xs`), дефолтный padding `AppCard` (`md` → `sm` для
     плотных карточек), `AppListTile` (minHeight 56 → 48, vertical 8 → 4–6),
     `AppOperationListTile` (vertical 12 → 8), зазоры masonry/секций
     Главной, отступы между блоками форм; горизонтальный padding экрана 16
     не менять. Самостоятельные touch targets (`AppIconButton`, FAB, primary
     CTA) оставить ≥48dp; фильтры/поля — по 23.5.
  4. Обновить `DESIGN.md` §3–§4 (типографическая шкала и компактные отступы);
     обновить тесты, проверяющие размеры/типографику, и добавить проверки
     отсутствия overflow на 360×640 при шрифте 1.3 для Главной, Операций и
     Настроек.
- **Files:** Modify: `lib/app/theme/app_text_theme.dart`,
  `lib/app/theme/app_shadcn_theme.dart`, `lib/app/theme/app_spacing.dart`,
  `lib/uikit/app_section.dart`, `lib/uikit/app_card.dart`,
  `lib/uikit/app_list_tile.dart`, `lib/uikit/app_operation_list_tile.dart`,
  плотные виджеты Главной (`dashboard_*`), `DESIGN.md`.
  Фактически также: `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/uikit/app_select.dart`, `app_cashflow_chart/summary`, `app_chart_frame`,
  `app_line_chart`, `app_summary_card`, `app_form_section`, `app_masonry_grid`,
  `app_section`, `lib/uikit/design/foundations.md`.
  Test: `test/app/theme/shadcn_theme_test.dart`,
  `test/uikit/primitives_test.dart`, `test/uikit/layout_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/accessibility/app_accessibility_test.dart` + smoke-тесты
  основных экранов на 360×640/1.3.
- **DoD:** общий DoD; все роли текста, заголовки, табы, селекты, поля и
  числовые суммы визуально меньше; строки и вертикальные отступы уплотнены;
  на 360×800 Главная показывает больше контента; нет обрезки/overflow при
  масштабе 1.3; контраст сохранён; `DESIGN.md` актуален; тесты зелёные.

### 23.3 Операции: вид операции под табами, остальные фильтры сворачиваемые — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Экран операции. Фильтры
  занимают большую часть пространства страницы. Нужно перенести фильтр вид
  операций выше, под табы. Он будет единственным видимым. Остальные фильтры
  скрыть по умолчанию. То есть сделать кнопку , показать всё фильтры, которая
  будет раскрывать их.»
- **Приоритет/зависимости:** P1; после 23.2/23.5 (компактные контролы).
  Затрагивает обе вкладки-списка «Операций»: «Доходы и расходы» (`CashflowScreen`)
  и «Операции по активам» (`TransactionsScreen`).
- **Диагноз:** `TransactionsScreen`: под `OperationsTabs` уже есть
  `AppSegmentedControl<AssetTransactionKind?>` («вид операции»), но ниже
  всегда видны `AppMultiSelect` активов, `AppPeriodField`, `AppSearchField`.
  `CashflowScreen`: под табами всегда видны `AppSearchField`, селект вида
  (`AppSelect<CashflowKind?>`), `AppPeriodField`, `AppFilterField` («Все
  фильтры»); вид операции не поднят под табы. Оба экрана показывают все
  контролы сразу и съедают высоту списка.
- **Суть:**
  1. В обеих вкладках сразу под `OperationsTabs` показывать **только** фильтр
     «Вид операции» на всю ширину: в операциях по активам — существующий
     `AppSegmentedControl<AssetTransactionKind?>`; в доходах/расходах — тот же
     `AppSegmentedControl<CashflowKind?>` (Все/Доходы/Расходы) вместо селекта
     в панели фильтров. Убрать дубль контрола из панели.
  2. Добавить локальное состояние свёрнутости (по умолчанию `false`) и
     компактную кнопку-переключатель под фильтром вида: «Показать все фильтры»
     / «Скрыть фильтры» (текстовая `AppButton`/строка с шевроном, семантика
     `expanded`). Остальные фильтры (`активы`, `период`, `поиск`, `AppFilterField`
     и сброс) рендерить только в раскрытой панели; при свёрнутой панели
     активные дополнительные фильтры отражать счётчиком/индикатором на кнопке
     (например, «Показать все фильтры (2)»), чтобы результаты не выглядели
     немотивированно отфильтрованными.
  3. Сохранить логику `vm.filtersActive`, пустых состояний и сброса; состояние
     раскрытия — локальное для вкладки и не сбрасывает выбранные фильтры.
  4. Строки кнопки/счётчика — в `app_ru.arb`; обновить
     `transactions_journal_test.dart`, `cashflow_journal_test.dart`,
     `operations_tabs_test.dart`; новые тесты: по умолчанию виден только вид
     операции, раскрытие/сворачивание, индикатор активных фильтров, отсутствие
     overflow на 360×640/1.3, состояние фильтров при переключении вкладок.
- **Files:** Modify: `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/transactions/ui/transactions_view_model.dart`,
  `lib/core/features/cashflow/ui/cashflow_view_model.dart`,
  `lib/core/features/cashflow/ui/operations_tabs.dart`,
  `lib/uikit/design/inputs.md`, `lib/l10n/app_ru.arb`.
  Test: `test/core/features/transactions/ui/transactions_journal_test.dart`,
  `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/cashflow/ui/operations_tabs_test.dart` (+ layout-тест).
- **DoD:** общий DoD; на обеих вкладках «Операций» под табами сразу только
  сегмент «Вид операции»; остальные фильтры скрыты до нажатия «Показать все
  фильтры» и корректно раскрываются/сворачиваются; активные фильтры видны по
  индикатору; сброс/пустые состояния работают; тесты и анализ зелёные.

### 23.4 Ставка налога: редактирование только в Настройках — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Перенести ставку налога
  (изменение) с главной на экран настроек.»
- **Приоритет/зависимости:** P1; опирается на 22.19/22.80 (в Настройках поле
  и валидация уже есть).
- **Диагноз:** `SettingsScreen` (22.19) уже содержит секцию налога с
  `AppTextField` и `SettingsViewModel.commitTaxRate()` (сохранение на blur и
  Submit, 0..100, сохранение черновика). Дублирующее редактирование осталось
  на Главной: `DashboardTaxEstimate` — `StatefulWidget` с `_rateController`,
  `_onRateChanged`, `AppTextField` и `onRateChanged: vm.setTaxRatePercent`.
  `DashboardViewModel.taxRatePercent` загружается один раз/по подписке
  cashflow и не обновляется после смены ставки в Настройках (Главная живёт в
  `StatefulShellRoute.indexedStack`).
- **Суть:**
  1. Убрать редактирование из `DashboardTaxEstimate`: сделать блок
     read-only (оценка налога + инфо-диалог; ставку можно показать подписью
     «Ставка: N%» без поля ввода). Удалить `_rateController`, фокус,
     `didUpdateWidget`, `_rateInvalid`, `onRateChanged`; удалить
     `DashboardViewModel.setTaxRatePercent` и неиспользуемые ключи l10n
     Главной (проверить `dashboardTaxRateInvalid`/`dashboardTaxRateLabel`).
  2. Единственный редактор — `SettingsScreen`/`SettingsViewModel`; логика
     сохранения на blur/Submit и валидация 0–100 сохраняются.
  3. Добавить в `SettingsRepository` (domain), `SettingsRepositoryImpl` и
     `SettingsDao` поток `watchTaxRatePercent()` (через существующий
     `watchValue(taxRatePercentSettingKey)` с приведением к дефолту при
     отсутствии/мусоре); `DashboardViewModel` подписывается на него и
     пересчитывает `_reloadTax()` при изменении ставки (отписка в dispose).
     Обновить все фейки `SettingsRepository` в `test/`.
  4. Обновить `dashboard_tax_estimate_test.dart`, `dashboard_screen_test.dart`,
     тесты настроек/репозитория/DAO; добавить сценарий: смена ставки в
     Настройках → блок налога на Главной пересчитан с новой ставкой без
     перезапуска.
- **Files:** Modify: `lib/core/features/dashboard/ui/dashboard_tax_estimate.dart`,
  `dashboard_view_model.dart`, `dashboard_screen.dart`,
  `lib/core/features/settings/domain/settings_repository.dart`,
  `lib/core/features/settings/data/settings_repository_impl.dart`,
  `lib/core/database/daos/settings_dao.dart`, `lib/l10n/app_ru.arb`;
  фейки `SettingsRepository` в `test/**`.
  Test: `test/core/features/dashboard/ui/dashboard_tax_estimate_test.dart`,
  `dashboard_screen_test.dart`, `test/core/features/settings/**`,
  `test/core/database/**`.
- **DoD:** общий DoD; на Главной нет поля ввода/сохранения ставки, блок
  читает актуальную ставку и пересчитывается после изменения в Настройках;
  валидация и сохранение ставки работают в Настройках; неиспользуемые ключи
  l10n удалены; тесты зелёные.

### 23.5 Единая уменьшенная высота фильтров, полей и сегментов — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Уменьшить высоту всех
  фильтров (табы, селекты, инпуты)».
- **Приоритет/зависимости:** P0; после 23.2 (размеры шрифтов), до 23.3.
  Отменяет/корректирует решение 22.79 о 48dp для фильтров — осознанное
  решение владельца.
- **Диагноз (замеры/код):** после 22.79 все фильтры привязаны к
  `AppSpacing.minTouchTarget = 48`: `AppSegmentedControl` default
  `controlHeight = 48`, `AppTextField` single-line `minHeight: 48`,
  `AppSearchField` `SizedBox(height: 48)` + clear `IconButton` 48×48,
  `AppPeriodField` `minHeight: 48`, `AppSelect`/`AppMultiSelect` trigger
  `minHeight: 48`, `AppFilterField` `minHeight: 48`. После уменьшения шрифтов
  это даёт большой пустой запас по вертикали.
- **Суть:**
  1. Ввести единый токен высоты компактных контролов
     `AppSpacing.controlHeight = 40` (или изменить документированное значение
     `minTouchTarget` только для фильтров — но не ломать standalone-иконки);
     применить его к `AppSegmentedControl` (default height), `AppTextField`
     (однострочное), `AppSearchField` (высота поля и кнопки очистки внутри —
     не больше высоты поля, хит-зона по ширине сохраняется), `AppPeriodField`,
     `AppSelect`, `AppMultiSelect`, `AppFilterField`; подписи/трек/внутренние
     отступы пересчитать под новый шрифт, чтобы текст не обрезался.
  2. Сохранить ≥48dp для самостоятельных иконочных кнопок, FAB и primary CTA
     (`AppIconButton`, `AppButton`), а также доступную семантику/контраст;
     задокументировать исключение для компактных фильтров в `DESIGN.md` и
     комментарии `AppSpacing`.
  3. Обновить тесты, фиксирующие 48dp (`test/uikit/inputs_test.dart`,
     `transactions_journal_test.dart`, `cashflow_journal_test.dart`,
     `analytics_screen_test.dart` и др.), и добавить проверку единой высоты
     всех фильтров (табы, селект, мультиселект, поиск, период, фильтр) на
     экранах Операций, Аналитики, Активов; отсутствие клиппинга/overflow при
     масштабе шрифта 1.3 и ширине 320/360dp.
- **Files:** Modify: `lib/app/theme/app_spacing.dart`,
  `lib/uikit/app_segmented_control.dart`, `app_text_field.dart`,
  `app_search_field.dart`, `app_period_field.dart`, `app_select.dart`,
  `app_filter_field.dart`, `DESIGN.md`.
  Test: `test/uikit/inputs_test.dart`, `test/uikit/layout_test.dart`,
  `test/core/features/transactions/ui/transactions_journal_test.dart`,
  `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/analytics/ui/analytics_screen_test.dart`.
- **DoD:** общий DoD; все фильтры/инпуты/селекты/сегменты на фильтрах имеют
  единую уменьшенную высоту (40dp) в состоянии покоя; текст и иконки не
  обрезаются при 1.3; standalone touch targets ≥48dp сохранены; тесты и
  анализ зелёные.

### 23.6 Нижнее меню: пункты не смещаются при выборе на узких экранах — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «На узких экранах, пункты
  меню при выделении скачут. Пофиксить.»
- **Приоритет/зависимости:** P1; независимая.
- **Диагноз:** `AppNavigationBar` использует shadcn `NavigationBar` с
  `alignment: spaceEvenly`; дети — `NavigationItem` без `Expanded`, их ширина
  интринсивная (зависит от подписи и стиля). При `textScale > 1.15`
  переключается `labelType: NavigationLabelType.selected`: подпись есть
  только у выбранного пункта, поэтому при смене выбора меняются ширины
  пунктов и `spaceEvenly` перераспределяет пространство — пункты «скачут».
  Дополнительно `MediaQuery.withClampedTextScaling` по-разному ограничивает
  масштаб при ширине <340dp, а выбранный/невыбранный стиль может менять
  внутренние отступы.
- **Суть:**
  1. Зафиксировать геометрию: каждый из 5 пунктов получает равный слот
     (например, обернуть `NavigationItem` в `Expanded` внутри `Flex` shadcn
     `NavigationBar` или собрать равные слоты `Expanded` в фиксированной
     строке с сохранением поверхности/высоты shadcn), чтобы ширина и центр
     пункта не зависели от выбранного индекса.
  2. Убрать переключение `labelType` при выборе (`all` с зарезервированным
     местом под подпись через `keepMainAxisSize`/`keepCrossAxisSize` или
     фиксированную высоту подписи; при необходимости длинные подписи
     обрезать/масштабировать внутри слота, но одинаково для всех состояний).
     `style` и `selectedStyle` должны иметь одинаковые размеры/padding (различие
     только цвет/иконка), иконка и подпись не должны менять вертикальную
     позицию при выборе.
  3. Сохранить семантику выбранного пункта и читаемость на 320dp при
     масштабе шрифта 1.3; клампинг масштаба не должен зависеть от выбора.
  4. Тесты в `test/uikit/layout_test.dart`/`primitives_test.dart`/
     `test/app/shell_screen_test.dart`: на ширине 320 и 360dp при textScale
     1.3 зафиксировать `Rect` каждого пункта до и после выбора каждого
     destination — координаты/размеры совпадают; нет overflow/clipping;
     подписи читаемы; callback/семантика работают.
- **Files:** Modify: `lib/uikit/app_navigation_bar.dart`.
  Test: `test/uikit/layout_test.dart`, `test/app/shell_screen_test.dart`.
- **DoD:** общий DoD; при переключении любого пункта нижнего меню на узком
  экране (320/360dp, в т.ч. шрифт 1.3) геометрия всех пунктов не меняется;
  нет переполнений; тесты зелёные.

### 23.7 Списки: выделение фоновым цветом и разделители между элементами — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «У списков, добавить
  выделение фоновым цветом и разделители между элементами списка. Например
  список значений по датам.»
- **Приоритет/зависимости:** P1; независимая; согласовать оттенок с 23.2/23.3.
- **Диагноз:** `AppListTile` рисует фон только при hover/focus (нет
  выделения выбранного/нажатого состояния), `AppOperationListTile` через
  `AppInkWell` тоже без нажатого/выбранного фона — на touch-устройстве
  отклика почти нет. В журналах Операций (`transactions_screen.dart`,
  `cashflow_screen.dart`) после `AppDateHeader` операции идут без
  разделителей; в `NetWorthChartSection` («Значения по датам»,
  `analytics_screen`/`net_worth_chart_section.dart`) и
  `CashflowPeriodList` строки без фона и разделителей; в карточных группах
  «Ещё»/«Настройки» (`more_screen.dart`, `settings_screen.dart`) строки
  стоят вплотную без `AppDivider` (в аудите/деталях счёта разделители уже
  есть).
- **Суть:**
  1. Расширить `AppListTile` и `AppOperationListTile` (и лежащий под ними
     `AppInkWell`/`AppInkWell`-подобную подсветку): добавить параметр
     `selected` (семантика `selected`, фон `secondaryContainer`/тонированная
     поверхность с достаточным контрастом в light/dark) и состояние
     нажатия/фокуса с фоновой заливкой в форме строки; анимация короткая,
     размер строки не меняется.
  2. Списки «Значения по датам» (`NetWorthChartSection`) и
     `CashflowPeriodList` перевести на единый uikit-вид списка: каждая
     строка — с фоновым состоянием/выделением (в т.ч. выбранная/нажатая) и
     `AppDivider` между соседними элементами (последний без разделителя,
     отступы под контент); суммы — через `AppMoneyText`/скрытие сумм, чтобы
     23.8 не ломала высоту.
  3. Добавить разделители между элементами списков: в карточных группах
     «Ещё»/«Настройки»/деталей/справочников — `AppDivider` между строками
     (не после последней); в журналах Операций — между операциями внутри
     одной даты (дата-заголовок отделяет группы, после заголовка/перед новым
     заголовком разделитель не ставить).
  4. Выделение выбранного/активного элемента: применить в списочных экранах,
     где есть текущий элемент/выбор (например, выбранная группа/фильтр или
     активная строка), и обеспечивать нажатый фон на всех tap-строках; не
     ломать существующие hover/focus-тесты.
  5. Обновить `test/uikit/primitives_test.dart`, `finance_test.dart`,
     тесты `analytics`/`cashflow`/`transactions`/`more`: фон при нажатии и
     `selected`, наличие `AppDivider` между элементами и его отсутствие у
     края группы; semantics `selected`; контраст в двух темах.
- **Files:** Modify: `lib/uikit/app_ink_well.dart`, `app_list_tile.dart`,
  `app_operation_list_tile.dart`, `lib/core/features/analytics/ui/net_worth_chart_section.dart`,
  `lib/core/features/analytics/ui/cashflow_period_list.dart`,
  `lib/core/features/settings/ui/more_screen.dart` (`settings_screen.dart`
  не менялся: там один tile в карточке),
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart` и другие списочные
  экраны с `AppListTile` (точечно — аудит/детали уже с разделителями).
  Test: `test/uikit/primitives_test.dart`, `test/uikit/finance_test.dart`,
  `test/core/features/analytics/ui/**`,
  `test/core/features/transactions/ui/transactions_journal_test.dart`,
  `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/settings/ui/**`.
- **DoD:** общий DoD; у всех tap-строк списков есть фоновое выделение
  (нажатие/фокус/selected), между элементами списков — разделители без
  хвостовых у границ групп; «Значения по датам» и список периодов имеют
  выделение и разделители; семантика и контраст соблюдены; тесты зелёные.

### 23.8 Маска сумм точками: размер и высота как у скрываемого текста — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Заменители в виде точек,
  которые скрывают суммы не соответствуют размеру шрифта и строки тем
  элементам, что они скрывают. Соответственно при переключении функционала
  скрытия баланса блоки изменяют размер по высоте, а она не должна меняться.»
- **Приоритет/зависимости:** P1; независимая; после 23.7 удобно тестировать
  в списках.
- **Диагноз:** `AppAmountBlur` в режиме `dots` полностью подменяет `child`
  на `_Dots`: стиль берётся из `DefaultTextStyle.of(context).style`, размер
  умножается на 1.8, `letterSpacing: 2`, строка фиксированная `••••••`,
  `maxLines: 1`. У `AppMoneyText`/`AppText` и денежных частей составных
  текстов обычно передан явный `style` (headline/title и т.п.), который в
  `DefaultTextStyle` не попадает; меняются метрики строки/высота блока.
  В `blur`-режиме layout сохраняется. Затрагивает `AppMoneyText`,
  `AppGoalCard`, `DashboardSafetyCushion`, `DashboardTaxEstimate` и др.
- **Суть:**
  1. В `AppAmountBlur` сохранять исходный layout скрываемого `child`:
     оставлять его невидимым держателем размера (`Visibility`/`Opacity(0)` с
     `maintainSize`/исключением из семантики) либо передавать вычисленный
     `TextStyle`/метрики и рисовать точки в том же боксе (Stack/Align внутри
     размеров child); при скрытии высота, ширина и переносы строк неизменны.
  2. Точки подбирать по фактическому стилю скрываемого текста (fontSize,
     height, fontWeight/letterSpacing), а не по `DefaultTextStyle` ×1.8:
     передавать стиль из `AppMoneyText`/`AppText` явно или резолвить
     эффективный стиль; ширина маски — по доступной ширине бокса (FittedBox/
     clip при необходимости), количество/размер точек визуально соответствуют
     строке; сохранить детерминированность (не раскрывать сумму длиной).
  3. Проверить все использования: `AppMoneyText`, `AppAmountBlur` в
     `AppGoalCard`, `DashboardSafetyCushion`, `DashboardTaxEstimate`,
     `DashboardCashflow` (там `blur` для графика не трогать); для составных
     строк с явным `TextStyle` передать стиль.
  4. Тесты: сравнить `getSize`/`Rect` виджета и блока-родителя в состояниях
     `hidden: false/true` для `AppText`/`AppMoneyText`/`AppGoalCard`/
     `DashboardSafetyCushion`/`DashboardTaxEstimate` при разных ролях и
     масштабе 1.3 — размеры и высота совпадают; размер точек соответствует
     fontSize; семантика скрытой суммы исключена; нет overflow.
- **Files:** Modify: `lib/uikit/app_amount_blur.dart`,
  `lib/uikit/app_money_text.dart`, `lib/uikit/app_goal_card.dart`,
  `lib/core/features/dashboard/ui/dashboard_safety_cushion.dart`,
  `dashboard_tax_estimate.dart`, при необходимости `app_text.dart`.
  Test: `test/uikit/app_money_visibility_test.dart`,
  `test/core/features/dashboard/ui/dashboard_safety_cushion_test.dart`,
  `dashboard_tax_estimate_test.dart`, `test/core/features/goals/ui/**`.
- **DoD:** общий DoD; при переключении скрытия сумм ни один блок не меняет
  высоту/геометрию; точки соответствуют шрифту и строке скрытой суммы;
  семантика и маскировка сохранены; тесты зелёные.

### 23.9 Аналитика: табы всегда выше полей фильтров — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Экран аналитика, табы
  ниже элемента формы поиска. Табы должны быть всегда выше.»
- **Приоритет/зависимости:** P1; независимая; после 23.5 проверить высоты.
- **Диагноз:** в `AnalyticsScreen._filters` сначала идёт `AppPeriodField`,
  затем `AppSegmentedControl<AssetKind?>` (табы вида активов) — табы ниже
  поля формы. В `_cashflowFilters` сегмент вида денежного потока уже выше
  `AppCategorySelect`; в `AssetComparisonScreen` `AppPeriodField` стоит выше
  `AppSegmentedControl<AssetComparisonMode>` — тот же дефект порядка.
  `CashflowDetailsScreen` содержит только поле периода (табов нет).
- **Суть:**
  1. В `AnalyticsScreen._filters` поднять `AppSegmentedControl<AssetKind?>`
     (табы вида активов) выше `AppPeriodField`; сохранить порядок «сначала
     табы/сегменты, затем поля/селекты/поиск».
  2. Провести аудит всех экранов аналитики: `asset_comparison_screen.dart` —
     `AppSegmentedControl<AssetComparisonMode>` выше `AppPeriodField`;
     `_cashflowFilters` — подтвердить/сохранить сегмент вида выше селекта
     категории; `CategoryTotalsSection` — табы внутри секции не должны
     оказываться под полями (если у секции есть поля — соблюсти правило).
  3. Обновить тесты `analytics_screen_test.dart`,
     `asset_comparison`-тесты (добавить проверку вертикальных координат:
     `top` сегмент-контрола меньше `top` поля периода/селекта), проверить
     отсутствие overflow на 360dp/1.3.
- **Files:** Modify: `lib/core/features/analytics/ui/analytics_screen.dart`,
  `lib/core/features/analytics/ui/asset_comparison_screen.dart`.
  Test: `test/core/features/analytics/ui/analytics_screen_test.dart`,
  `test/core/features/analytics/ui/asset_comparison_view_model_test.dart`
  (или новый widget-тест сравнения), `test/core/features/analytics/ui/**`.
- **DoD:** общий DoD; на экране «Аналитика» и «Сравнение активов» все
  табы/сегмент-контролы расположены выше полей периода/селектов/поиска;
  поведение фильтров и deep-link сохранены; тесты зелёные.

### 23.10 Заголовки экранов: центр экрана при кнопке «назад» и действиях — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Заголовки экранов не
  выровнены по центру. Стрелка назад смещает позицию заголовка и он выглядит
  не по центру.»
- **Приоритет/зависимости:** P1; независимая; после 23.2 проверить шрифты.
- **Диагноз:** `AppTopAppBar` для корневых страниц без leading использует
  3 равных `Expanded`-слота (левый пустой, центр — заголовок, правый —
  actions), поэтому заголовок по центру. Для пуш-страниц с `resolvedLeading`
  (стрелка «назад») и `large` используется
  `Row(leading, gap, Expanded(title), ...actions)` — заголовок центрируется
  только в остатке ширины и смещается вправо на ширину стрелки; при наличии
  actions — ещё и влево. `large`-вариант (`AppBar(height: 128)` + `Align
  bottomLeft`) также выравнивает заголовок по левому краю.
- **Суть:**
  1. Переписать раскладку строки заголовка `AppTopAppBar`: заголовок
     центрируется относительно **полной ширины экрана** для всех вариантов
     (root, pushed с leading, с actions, large), а leading и actions
     располагаются поверх/по краям в своих слотах. Вариант: `Stack` с
     `Align(center)` заголовком в `Padding` с симметричным резервом
     `max(ширина leading/actions, 48dp) + gap`, leading — слева, actions —
     справа; либо `CustomMultiChildLayout`/равные симметричные слоты с
     вычислением максимальной боковой ширины. Длинный заголовок — `maxLines:
     2`, ellipsis, не заходит под стрелку/действия.
  2. Сохранить хлебные крошки над строкой (22.42/22.14), кнопку «назад»,
     тултип/семантику, `large`-высоту и поведение без Navigator; при
     `actions` переменной ширины резерв симметричен (заголовок не уезжает).
  3. Тесты геометрии в `test/uikit/layout_test.dart` (или отдельный
     `app_top_app_bar_test.dart`): центр заголовка совпадает с центром
     экрана (допуск 1dp) для pushed-страницы с одной стрелкой, с 0/1/2
     actions, с длинным заголовком, для root и `large`; заголовок не
     пересекается с leading/actions; хлебные крошки не сломаны.
- **Files:** Modify: `lib/uikit/app_top_app_bar.dart` (при необходимости
  `lib/uikit/app_scaffold.dart`).
  Test: `test/uikit/layout_test.dart`, `test/uikit/accessibility_test.dart`,
  `test/app/router_test.dart`/экранные тесты.
- **DoD:** общий DoD; на всех экранах (включая пуш-страницы со стрелкой
  «назад» и действиями) заголовок визуально и геометрически по центру
  экрана; нет наложений/overflow на 320/360dp и шрифте 1.3; тесты зелёные.

### 23.11 Уведомления: колокольчик на Главной и лента событий — [x] (2026-12-22)

- **Источник:** владелец 2026-12-22 (`TASKS.md`): «Добавить функционал
  уведомлений, в виде иконки колокольчика на главной. Туда должны попадать
  события: просрочены счета — то есть счет закончился по сроку, также : все
  автооперации по счетам, типа получение процентов, то есть то, что
  пользователь не сам инициировал. Проанализировать, что еще можно добавить.»
- **Приоритет/зависимости:** P1, крупнейшая; независимая от 23.1–23.10, но
  для списка уведомлений использовать выделение/разделители из 23.7 и маску
  сумм из 23.8.
- **Диагноз:** домена/таблицы/экрана уведомлений нет (grep `notification` —
  пусто). Есть: `RecurringGenerator` (стратегии `fixed` и
  `depositInterest`: капитализация процентов, `depositInterestComment`,
  автоправила вкладов), `RecurringCatchupService.catchUp()` (запускается в
  `main.dart`/`app.dart`/router; `RecurringGenerationReport` содержит только
  счётчики `generated`/`pending` и причины `RecurringPendingReason`),
  `LinkedCashflowWriter` ставит `recurringRuleId` в cashflow и создаёт
  связанную транзакцию; `AccountAsset.endDate` и готовый расчёт просроченных
  счетов на Главной (`DashboardOverdueAccounts`), настройки в
  `app_settings`, Drift `schemaVersion = 6` (таблицы `notifications` нет).
  `SettingsDao.watchValue` — образец потока настройки; схема и backup
  завязаны на `appDatabaseSchemaVersion`.
- **Суть:**
  1. **Домен и хранение.** `AppNotification` (id, тип события, `createdAt`,
     `occurredOn`, `readAt`, `dedupeKey`, payload со ссылками id/суммой/датой
     без локализованных строк) + `NotificationRepository`
     (`watchAll`, `watchUnreadCount`, `markRead`, `markAllRead`,
     `upsert`/`addIfAbsent` по `dedupeKey`) + Drift-таблица
     `notifications` с уникальным `dedupeKey`, DAO и миграцией схемы
     `v6 → v7` (`appDatabaseSchemaVersion = 7`, `onUpgrade` создаёт
     таблицу/индексы; обновить `app_database.g.dart`, schema dump
     `drift_schemas/drift_schema_v7.json`, при необходимости
     `test/generated_migrations`, тесты БД/backup/восстановления v6).
     Тексты уведомлений не хранить в БД — формировать в UI/презентации через
     `app_ru.arb` по типу и payload.
  2. **События (ядро).**
     - **Просроченные счета:** счета с истёкшим `endDate` (срок закончился,
       не архивные) — событие с именем счёта и датой окончания; ссылка на
       детали счёта; дедупликация по счёту (одно событие на счёт).
     - **Автооперации:** все операции, созданные генератором, а не
       пользователем: капитализация/начисление процентов по вкладам
       (`RecurringStrategy.depositInterest`) и плановые списания/пополнения
       фиксированных правил. Расширить `RecurringGenerationReport` (или
       результат генератора) списком созданных автоопераций (ruleId,
       cashflow/transaction id, дата, стратегия, сумма/валюта); после
       `RecurringCatchupService.catchUp()` создавать событие на каждую
       запись с дедупликацией по id операции/правилу+дате; ссылка — на
       операцию/правило. Ручные операции через формы уведомлений не дают.
     - **Ошибки/задержки автогенерации:** `report.pending`
       (`categoryUnavailable`, `rateUnavailable`/`validation`) — событие
       «автооперация не создана» с причиной и ссылкой на правило/курсы;
       дедупликация по правилу+дате+причине.
     - **Счёт скоро закончится:** предупреждение за N дней до `endDate`
       (например, 7/3 дня), чтобы не ждать просрочки; дедупликация по
       счёту+дате окончания.
     - **Прочие кандидаты (каталог для анализа, внедрить выборочно):**
       цель достигнута (progress ≥ 100%) / дедлайн цели; налог за год
       посчитан (начало года/после закрытия периода); напоминание о backup
       (давно нет резервной копии); подушка безопасности ниже цели; устаревшие
       или отсутствующие курсы валют (не дублировать баннер Главной);
       ежемесячный дайджест. В первой версии реализации: просроченные
       счета, автооперации, pending-ошибки, счёт скоро закончится и цель
       достигнута (без спама при повторных sync); остальные кандидаты
       (налог за год, backup-напоминание, подушка ниже цели, устаревшие курсы,
       дайджест, дедлайн цели) — отложены на следующие этапы.
  3. **Синхронизация событий.** `NotificationSyncService.sync()` —
     идемпотентный запуск: вызывается из `RecurringCatchupService.catchUp()`
     (старт/возврат приложения, смена курсов, команды регулярных платежей и
     сохранение счёта), генерирует недостающие события по запросам БД и
     отчёту генератора; не создаёт дублей; не плодит события для
     удалённых/архивных сущностей. Зарегистрировать в DI.
  4. **UI.**
     - На Главной в `AppTopAppBar.actions` — `AppIconButton` с
       `LucideIcons.bell` и бейджем непрочитанных (число/9+, скрыт при 0;
       семантика «Уведомления, N непрочитанных»); тап — `context.push(
       AppRoutes.notifications)`. Бейдж реактивен к `watchUnreadCount`.
     - Маршрут `AppRoutes.notifications = '/notifications'` в
       `routes.dart`/`router.dart` (push, не root-таб), экран
       `NotificationsScreen`/`NotificationsViewModel`: `AppScaffold` с
       заголовком «Уведомления», действие «Прочитать все», loading/empty/
       error состояния, список через uikit (фон непрочитанных/выбранных,
       разделители 23.7; дата/тип/иконка, сумма через `AppMoneyText` с
       учётом скрытых сумм), тап помечает прочитанным и ведёт по payload
       (счёт/операция/правило/цель), непрочитанные визуально выделены,
       прочитанные — приглушены; пустое состояние «Уведомлений нет».
     - **Очистка после просмотра (требование владельца):** при открытии
       экрана непрочитанные отмечаются прочитанными (`markAllRead`), при
       уходе с экрана лента очищается (`clearAll`), чтобы уведомления не
       накапливались и бейдж сбрасывался после просмотра.
     - Все строки — в `app_ru.arb`; значки — Lucide через `AppIcon`.
  5. **Тесты:** миграция v6→v7 + сохранность данных; репозиторий
     (dedupe/идемпотентность, markRead/markAllRead, watchUnreadCount);
     сервис (просрочка, auto interest/fixed, pending, скоро срок, цель —
     без дублей при повторном sync); генератор/`RecurringCatchupService`
     (отчёт с автооперациями); UI колокольчика/бейджа/навигации/экрана,
     пустое состояние, a11y/контраст/320–360dp/1.3; DI/router/backup.
- **Files:** Create: `lib/core/database/tables/notifications.dart`,
  `lib/core/database/daos/notifications_dao.dart`,
  `lib/core/features/notifications/domain/notification.dart`,
  `notification_repository.dart`,
  `lib/core/features/notifications/data/notification_repository_impl.dart`,
  `lib/core/features/notifications/logic/notification_sync_service.dart`,
  `lib/core/features/notifications/ui/notifications_screen.dart`,
  `notifications_view_model.dart`, `notification_bell.dart`.
  Modify: `lib/core/database/app_database.dart`, `lib/app/routes.dart`,
  `lib/app/router.dart`, `lib/core/di/register_core_services.dart`,
  `lib/core/features/recurring/logic/recurring_generator.dart`,
  `recurring_catchup_service.dart`,
  `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `lib/l10n/app_ru.arb`, `drift_schemas/drift_schema_v7.json` (generated),
  backup-совместимость. (`app.dart`/`main.dart` не менялись — sync встроен в
  существующий catchUp; `more_screen.dart` не менялся — вход только через
  колокольчик; отдельный `notification_service.dart` не понадобился.)
  Test: `test/core/database/**`,
  `test/core/features/notifications/**`,
  `test/core/features/recurring/**`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/accessibility/app_accessibility_test.dart`, `test/uikit/**`.
- **DoD:** общий DoD; колокольчик с бейджем непрочитанных на Главной;
  уведомления сохраняются до просмотра и не дублируются; после просмотра
  пользователем сбрасываются в прочитанные и лента очищается (`clearAll`);
  события просроченных счетов и всех автоопераций (проценты/капитализация +
  регулярные платежи) создаются; pending-ошибки/скоро срок/цель достигнута —
  по плану; экран списка с mark read/mark all read и переходами; миграция
  v6→v7 и backup/schema dump проверены; скрытые суммы/семантика/a11y/узкие
  экраны учтены; `flutter test` зелёный.

Завершённые этапы 1–22 — `PLAN_ARCHIVE.md`.
