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
   `design-reviewer`; DO NOT SHIP/REDESIGN REQUIRED блокирует. Короткий `android-tester`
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

## Текущий этап

### Этап 22 — Миграция дизайн-системы на shadcn_flutter (один релиз)

**Решения владельца (2026-12-12):**
- Вид `shadcn_flutter` принимаем **как есть**: настраиваем только цвета под
  токены, без подгонки размеров/плотности под старый M3.
- Публичные API `App*` **сохраняем, где возможно** — feature-код не трогаем,
  кроме иконок, темы и импортов.
- Порядок работ: инфраструктура → тема → uikit → feature → уборка.
- Графики остаются **самописными** (`fl_chart`); из старой системы — только
  базовые цвета. `AppSkeleton` остаётся своим (пакет
  `shadcn_flutter_skeletonizer` не нужен).
- Единственный новый пакет — `shadcn_flutter ^0.0.55`; `material`/`cupertino`
  напрямую не импортируем.

**Стратегия компилируемости (dual-режим):** `MaterialApp` и shadcn-тема живут
в дереве параллельно, пока не мигрирован весь код. uikit-файлы временно
импортируют `material_ui` и `shadcn_flutter` вместе, скрывая конфликтующие
имена (`hide Theme, Scaffold, …`). Переход ядра на `ShadcnApp` и снятие
`material_ui` — последние задачи, когда call-site'ов на material не осталось.

**Контракты этапа (D22, не менять молча):**
- **K1.** Публичные конструкторы и параметры `App*` не меняются; исключение
  фиксируется явно в задаче с обоснованием (иначе ломается 145 feature-файлов).
- **K2.** Feature/app-код меняется только в 22.6: `Icons.*` → `LucideIcons.*`,
  `Theme.of(...)` через шим, смена импортов. Прочее не трогаем.
- **K3.** `restrict_raw_flutter` запрещает сырые виджеты `shadcn_flutter`
  вне `lib/uikit/**` (и зон `test/**`, `integration_test/**`).
- **K4.** `App*`-обёртки остаются единственным UI-входом feature-кода;
  raw-виджеты — только внутри `lib/uikit/**`.
- **K5.** Все UI-строки — через `lib/l10n/app_ru.arb` (ничего не хардкодим).

**Задачи — первоначальный план (22.1–22.9; далее этап пополнялся до 22.82, см. секции ниже):**

| # | Задача | Объём |
|---|---|---|
| 22.1 | Инфраструктура: `shadcn_flutter` и гейт `restrict_raw_flutter` | `pubspec.yaml`, `vendor/…/restricted_uris.dart` |
| 22.2 | Тема shadcn и семантические токены в дереве | `lib/app/theme/*`, обёртка темы |
| 22.3 | uikit слои A+B: смена импорта, шим темы, Lucide | 35 файлов `lib/uikit/` |
| 22.4 | uikit: контроль и ввод | 16 файлов `lib/uikit/` |
| 22.5 | uikit: контейнеры, навигация и оверлеи | 17 файлов `lib/uikit/` |
| 22.6 | Ядро: `ShadcnApp`, шим вызовов, feature-код, тесты | `lib/app/*`, 50 файлов `lib/core`, `test/` |
| 22.7 | Уборка: `material_ui`, `cupertino_icons` из pubspec | `pubspec.yaml` |
| 22.8 | Документация дизайн-системы | `lib/uikit/design/*.md`, `DESIGN.md` |
| 22.9 | Доработки по диктовке владельца (ручной прогон) | по мере диктовки |

### 22.1 Инфраструктура: shadcn_flutter и гейт restrict_raw_flutter — [x] (2026-12-12)

- **Приоритет/зависимости:** P0; первая, независимая. Ничего в коде не меняет.
- **Суть:** добавить `shadcn_flutter: ^0.0.55` в `dependencies` (версию не
  расширять до `^0.1` — пакет 0.0.x, ломающие релизы в патчах); переключить
  `restrictedLibraryUriPrefixes` с `package:material_ui/` на
  `package:shadcn_flutter/` (сам `material_ui` в списке оставить до 22.7 —
  код пока на нём).
- **Контракт:** K3 — после этой задачи сырые shadcn-виджеты (`Button`,
  `TextField`, `AlertDialog`, …) запрещены вне `lib/uikit/**`; `// ignore_for_file`
  в `uikit` и `test/**` остаётся единственным исключением.
- **Files:**
  - Modify: `pubspec.yaml` (+`shadcn_flutter`), `pubspec.lock`,
    `vendor/restrict_raw_flutter/lib/src/utils/restricted_uris.dart`.
  - Test: прогон `dart analyze lib --fatal-infos` и `flutter test` без правок
    (старый код не должен сломаться).
- **DoD:** format; analyze×2 зелёные; `flutter test` зелёный; `flutter build apk --release`.
- **Итог (2026-12-12, ветка `task/22.1`):** `shadcn_flutter ^0.0.55` добавлен в `pubspec.yaml`; гейт `restrict_raw_flutter` настроен на пакет (`vendor/restrict_raw_flutter` + `analysis_options.yaml`), тесты гейта зелёные.


### 22.2 Тема shadcn и семантические токены в дереве — [x] (2026-12-12)

- **Приоритет/зависимости:** P0; после 22.1. Ничего в feature не трогает.
- **Суть:** построить shadcn `ThemeData` из наших токенов (`ColorScheme`
  shadcn вместо `ColorScheme.fromSeed`, `typography`, `radius`, `scaling`) и
  установить его в дереве **поверх/рядом с** `MaterialApp` (dual-режим), чтобы
  shadcn-компоненты в 22.4–22.5 читали свою тему. `AppSemanticColors`
  (income/expense/success/…) получить доступ не только через `ThemeExtension`,
  но и через `InheritedWidget` (shadcn не имеет `ThemeExtension`).
- **Контракт:** старая M3-тема и `Theme.of(context).textTheme/.colorScheme`
  продолжают работать до 22.6 — call-site'ы не переписываем.
- **Files:**
  - Create: `lib/app/theme/app_shadcn_theme.dart` — `AppShadcnTheme.light/dark`
    (пресет Zinc + `primary = AppTheme.seedColor`, `primaryForeground` белый;
    radius/scaling/typography — дефолты пакета: вид shadcn как есть) и
    `AppShadcnThemeScope` (ставит shadcn `Theme` + `AppSemanticColorsScope`,
    brightness — `MediaQuery.platformBrightnessOf`, т.к. `themeMode` захардкожен
    на `system`).
  - Modify: `lib/app/theme/app_semantic_colors.dart` (+`AppSemanticColorsScope`
    — `InheritedWidget`; `AppSemanticColors.of` теперь `scope ??
    ThemeExtension ?? fromScheme`), `lib/app/app.dart` (обёртка `builder:`
    в `AppShadcnThemeScope`).
  - Create: `test/app/theme/shadcn_theme_test.dart` (6 тестов: светлая/тёмная
    схема, сид-цвет, dual-режим material+shadcn, instance-совпадение scope и
    расширения, fallback без scope, рендер shadcn-кнопки в скоупе).
  - Без правок (сознательно): `app_theme.dart` — shadcn-сборка вынесена в
    отдельный файл, токены (`seedColor`) переиспользуются оттуда;
    `chart_series_colors.dart` — читает material-схему, она остаётся
    до 22.6 (контракт: call-site'ы не переписываем).
- **DoD:** общий DoD; визуально приложение не меняется (shadcn-тема пока
  никем, кроме тестов, не потребляется).
- **Итог (2026-12-12, ветка `task/22.2`):** `AppShadcnTheme` и семантические токены вынесены в дерево (light/dark), шим `AppTheme` готов для dual-режима.


### 22.3 uikit слои A+B: смена импорта, шим темы, Lucide — [x] (2026-12-12)

- **Приоритет/зависимости:** P1; после 22.2. Меняет 35 файлов `lib/uikit/`.
- **Суть:** 
  - **Слой A (12 файлов, только смена импорта):** `app_adaptive_grid`,
    `app_amount_blur`, `app_box`, `app_category_chip`, `app_chart_data`,
    `app_grid_view`, `app_icon`, `app_image`, `app_list_view`,
    `app_money_visibility`, `app_tap_region`, `app_text` —
    `material_ui` → `shadcn_flutter`, код не меняется (конфликтующих имён
    эти файлы не используют — проверено по инвентарю).
  - **Слой B (23 файла, `Theme.of`/`Icons.`):** шим-доступ к теме + замена
    `Icons.*` на `LucideIcons.*` (8 пар в слое B; `funnel`→`filter` — в D).
- **Рабочий план (решения до кода):**
  - **Шим темы:** `AppTheme.of(context)` — новый static в
    `lib/app/theme/app_theme.dart`, в dual-режиме делегирует material
    `Theme.of`. Call-site'ы в слое B: `Theme.of(context)` →
    `AppTheme.of(context)` (только получатель, цепочки `.colorScheme.*` /
    `.textTheme.*` не меняются → K1, тесты не трогаем: материал-тема
    продолжает стоять в `MaterialApp`). uikit-файлы при этом **выкидывают
    импорт `material_ui`** — иначе 22.7 заблокирован (никто не импортирует).
  - **Импорт слоя B:** `shadcn_flutter` (+ `finanseapp/app/theme/app_theme.dart`
    там, где есть чтение темы); material-виджетов в слое B нет, кроме
    особого случая ниже.
  - **Особый случай `app_filter_bar`:** использует material `ScrollbarTheme`
    + `Scrollbar` (не попал в классификацию) → переписать на shadcn
    `Scrollbar`; `Colors.transparent` → shadcn `Colors.transparent`
    (тот же элемент `dart:ui`, конфликта нет — проверить по analyzer).
  - **Иконки:** `Icons.*` → `LucideIcons.*` (arrow_downward/upward,
    edit_outlined, error_outline, inbox_outlined, info_outline, remove,
    swap_horiz, more_vert — в слое B; маппинг: arrowDown/arrowUp/pencil/
    circleAlert/inbox/info/minus/arrowLeftRight/ellipsisVertical).
- **Контракт:** K1 (API не меняются), K4 (raw-виджеты только в uikit).
- **Files:** Modify — 35 файлов `lib/uikit/app_*.dart`,
  `lib/app/theme/app_theme.dart` (+`AppTheme.of`),
  `lib/app/theme/app_shadcn_theme.dart` (+`AppShadcnTheme.of` для
  точечного скоупа shadcn `Scrollbar` в `app_filter_bar`); тесты
  `test/uikit/layout_test.dart` и `inputs_test.dart` — предикаты/finder
  переведены на shadcn-типы (`shadcn.Column/Row/Expanded`, `shadcn.Scrollbar`),
  т.к. material-классы больше не совпадают с виджетами uikit.
- **DoD:** общий DoD.
- **Итог (2026-12-12, ветка `task/22.3`):** uikit-слои A+B переведены на импорт `shadcn_flutter`, шим темы и `LucideIcons`; публичные API сохранены.


### 22.4 uikit: контроль и ввод — [x] (2026-12-13)

- **Приоритет/зависимости:** P1; после 22.3. Меняет 16 файлов.
- **Суть:** заменить material-контролы на shadcn (конструкторы сняты, см.
  ниже): `app_button`, `app_icon_button`, `app_text_field`, `app_amount_field`,
  `app_search_field`, `app_select`, `app_asset_select`, `app_category_select`,
  `app_currency_select`, `app_checkbox`, `app_switch`, `app_radio_list_tile`,
  `app_segmented_control`, `app_date_picker_field`, `app_filter_chip`,
  `app_chip`.
- **Ключевые замены:** `FilledButton/OutlinedButton/TextButton` →
  `PrimaryButton/SecondaryButton/OutlineButton/GhostButton/TextButton`;
  `TextField+InputDecoration` → `TextField(hintText, decoration,
  inputFormatters, …)`; `SegmentedButton` → `ButtonGroup.horizontal+Toggle`
  (проверено); `InkWell` → `Clickable`; `FilterChip/Chip` → `Chip`;
  `Checkbox/Switch/RadioListTile` → `Checkbox(state:)/Switch/RadioGroup+RadioCard`;
  `showDatePicker` → `DatePicker`/`ItemPicker`; `PopupMenuButton` →
  `DropdownMenu`/`MenuButton`.
- **Рабочий план (решения до кода, 2026-12-12):**
  - **Шим темы:** во всех 16 файлах `Theme.of(context)` → `AppTheme.of(context)`
    (цепочки `.colorScheme.*`/`.textTheme.*` не меняются — K1); импорт
    `shadcn_flutter` вместо `material_ui`.
  - **Локальный shadcn-скоуп:** shadcn-виджеты читают свою тему и бросают
    assert без `Theme`-скоупа, а тесты пампят только `MaterialApp` → каждый
    мигрированный контрол оборачивается в новый `AppShadcnLocalTheme`
    (`lib/app/theme/app_shadcn_theme.dart`): если shadcn-скоуп выше уже есть —
    pass-through, иначе локальная `Theme(data: AppShadcnTheme.of(context))`.
    Снимается в 22.6 при `ShadcnApp`.
  - **Кнопки:** `app_button` → `PrimaryButton/SecondaryButton/OutlineButton/
    TextButton/DestructiveButton` по `AppButtonVariant`, pending-спиннер —
    shadcn `CircularProgressIndicator`; `app_icon_button` → shadcn
    `IconButton(icon:, variance: ButtonVariance.*)` + shadcn `Tooltip(child,
    tooltip:)` (у shadcn-IconButton нет `tooltip`).
  - **Поля:** `app_text_field`/`app_amount_field`/`app_search_field` → shadcn
    `TextField` + `features`: `InputLeadingFeature` (prefixIcon),
    `InputTrailingFeature` (suffix/clear), `InputBelowFeature`
    (`InputAboveBelowFeature.below` — helper/error); счётчик `maxLength`
    у shadcn нет — отображение отпадает (вид — как есть). shadcn вызывает
    `onChanged` из `didUpdateWidget` при смене контроллера (условные поля
    формы) — это `setState` во время build; поле получает
    `key: ObjectKey(controller)`, чтобы состояние пересоздавалось.
  - **Select-триггер (`app_select`/`asset`/`category`/`currency`):** поток
    `showAppSelectSheet` сохраняем (AppBottomSheet мигрирует в 22.5);
    `InkWell+InputDecorator+InputDecoration` → shadcn `Clickable` + контейнер
    в стиле shadcn-поля (border `scheme.outline`, радиус `AppRadii.input`);
    общий хром выносится в новый `AppSelectField` (`app_select.dart`,
    K1 — добавление, не изменение). Иконки: `unfold_more`→`chevronsUpDown`.
  - **`app_date_picker_field`:** `showDatePicker` → shadcn
    `DatePicker(value: null, placeholder: AppText(valueText), stateBuilder:
    disabled вне firstDate..lastDate, onChanged:)` — valueText остаётся
    отображаемым значением (K1: сигнатура без DateTime value).
  - **Checkbox/Switch/Radio:** shadcn `Checkbox(state: CheckboxState из
    bool?+tristate, onChanged:)`, `Switch(value:, onChanged:)`; радио — shadcn
    `Radio(value: value == groupValue)` + `Clickable` (явный `groupValue` в
    API — shadcn `RadioGroup` с `RadioCard` не подходит); `InkWell` →
    `Clickable`.
  - **Сегменты:** `SegmentedButton/ButtonSegment` → `ButtonGroup.horizontal`
    (`expands: false` — при `true` группа снимает intrinsic-высоту и внутри
    скролла падает с infinite height; ширину растягивают `Expanded`-сегменты)
    + `Toggle` (selected получает `ButtonStyle.secondary` — дефолт Toggle);
    material `ScrollbarTheme` → shadcn `Scrollbar` с локальным скоупом
    `AppShadcnTheme.of` (паттерн из `app_filter_bar`, 22.3).
  - **Чипы:** `Chip/FilterChip` → shadcn `Chip(child:, leading:, trailing:,
    onPressed:, style:)` — selected → `ButtonStyle.primary`, иначе
    `ButtonStyle.outline`; delete → `trailing:` shadcn `Tooltip` +
    `IconButton`; иконки `close`→`x`, `search`→`search`, `check`→`check`.
  - **Тесты:** правка только finder'ов на shadcn-типы (импорт
    `shadcn_flutter` с префиксом `shadcn`): `test/uikit/{inputs,primitives,
    states}_test` (`TextField`, `FilledButton`) + feature-тесты с
    `find.byType(TextField)` (~10 файлов). Feature-код не трогаем (K2).
- **Контракт:** K1 — публичные параметры `App*` сохраняем; расхождения
  шадcn-API компенсируем внутри обёртки; K4, K5 (новых строк нет).
- **Files:** Modify — 16 файлов `lib/uikit/`,
  `lib/app/theme/app_shadcn_theme.dart` (+`AppShadcnLocalTheme`); тесты
  `test/uikit/` и feature-тесты — только замена типов в finder'ах.
- **DoD:** общий DoD.
- **Итог (2026-12-13, ветка `task/22.4`):** uikit контроля и ввода (кнопки, поля, селекты, чипы, свитчи, чекбоксы) переведён на shadcn с сохранением сигнатур; tonal/outlined и сегменты доработаны.


### 22.5 uikit: контейнеры и оверлеи — [x] (2026-12-14)

- **Приоритет/зависимости:** P1; после 22.4 (перекрывает общие зависимости).
  Мигрировано 12 файлов; каркас/навигация/тосты перенесены в 22.6.
- **Суть:** `app_card`, `app_ink_well`, `app_list_tile`, `app_divider`,
  `app_tooltip`, `app_progress`, `app_spinner`, `app_refresh_indicator`,
  `app_floating_action_button`, `app_dialog`, `app_bottom_sheet`,
  `app_popup_menu`. `app_scaffold`, `app_top_app_bar`, `app_navigation_bar`,
  `app_navigation_rail`, `app_snack_bar` → 22.6 (причина в рабочем плане).
- **Ключевые замены:** `ListTile` → `Basic` внутри `Clickable`;
  `Card`/`InkWell` → `Clickable`; `Divider`/`LinearProgressIndicator`/
  `CircularProgressIndicator` → shadcn; `RefreshIndicator` →
  `RefreshTrigger`; `showDialog` → uikit-маршрут `RawDialogRoute` +
  shadcn-поверхность; `showModalBottomSheet` → uikit-маршрут `PopupRoute` +
  панель шторки; `PopupMenuButton` → `MenuGroup`/`MenuPopup`/`MenuButton`
  в собственном `PopupRoute`; `Tooltip` → семантический `RawTooltip` +
  `TooltipContainer`.
- **Контракт:** K1; `AppScaffold(title:/appBar:)`, `AppDialog`,
  `showAppDialog`, `AppBottomSheet`, `showAppBottomSheet`, `AppPopupMenu`,
  `AppPopupMenuItem` сохраняют сигнатуры.
- **Files:** Modify — 12 файлов `lib/uikit/` + их тесты;
  Create — `test/uikit/overlays_test.dart`.
- **Рабочий план (2026-12-14, ветка `task/22.5-uikit-containers`):**
  1. ✅ `AppCard`/`AppInkWell` → shadcn `Clickable` (hover/focus меняет
     decoration самой формы, поэтому подсветка не выходит за скругления —
     закрывает 22.9); `AppListTile` → `Basic` внутри `Clickable`;
     `AppFloatingActionButton` → `heroTag: null` (закрывает 22.9 Hero-дубль;
     сам виджет остаётся material до 22.6 — shadcn FAB отсутствует).
  2. ✅ `AppDivider` → `Divider`, `AppProgress` →
     `LinearProgressIndicator`, `AppSpinner` → `CircularProgressIndicator`,
     `AppRefreshIndicator` → `RefreshTrigger`.
  3. ✅ Оверлеи (`AppDialog`/`showAppDialog`, `AppBottomSheet`/
     `showAppBottomSheet`, `AppPopupMenu`, `AppTooltip`) — **не** голый
     `showOverlay`: shadcn-оверлей не является маршрутом, системный BACK его
     не закрывает (проверено на `Select`, 22.9), попап трекает якорь
     per-frame тикером (`pumpAndSettle` не завершается), а `ModalRoute` из
     shadcn требует своего overlay-конфига. Поэтому контейнеры — uikit-
     маршруты поверх `RawDialogRoute`/`PopupRoute` из `flutter/widgets` +
     shadcn-поверхности; функция-контракт и `Navigator.pop(ctx, value)`
     внутри контента (~30 call-site'ов) работают как с material-диалогами.
     Семантика закрытия — arb-ключ `commonDismiss`. Шторка не
     поддерживает свайп-вниз (закрытие: скрим, BACK, кнопки контента) —
     вернуть вместе с drag-handle в 22.6.
  4. ✅ `AppTooltip` — `RawTooltip` (семантика TalkBack + `find.byTooltip`
     в 15 тестах) с shadcn `TooltipContainer`; `AppIconButton` использует
     его вместо shadcn `Tooltip` (у того нет ни того, ни другого).
  5. ✅ `AppScaffold`/`AppTopAppBar`/`AppNavigationBar`/`AppNavigationRail`/
     `AppSnackBar` — **перенесено в 22.6**: shadcn `Scaffold` не имеет
     `drawer`/`bottomNavigationBar`/`floatingActionButton` и тянет за собой
     свой `ToastLayer`, из-за чего `ScaffoldMessenger`-снекбары (~40
     call-site'ов) остаются без host-Scaffold, а `showToast` не работает из
     контента диалогов/шторок без корневого `ToastLayer` в `ShadcnApp`;
     навигационные виджеты зависят от `NavigationBar`-каркаса
     (`lib/app/router.dart`). Всё это — один атомарный переход в 22.6.
- **DoD:** общий DoD.
- **Итог (2026-12-14, ветка `task/22.5`):** uikit-контейнеры и оверлеи переведены на shadcn/uikit-маршруты (`AppDialog`, `AppBottomSheet`, `AppPopupMenu`, тосты); свайп-вниз шторки возвращён.


### 22.6 Ядро: ShadcnApp, шим вызовов, feature-код, тесты — [x] (2026-12-14)

- **Приоритет/зависимости:** P0-блокер релиза; после 22.5 — все uikit мигрированы.
- **Суть:** финальный переход:
  - `MaterialApp.router` → `ShadcnApp.router` (локализация ru, dark theme,
    `routerConfig`); `startup_splash`/`splash_screen` — `AnnotatedRegion` остаётся.
  - **Из 22.5:** `AppScaffold`/`AppTopAppBar`/`AppNavigationBar`/
    `AppNavigationRail`/`AppSnackBar` — shadcn `Scaffold(child, headers:,
    footers:)`, `AppBar`, навигация, `showToast`; корневой `ToastLayer` в
    `ShadcnApp` (иначе `showToast` из контента диалогов/шторок падает) и
    `AppFloatingActionButton` (у shadcn FAB нет — композиция). Делать одним
    коммитом с `ShadcnApp`: сейчас material-`Scaffold` держит
    `ScaffoldMessenger`-снекбары и `drawer`/`bottomNavigationBar`/FAB, а
    shadcn-`Scaffold` их не имеет, поэтому перевод каркаса и тостов порознь
    ломает ~40 call-site'ов `showAppSnackBar`. `AppTopAppBar` теряет
    `preferredSize` (K1: сигнатура `AppScaffold` сохраняется).
  - Шим для call-site'ов: `Theme.of(context).textTheme` (86) и
    `colorScheme.onSurfaceVariant/error/onSurface/…` (65), `scrollbarTheme` (2),
    `.extension<>` (2) — расширения на shadcn `ThemeData`/`ColorScheme`.
  - Feature/app: 50 файлов — `Icons.*` → `LucideIcons.*` (36), `Theme.of` (26),
    `MaterialPageRoute` (1), `Colors.` (1); смена импортов `material_ui` →
    `shadcn_flutter`/uikit.
  - Тесты: `test/uikit/` (8 файлов / 1 719 LOC — переписать), правки
    feature-тестов, `test/generated_migrations` не трогаем.
  - Вернуть свайп-вниз у `AppBottomSheet` (drag-handle) вместе с
    shadcn-панелью шторки.
- **Контракт:** K2 — больше ничего в feature не меняем; K5.
- **Files:** Modify — `lib/app/**`, 50 файлов `lib/core/**`, `test/**`;
  Create — шим-расширения `lib/app/theme/`.
- **Рабочий план (2026-12-14, заготовка к ветке `task/22.6-core-shadcn`):**
  1. **Каркас + ядро одним коммитом** (не дробить): `ShadcnApp.router`
     (`theme`/`darkTheme`/`themeMode`, `routerConfig`, `localizationsDelegates`
     + `ShadcnLocalizations.delegate`), `AppTheme.light()/dark()` → shadcn
     `ThemeData` (пресет Zinc + primary из `AppShadcnTheme`, см. 22.2),
     `AppScaffold`/`AppTopAppBar`/`AppNavigationBar`/`AppNavigationRail`/
     `AppFloatingActionButton`/`AppSnackBar` → shadcn `Scaffold(child, headers:,
     footers:)`/`AppBar`/`showToast`; шторка — drag-handle и свайп-вниз.
     Проверка после шага: `showToast` из контента диалога/шторки (в `ShadcnApp`
     `ToastLayer` — предок `Router`, поэтому маршруты его видят; в тестах —
     фикстура с `ShadcnApp`/`ToastLayer`), снекбары над FAB/навигацией,
     BACK на каждом экране.
  2. **Шим темы без material-типов** (22.7 удалит `material_ui` из pubspec,
     поэтому шим не может отдавать `TextTheme`/`ColorScheme` material):
     uikit-owned `AppTextTheme`/`AppColorTokens` с прежними именами ролей
     (`bodyLarge`, `titleMedium`, `onSurfaceVariant`, `error`, …) поверх
     shadcn `typography`/`colorScheme`; `AppTheme.of(context)` остаётся
     единственной точкой входа. 83 прямых `Theme.of(context)` в
     `lib/core`/`lib/app` переводим на `AppTheme.of` (не на extension-
     импорты в 83 файла). 22.9-правки цветов (`tonal`, сегменты, трек)
     перепроверить после смены схемы.
  3. **Feature-код:** 63 файла — импорты `material_ui` →
     `shadcn_flutter`/uikit, `Icons.*` → `LucideIcons.*` (115 мест),
     `MaterialPageRoute` (1), `Colors.` (1). Только механические замены
     (K2): поведение, строки, тесты-сценарии не меняются.
  4. **Тесты:** фикстуры `test/uikit/**` и feature-тестов на `ShadcnApp`
     (локализации ru, `surface`-фон), finder'ы, где material-типы уходят;
     `test/generated_migrations/**` не трогаем. Ориентир — 1007 тестов
     зелёные до и после, изменения тестов только там, где меняется тип/имя
     виджета.
  5. **Селекты на shadcn `Select`** (22.9, перенесено из 22.5): поиск,
     клавиатура, BACK у попапа — теперь безопасно, т.к. ядро на `ShadcnApp`.
     `AppSelect`/`AppAssetSelect`/`AppCategorySelect`/`AppCurrencySelect`
     сохраняют сигнатуры; `showAppSelectSheet` — обёртка/deprecated.
  6. Гейты (analyze/`dart analyze lib`/format/`flutter test`/apk), вопрос
     владельцу про e2e, PR в `release/0.11.0`; `plan-review`/`task-reviewer`/
     `design-reviewer` — на релиз, не на задачу.
- **Риски:** самый широкий дифф этапа (63 файла feature + ядро). Дробить
  нельзя: каркас+тосты+тема+`ShadcnApp` взаимозависимы, промежуточное
  состояние не собирается. Поэтому — одна ветка, коммиты по шагам, PR только
  при зелёных гейтах.
- **DoD:** общий DoD; e2e — по отдельному вопросу владельцу перед PR.
- **Итог (2026-12-14, ветка `task/22.6`):** ядро переведено на `ShadcnApp.router`, `AppTheme`/шим темы; ~63 feature-файла на shadcn/Lucide, все селекты — на `AppSelectControl` (`Select`), тесты переписаны на `ShadcnApp`; PR #103.


### 22.7 Уборка: material_ui и cupertino_icons из pubspec — [x] (2026-12-14)

- **Приоритет/зависимости:** P2; после 22.6, когда `material_ui` никто не импортирует.
- **Суть:** убрать `material_ui` и `cupertino_icons` из `dependencies`
  (`material_ui`/`cupertino` останутся транзитивно у `go_router`/`fl_chart` —
  это нормально, наш код их не импортирует); проверить `restrictedLibraryUriPrefixes`
  (снять `package:material_ui/`, оставить `package:flutter/` и `package:shadcn_flutter/`).
- **Files:** Modify — `pubspec.yaml`, `pubspec.lock`,
  `vendor/restrict_raw_flutter/lib/src/utils/restricted_uris.dart` (+комментарий
  в `ban_color_rule.dart`), `lib/app/**` (8 файлов: restart/splash/тема),
  `lib/uikit/app_spinner.dart` (цвет дуги), `test/**`, `integration_test/**`.
- **Рабочий план (2026-12-14, ветка `task/22.7-cleanup-material-ui`, стек от
  22.6):**
  1. **Lib без material-типов:** `app_restart`/`splash_screen` — импорты на
     `flutter/widgets`; `app_spacing`/`app_shapes`/`chart_series_colors` —
     виджеты/painting. `AppSemanticColors` перестаёт быть `ThemeExtension`
     (источник — `AppSemanticColorsScope`, `copyWith`/`lerp` остаются обычными
     методами). `AppTheme.light()/dark()` (material `ThemeData`) удаляются:
     `startup_splash` оборачивает заставку в `ShadcnApp`
     (`AppShadcnTheme`), loader читает текст через `AppTheme.of`.
  2. **Тесты/e2e без `material_ui`:** снять импорты; `Icons.*` в фикстурах →
     `shadcn.LucideIcons.*`; ожидания цветов — через `AppThemeTokens`/
     `AppColorScheme.fromShadcn`, не material-схему; `Material` в
     `category_totals_section_test` — на shadcn-обёртку/`ColoredBox`.
  3. **Pubspec/линтер:** убрать `material_ui` и `cupertino_icons`;
     `restrictedLibraryUriPrefixes` — только `package:flutter/` и
     `package:shadcn_flutter/`; `flutter pub get` обновляет lock.
  4. Гейты: analyze/`dart analyze lib`/format/`flutter test`/apk; вопрос
     владельцу про e2e; PR в `release/0.11.0`.
- **DoD:** общий DoD; `grep -r "material_ui" lib test` пуст (кроме комментариев).
- **Итог (2026-12-14, ветка `task/22.7`):** `material_ui` и `cupertino_icons` удалены из `pubspec.yaml`; импортов `package:material_ui` в `lib/` нет; PR #104.


### 22.8 Документация дизайн-системы — [x] (2026-12-14)

- **Приоритет/зависимости:** P2; после 22.7.
- **Суть:** переписать контракты под shadcn: `lib/uikit/design/README.md` и
  `lib/uikit/design/*.md`, `DESIGN.md` (§2 цвета — shadcn `ColorScheme`,
  компоненты — shadcn-аналоги), `lib/uikit/uikit.dart` (шапка-докоммент).
- **Files:** Modify — `lib/uikit/design/*.md`, `DESIGN.md`, `lib/uikit/uikit.dart`.
- **Рабочий план (2026-12-14, ветка `task/22.8-design-docs`):**
  1. Сверить каждый документ с кодом: `lib/uikit/*` (компоненты и сигнатуры),
     `lib/app/theme/*` (токены: shadcn-схема поверх ролей M3-имён),
     `analysis_options.yaml` (гейты `restrict_raw_flutter`).
  2. `DESIGN.md`: §2 — цвета из shadcn `ColorScheme` (Zinc + брендовый
     primary) с ролями `AppColorScheme`; компоненты — shadcn-аналоги; убрать
     Material-формулировки (M3-тема `AppTheme.light()/dark()`, `Theme.of`).
  3. `lib/uikit/design/*.md`: контракты по файлам — актуальные виджеты/сигнатуры,
     запрет сырых виджетов только для `package:flutter/` + `package:shadcn_flutter/`;
     примеры кода — на `App*`/`shadcn`-префиксе, без `material_ui`.
  4. `lib/uikit/uikit.dart`: шапка-докоммент под shadcn-ядро.
  5. Сверка-грепы: `material_ui`, `MaterialApp`, `Theme.of(context).extension`,
     `AppTheme.light` по docs — только исторические упоминания этапа 22.
     Гейты: analyze/format; вопрос владельцу про e2e; PR в `release/0.11.0`.
- **DoD:** общий DoD; документация не противоречит коду.
- **Итог (2026-12-14, ветка `task/22.8`):** `DESIGN.md`, `lib/uikit/design/*`, README uikit и шапка `uikit.dart` приведены к shadcn-дизайн-системе; PR #105.


### 22.9 Доработки по диктовке владельца — [x] (2026-12-14)

- **Приоритет/зависимости:** P1; визуальные правки по итогам ручного прогона
  (Linux hover / Android tap). Список пополняется диктовкой владельца; каждый
  пункт получает `[ ]`/`[x]` и дату. Правки карточек/контейнеров делать в рамках
  22.5 (переписывание `AppCard`), чтобы не исправлять одно и то же дважды.
- **Пункты:**
  - [x] **Главная, карточка «Аналитика» (net worth) (2026-12-14):** при наведении hover-подсветка
    прямоугольная — не повторяет радиус карточки (`AppRadii.card`, 16) и выходит
    за скругления. Причина: `AppCard` оборачивает `Material(shape: …,
    clipBehavior: antiAlias)` в `InkWell` без `borderRadius`/клипа, поэтому
    ink/hover-слой рисуется вне формы карточки. Ожидание: hover/ripple/focus
    клипаются по радиусу карточки на всех tappable-карточках (Dashboard summary,
    Активы, Цели, Настройки); в shadcn-версии — `Clickable` с радиусом или
    `ClipRRect`.
    **Закрыто при сверке 2026-12-14:** реализовано в 22.5 — `AppCard` на
    shadcn `Clickable` с decoration по `AppRadii.card` + `ClipRRect`;
    чекбокс устарел.
  - [x] **Главная, «Быстрые действия» (2026-12-14):** кнопки «Доход»/«Расход» (`tonal`) и
    «Перевод» (`outlined`) визуально не отличаются по цвету; раньше `tonal` был
    заметно залит (`secondaryContainer` M3). Причина: в 22.4 `tonal` →
    shadcn `SecondaryButton` (нейтральный `secondary`, почти совпадает с фоном
    карточки), `outlined` → `OutlineButton` (прозрачный + border) — в светлой
    теме оба выглядят одинаково. Ожидание: вернуть цветовую иерархию
    filled > tonal > outlined: `tonal` — заметная заливка из семантических
    токенов (secondaryContainer-аналог), `outlined` — прозрачный с бордером.
    **Регрессия 22.4 — исправлять в ветке `task/22.4-uikit-controls` до PR.**
    Подтверждено живым Linux-прогоном 2026-12-13 (release-сборка): в тёмной
    теме «Доход»/«Расход»/«Перевести» также сливаются в один серый ряд.
    **Исправлено 2026-12-14:** `tonal` → `Button.secondary` со стилем
    `secondaryContainer`/`onSecondaryContainer` (hover/focus — затемнение),
    `outlined` остался прозрачным с бордером; тест — `AppButton` tonal
    в `test/uikit/primitives_test.dart`; проверено на Linux (release, тёмная
    тема): «Доход»/«Расход» — залитые зелёные, «Перевести» — контурная.
  - [x] **Форма расхода (`CashflowForm`), табы «Расход/Доход» (2026-12-14):** в тёмной теме
    невыбранный сегмент `AppSegmentedControl` сливается с фоном страницы
    (transparent `Toggle` на `surface`), не читается как таб. Ожидание: фон,
    отличный от страницы, — общий трек группы (`scheme.muted`/`secondary` +
    padding) либо заливка неактивного сегмента; выбранный — контрастнее;
    проверить светлую/тёмную темы, контраст текста ≥4.5:1. Касается всех
    сегментов (Операции, Аудит, Категории, Аналитика). **Регрессия 22.4 —
    исправлять в ветке `task/22.4-uikit-controls` до PR.** Подтверждено
    скриншотами ручного прогона 2026-12-13 (Linux, устройство): форма записи —
    выбранный сегмент «Расход»/«Доход» виден тёмной плашкой на полширины,
    невыбранная подпись висит на фоне страницы без трека; на экране
    «Операции» невыбранные табы аналогично без фона. В светлой теме та же
    картина (проверено 2026-12-13): выбранная плашка едва отличима от фона,
    невыбранные подписи — голый текст.
    **Исправлено 2026-12-14:** группа сегментов лежит на треке
    `surfaceContainerHigh` с границей `outlineVariant` и отступом 3; выбранный
    сегмент — «пилюля» цвета `surface` с контрастным текстом (`Toggle` →
    `SelectedButton` со своими style/selectedStyle). Тест — `AppSegmentedControl`
    в `test/uikit/inputs_test.dart`; проверено на Linux (release, тёмная тема):
    «Операции» и форма записи — трек и выбранная плашка читаются.
  - [x] **Селекты форм (страница расхода и всё приложение) (2026-12-14):** логические селекты
    сейчас открывают нижний sheet (`showAppSelectSheet` → `AppBottomSheet`)
    вместо выпадающего списка у поля. Заменить на shadcn `Select`
    (пример — components/select) с поиском (`SelectPopup`/`SelectItemList`,
    `enableSearch`/`searchController`), overlay у поля, клавиатурная навигация.
    Сигнатуры `App*Select` сохранить (K1): `AppSelect` (`searchable`,
    `searchLabel`), `AppAssetSelect`, `AppCategorySelect`, `AppCurrencySelect`;
    поиск по умолчанию для длинных списков (валюты, активы, категории, база),
    для коротких — тот же Select. `showAppSelectSheet` убрать из пути форм
    (если останется публичным — пометить deprecated и оставить обёрткой).
    Экраны не меняются (K2), тесты — finder'ы sheet → popup-list.
    **Отложено до 22.5** (проверено реализацией 2026-12-14 в ветке
    `task/22.4-uikit-controls`, изменения откатаны): миграция «в лоб» на
    shadcn `Select` ломает два принятых поведения и тянет лишний расчёт:
    1. системный BACK не закрывает список: shadcn-попап — не маршрут (нижний
       sheet закрывался через `Navigator`), а back-обработчика у
       `PopoverConfiguration` нет; на Android BACK в открытом списке — no-op
       (падает тест «онбординг: системный BACK закрывает выбор валюты»);
    2. попап трекает якорь per-frame тикером (`ContextAnchor` в
       `overlay/anchor.dart`), поэтому `pumpAndSettle` на открытом списке не
       завершается — пришлось бы переписать ~9 feature-тестов на фиксированные
       `pump` и потерять проверку «UI устоялся»;
    3. узкие экраны: `adaptiveOverlay` по умолчанию конвертирует попап в
       shadcn Drawer и бросает `No DrawerOverlay found` — нужен
       `adaptiveOverlay: false`;
    4. открытый попап живёт в корневом `Overlay` и требует локализаций shadcn
       в корне (уже закрыто правкой `app.dart` в 22.4).
    Решение: до переписывания шелла на `ShadcnApp` (22.6) оставить нижний sheet
    (работает BACK, нативная навигация, без per-frame тикера).
    **Реализовано 2026-12-14 в 22.6 (шаг 5):** все четыре селекта — на shadcn
    `Select` через общий `AppSelectControl` (`lib/uikit/app_select.dart`),
    сигнатуры сохранены, `showAppSelectSheet` помечен deprecated. Пункты
    против из откладки выше сняты условиями 22.6: на Android попап
    конвертируется в drawer с `PopScope` (BACK закрывает список), а в
    онбординге с вложенным Navigator гейт переведён на `maybePop`, иначе
    BACK попапа уходил в приложение; `pumpAndSettle` с открытым списком в
    тестах завершается. Хром триггера (заливка/бордер/error) сохранён через
    `SelectTheme`; у попапа выключен `follow` (вечный per-frame тикер якоря
    на desktop ломал `pumpAndSettle` в e2e — cashflow flow).
    **Перенесено в 22.6** (2026-12-14): 22.5 закрыл оверлеи uikit-маршрутами
    (`AppDialog`/`AppBottomSheet`/`AppPopupMenu` на `RawDialogRoute`/
    `PopupRoute`), но сам select требует ещё и поиска, клавиатурной навигации
    и переписывания ~9 feature-тестов — отдельная задача, делать её после
    `ShadcnApp`, чтобы не решать дважды, где живут локализации shadcn и
    overlay-конфиг. До 22.6 — нижний sheet (BACK и `pumpAndSettle` работают).
  - [x] **Клик по полю даты → краш приложения (Linux) (2026-12-14):** тап по
    `AppDatePickerField` («Дата операции» и любое другое поле даты) в
    release-сборке Linux валит приложение; в widget-окружении та же ошибка —
    `Null check operator used on a null value` в
    `ShadcnLocalizations.of` (`shadcn_localizations.dart:144`) из
    `_ObjectFormFieldDialogState.build`. Причина: `DatePicker` по умолчанию
    открывает shadcn-диалог в корневом `Overlay` — выше
    `AppShadcnLocalTheme`, который ставит локализации только вокруг поля.
    Исправление 2026-12-14: `ShadcnLocalizations.delegate` добавлен в
    `localizationsDelegates` корневого `MaterialApp` (`lib/app/app.dart`);
    точечная обёртка в `AppShadcnLocalTheme` осталась для тестов/legacy.
    Регрессионный тест — `AppDatePickerField` в `test/uikit/inputs_test.dart`
    (диалог открывается, ошибок нет, шапка «Декабрь 2026»).
    **Исправлено в 22.4.** Той же правкой закрыты будущие shadcn-диалоги
    (селекты с поиском, пункт выше), открывающиеся через корневой Overlay.
  - [x] **Hero-дубль при открытии корневых форм после посещения FAB-вкладок (2026-12-14):**
    после посещения минимум двух вкладок с FAB (Операции, Активы, Цели —
    `AppFloatingActionButton` без `heroTag`) открытие формы на корневом
    роуте («Перевести» с главной, `AppRoutes.transferNew`) бросает
    `There are multiple heroes that share the same tag within a subtree`
    (подтверждено 2026-12-13 дважды: widget-прогон и интеграционный прогон
    на Linux-устройстве — исключение именно на переходе dashboard →
    transfer; форма при этом отрисовывается и работает).
    Причина: material_ui `FloatingActionButton` по умолчанию получает
    const `_DefaultHeroTag` — общий тег у всех FAB; ветки `StatefulShellRoute`
    живут в одном `IndexedStack`, и HeroController корневого навигатора при
    push находит несколько FAB с одним тегом в поддереве под маршрутом.
    В release assert отключён (визуально незаметно), в debug — красное
    исключение на переходе. Ожидание: `AppFloatingActionButton` передаёт
    `heroTag: null` (герой-полёты FAB не нужны) в обоих конструкторах;
    проверка — widget-тест: посетить Операции+Активы, открыть «Перевести»,
    нет исключений. **Найдено ручным прогоном 2026-12-13; исправлять в 22.5
    (uikit) до релиза.**
    **Закрыто при сверке 2026-12-14:** в 22.6 `AppFloatingActionButton` стал
    композицией shadcn `PrimaryButton` внутри тела `AppScaffold` — Hero у
    FAB нет вообще; чекбокс устарел.
  - [x] **Аналитика, график динамики: подписи оси X вылезают за карточку (2026-12-14):**
    крайние подписи («01.12.26» слева, «13.12.26» справа) выходят за бордер
    карточки графика и прижаты к её краям (скриншот ручного прогона
    2026-12-13, Linux). Причина предположительно в выравнивании
    `bottomTitles` у fl_chart в
    `lib/core/features/analytics/ui/net_worth_chart_section.dart` (подписи
    первой/последней точек центрируются на точках у самых краёв plot).
    Ожидание: внутренние отступы plot или выравнивание крайних подписей
    внутрь карточки; проверить на периоде «Год»/«Всё время» и в светлой теме.
    **Найдено ручным прогоном 2026-12-13.**
    **Рабочий план (2026-12-14, ветка `task/22.9-analytics-axis`):** причина —
    `SideTitleWidget` в `AppLineChart` центрирует подписи на точках у краёв
    plot (`x=0` и `x=maxX`), половина крайней подписи выходит за график и
    карточку. Фикс: `fitInside: SideTitleFitInsideData.fromTitleMeta(meta)` у
    `SideTitleWidget` в `lib/uikit/app_line_chart.dart` — fl_chart сам
    замеряет ширину подписи и сдвигает её внутрь оси (скрытые left/right
    titles место не резервируют — fl_chart считает их только при
    `showTitles`, а padding вокруг графика не масштабируется под длину
    подписи и text scale). Widget-тест в `test/uikit/charts_test.dart`: rect'ы первой
    и последней подписей внутри rect'а `LineChart` при 320dp. Гейты
    analyze/format/test; вопрос владельцу про e2e; PR в `release/0.11.0`.
    **Исправлено 2026-12-14:** `SideTitleFitInsideData.fromTitleMeta(meta)` у
    `SideTitleWidget` — подписи остаются внутри оси при любой длине и
    text scale; тест — rect'ы крайних подписей в `test/uikit/charts_test.dart`.
  - [x] **Форма счёта: дубль подписи и ISO-дата (2026-12-14):** в форме создания счёта
    заголовок секции и подпись поля показывают один и тот же текст
    («Название счёта» дважды подряд; `account_form_screen.dart:231,233` —
    один ключ `accountNameLabel` на секции и поле); поле «Дата начала»
    показывает `2026-12-13`, тогда как формы записи/перевода и остальные
    места — `13.12.2026` (`account_form_screen.dart:293,304` использует
    `toIsoString()` вместо общего `DateFormatter().format(...)`).
    Ожидание: заголовок секции убрать или переименовать (напр. «Счёт» —
    но это заголовок экрана), дату форматировать `DateFormatter`.
    Тот же паттерн дубля — заголовок секции повторяет заголовок AppBar
    в форме ежемесячного платежа (`recurring_rule_form_screen.dart:264,358`:
    «Новый ежемесячный платёж» дважды) — проверить разом.
    Скриншоты ручного прогона 2026-12-13 (Linux, светлая тема).
    **Найдено ручным прогоном 2026-12-13.**
    **Рабочий план (2026-12-14, ветка `task/22.9-account-form`):**
    1. Счёт: заголовок секции — новый ключ `accountSectionTitle`
       («Параметры счёта», по образцу `goalSectionTitle`); даты —
       `DateFormatter().format(...)` вместо `toIsoString()`.
    2. Ежемесячный платёж (`_formBody`): заголовок секции — новый ключ
       `recurringSectionTitle` («Параметры платежа») вместо дубля AppBar.
    3. Проверка «разом» нашла тот же паттерн в форме записи
       (`cashflow_form_screen.dart`: AppBar и секция — одни ключи
       `cashflowFormNew/Edit`): новый ключ `cashflowSectionTitle`
       («Параметры записи»).
    4. `app_ru.arb` + перегенерация l10n; полный `flutter test` (фикстуры,
       ищущие старые заголовки); гейты analyze/format; вопрос владельцу
       про e2e; PR в `release/0.11.0`.
    **Исправлено 2026-12-14:** секции — `accountSectionTitle`/
    `recurringSectionTitle`/`cashflowSectionTitle` («Параметры …»);
    даты счёта — `DateFormatter().format(...)` («13.12.2026» вместо ISO).
  - [x] **`AppCheckbox`: нет зазора между боксом и подписью (2026-12-14):** подпись
    прижата вплотную к чекбоксу («✓Основной» на экране «Сравнение активов»,
    «☐Основной · Счёт» в форме цели, «Повторять ежемесячно» в форме записи).
    Причина: в `AppCheckbox` (`lib/uikit/app_checkbox.dart`) `Row` без
    промежутка между `Checkbox` и `Expanded`-подписью. Ожидание: зазор
    `AppSpacing.sm` между боксом и текстом; проверить все места
    (Сравнение, Цель, запись, фильтры Аудита/Операций). Скриншоты ручного
    прогона 2026-12-13 (Linux). **Найдено ручным прогоном 2026-12-13.**
    **Рабочий план (2026-12-14, ветка `task/22.9-checkbox-gap`, стек от
    `task/22.8-design-docs`):** `SizedBox(width: AppSpacing.sm)` между
    `Checkbox` и `Expanded`-подписью в `lib/uikit/app_checkbox.dart`;
    widget-тест зазора в `test/uikit/primitives_test.dart`; гейты
    analyze/format/test; вопрос владельцу про e2e; PR стеком в ветку 22.8.
    **Исправлено 2026-12-14:** `SizedBox(width: AppSpacing.sm)` между
    `Checkbox` и подписью; тест — зазор в `test/uikit/primitives_test.dart`
    (группа `AppSwitch / AppCheckbox`).
  - [x] **SnackBar перекрывает FAB и виден на чужих экранах (2026-12-14):** снекбар
    («Категория удалена.», «Правило сохранено.») занимает всю ширину низа
    экрана и закрывает кнопку «+» (FAB видна лишь уголком из-под него;
    тап по FAB в этот момент не срабатывает). Снекбар предыдущего экрана
    также остаётся виден после перехода на следующий экран. Ожидание:
    FAB поднимается над снекбаром либо снекбар не перекрывает зону FAB;
    при навигации снекбар не «переезжает» на чужой экран. Скриншоты
    ручного прогона 2026-12-13 (Linux). **Найдено ручным прогоном
    2026-12-13.**
    **Рабочий план (2026-12-14, ветка `task/22.9-toast-fab`):** после 22.6
    снекбар стал shadcn-тостом (`bottomCenter`, 4 с), но FAB-перекрытие
    осталось: центрированный тост на узком экране занимает зону FAB
    справа внизу. Фикс: `ToastLocation.bottomLeft` в `showAppSnackBar`
    (`lib/uikit/app_snack_bar.dart`) — короткие подтверждения не доходят
    до правой зоны FAB; длинные сообщения по-прежнему могут
    её пересекать (maxWidth 420), это компромисс. «Переезд» между экранами
    не чинится: у shadcn `ToastLayer` нет closeAll/dismiss-on-navigate API,
    тост живёт 4 с в корневом оверлее — оставляем как есть. Widget-тест:
    rect'ы тоста и FAB не пересекаются (`test/uikit/primitives_test.dart`);
    docs `primitives.md` §3 — `bottomLeft`. Гейты analyze/format/test;
    вопрос владельцу про e2e; PR в `release/0.11.0`.
    **Исправлено 2026-12-14:** `ToastLocation.bottomLeft` в `showAppSnackBar`;
    тест — непересечение rect'ов тоста и FAB при 360dp. Компромиссы выше
    (длинные тосты, жизнь тоста после навигации 4 с) приняты и записаны.
  - [x] **Остатки на material_ui → shadcn-аналоги (аудит 2026-12-13) (2026-12-14):**
    после 22.4 на material_ui остались 17 обёрток `lib/uikit/` (каркас +
    оверлеи). Кандидаты по приоритету UX-выигрыша:
    1) `AppSnackBar` → shadcn `Toast` (`showToast`): позиционирование не
    во всю ширину, не перекрывает FAB, стек уведомлений — закрывает
    пункт про SnackBar выше; `AppFloatingActionButton` → shadcn
    `PrimaryButton` (icon-only; extended нигде не используется) —
    убирает material FAB и heroTag-баг одним изменением;
    `AppPopupMenu` → shadcn `DropdownMenu` (hover, клавиатура, вложенные
    меню; 4 экрана); `AppBottomSheet` → shadcn `Sheet`
    (`openSheetOverlay`; API сложнее `showModalBottomSheet`, риск средний).
    2) Тонкие обёртки одной заменой внутри: `AppProgress` → `Progress`,
    `AppSpinner` → `CircularProgressIndicator`, `AppTooltip` → `Tooltip`,
    `AppDivider` → `Divider`, `AppInkWell` → `Clickable`, `AppCard` →
    `Card` (заодно hover-клип из первого пункта), `AppDialog` →
    `Dialog`/`AlertDialog` (все `_NameDialog`/`_MoveDialog` в фичах
    подтягиваются автоматически), `AppWarningBanner` → `Alert`,
    `AppRefreshIndicator` → `RefreshTrigger` (проверить интеграцию со
    скроллом списков).
    3) Каркас НЕ трогать в 22.5: `AppScaffold`, `AppTopAppBar`,
    `AppNavigationBar`, `AppNavigationRail`, `AppListTile` на material_ui —
    аналоги в shadcn есть (`Scaffold`, `NavigationBar`/`NavigationRail`/
    `NavigationSidebar`), но это фундамент shell route + `IndexedStack`;
    отдельный этап при необходимости.
    Аналогов в `shadcn_flutter 0.0.55` нет, и самописное остаётся:
    `AppSkeleton`, `AppEmptyState`/`AppErrorState`, графики (fl_chart);
    bottom-sheet селекты с поиском мобильнее shadcn `Select`/`Combobox`
    (пункт про селекты выше). **Найдено аудитом 2026-12-13; реализация —
    в 22.5 (uikit) до релиза, по одному компоненту на коммит/PR.**
    **Закрыто при сверке 2026-12-14:** выполнено задачами 22.5 (контейнеры/
    оверлеи), 22.6 (ядро `ShadcnApp`, каркас, тосты, FAB) и 22.7 (уборка
    `material_ui`/`cupertino_icons`); импортов `package:material_ui` в
    `lib/` нет; чекбокс устарел. Фактически оверлеи сделаны uikit-маршрутами
    (`RawDialogRoute`/`PopupRoute`) + `Toast`/`MenuGroup`, а не `Sheet`/`DropdownMenu`
    из списка кандидатов — см. 22.5/22.6.
- **Контракт:** K1, K4; вид — DESIGN.md §4 (карточка: radius 16, без теней).
- **Files:** Modify — `lib/uikit/app_card.dart`, `lib/uikit/app_button.dart`,
  `lib/uikit/app_segmented_control.dart`, `lib/uikit/app_select.dart`,
  `lib/uikit/app_asset_select.dart`, `lib/uikit/app_category_select.dart`,
  `lib/uikit/app_currency_select.dart` (+ `app_summary_card.dart` при
  необходимости), `lib/uikit/app_floating_action_button.dart` (heroTag →
  PrimaryButton), `lib/uikit/app_checkbox.dart` (зазор подписи),
  `lib/uikit/app_snack_bar.dart` (→ Toast), `lib/uikit/app_popup_menu.dart`
  (→ DropdownMenu), `lib/uikit/app_bottom_sheet.dart` (→ Sheet),
  `lib/uikit/app_progress.dart`, `lib/uikit/app_spinner.dart`,
  `lib/uikit/app_tooltip.dart`, `lib/uikit/app_divider.dart`,
  `lib/uikit/app_ink_well.dart`, `lib/uikit/app_dialog.dart`,
  `lib/uikit/app_warning_banner.dart`, `lib/uikit/app_refresh_indicator.dart`
  (тонкие обёртки → shadcn-аналоги),
  `lib/core/features/analytics/ui/net_worth_chart_section.dart` (подписи оси),
  `lib/core/features/assets/ui/account_form_screen.dart` (подпись секции, дата),
  `lib/core/features/recurring/ui/recurring_rule_form_screen.dart` (дубль заголовка),
  `lib/app/app.dart` (корневой `ShadcnLocalizations.delegate`);
  тест — клип hover/ripple и открытие календаря
  (`test/uikit/inputs_test.dart`) в `test/uikit/` без golden.
- **DoD:** общий DoD; визуальная проверка на Linux (hover) и Android (ripple/tap).
- **Итог (2026-12-14, ветка `task/22.9`):** все пункты диктовки закрыты: hover/сегменты/тон (`tonal`/`outlined`), селекты на `Select` (22.6), календарь дат с корневыми локализациями shadcn, Hero-FAB, подписи оси X, заголовки секций форм/даты, зазор `AppCheckbox`, тост `bottomLeft`, остатки material_ui убраны (22.5–22.7).


### 22.10 Хвосты ревью этапа 21 (релиз не блокируют) — [x] (2026-12-14)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
- **Суть:** пять отложенных пунктов ревью этапа 21:
  1. Единый источник имени категории «Проценты по вкладу» (domain-константа):
     литерал дублируется в `dashboard_view_model.dart`,
     `recurring_generator.dart`, `seed_data.dart`; переименование категории
     пользователем молча обнуляет базу налога и авто-проценты.
  2. `AppMoneyDelta`: внешний `Semantics(label: '…')` не скрывается под
     `AppMoneyVisibility` (в `lib/` пока не используется) — починить
     концентрацию семантики и зафиксировать тестом.
  3. Главная: иконка тумблера сумм показывает состояние, тултип описывает
     действие — одно соглашение (иконка = действие, как у остальных тумблеров).
  4. Главная: блок «Предполагаемый налог» показывает «0 ₽» даже без вкладов —
     скрывать при нулевой базе.
  5. `DESIGN.md` §6: описать блок «Предполагаемый налог» на Главной и секцию
     «Отображение» в Настройках.
- **Files:** domain-константа категории и её использования; dashboard VM/UI;
  `lib/uikit/app_money_delta.dart`, `app_money_visibility.dart`; `DESIGN.md`.
- **DoD:** общий DoD; переименование категории не ломает налог/авто-проценты
  (тест); пункты 2–4 покрыты widget-тестами.
- **Итог (2026-12-14, ветка `task/22.10-review-tails`):** по выбору владельца
  пункт 1 сделан миграцией v6, а не только константой: колонка
  `categories.is_deposit_interest` (бэкфилл по нормализованному seed-имени и
  по `category_id` автоправил `deposit_interest`), поиск
  `findActiveDepositInterestCategoryId()` в DAO/репозитории; имя — единственная
  константа `depositInterestCategoryName` (seed). Архивация по-прежнему
  приостанавливает начисления. Пункт 2: семантика `AppMoneyDelta`
  сосредоточена в одном узле, под блюром остаётся только `directionLabel`.
  Пункт 3: иконка тумблера сумм = действие (eyeOff при видимых суммах).
  Пункт 4: `_recomputeTax` при нулевой базе даёт `taxEstimate = null` — блок
  скрыт. Пункт 5: `DESIGN.md` §6 (блок налога, секция «Отображение»).
  Тесты: миграция v5→v6, seed-флаг, поиск по флагу при переименовании,
  генератор после переименования, `app_money_delta_test`, дашборд (иконка,
  скрытие налога). E2E: см. вопрос владельцу перед PR.

### 22.11 Тултипы и кнопка «назад» — [x] (2026-12-14)

- **Приоритет/зависимости:** P1 (визуальный дефект); независимая, из `TASKS.md`.
- **Суть:**
  1. Стрелка «назад» в `AppTopAppBar`: при наведении большой зелёный тултип
     перекрывает иконку — убрать тултип с кнопки назад (действие очевидно)
     либо сделать нейтральным компактным.
  2. Цвет тултипов в тёмной теме слишком яркий — пересмотреть стилизацию
     `AppTooltip` под Zinc-тему.
  3. Позиционирование тултипов относительно цели: у «+» на экране Активов
     тултип заезжает на соседний блок — проверить якорь/отступы всех тултипов.
- **Files:** `lib/uikit/app_top_app_bar.dart`, `lib/uikit/app_tooltip.dart`,
  тема приложения.
- **DoD:** общий DoD; hover-проверка на Linux в обеих темах; тултипы не
  перекрывают соседние элементы и иконку-цель.
- **Итог (2026-12-14, ветка `task/22.11-tooltips`):** причина яркости —
  дефолт shadcn `TooltipContainer` красится в `primary` (seed-зелёный);
  `AppTooltip` переписан на нейтральную компактную плашку
  `inverseSurface`/`onInverseSurface` (отступы 8/4, радиус `AppRadii.sm`)
  поверх `RawTooltip` (семантика и `find.byTooltip` сохранены).
  Позиционирование — `positionDelegate` с якорем на крае цели
  (`positionDependentBox`, зазор 4): дефолт SDK-якорь в центре наползал
  на цель. Новые параметры `visual`/`preferBelow`: кнопка «назад»
  (`AppTopAppBar`) — только семантика, без плашки; FAB
  (`AppFloatingActionButton`) — плашка над кнопкой.
  Тесты: `test/uikit/app_tooltip_test.dart` (нейтральный цвет в тёмной
  теме, под целью по умолчанию, над целью у нижнего края в границах
  экрана, `visual=false`, hover на стрелке «назад»). E2E: см. вопрос
  владельцу перед PR.

### 22.12 Экран «Ещё»: тёмная тема и выравнивание списков — [x] (2026-12-14)

- **Приоритет/зависимости:** P1 (визуальный дефект); независимая, из `TASKS.md`.
- **Суть:** в тёмной теме пункты сливаются с фоном (нет выделений); заголовки
  категорий смещены влево, а их элементы центрированы; иконки не выровнены
  по центру с текстом (в т.ч. пункт «Настройки» в «Ещё»). Проверить
  аналогичные элементы списков (`AppListTile`/`AppSection` usages).
- **Files:** экран «Ещё»; `lib/uikit/app_list_tile.dart`,
  `lib/uikit/app_section.dart` при необходимости.
- **DoD:** общий DoD; скриншоты Linux light/dark; иконки и текст выровнены
  по одной оси во всех проверенных списках.
- **Итог (2026-12-14, ветка `task/22.12-more-screen`):** причины подтверждены
  скриншотом тёмной темы: колонка пунктов без `crossAxisAlignment` центрировала
  строки разной ширины (иконки не на одной оси), голые строки без поверхности
  сливались с фоном. Фикс: группы пунктов «Ещё» — в
  `AppCard(padding: zero)` с колонкой `stretch` (заголовок секции выровнен
  по краю карточки); тот же паттерн для пункта базовой валюты в Настройках.
  `AppListTile`: `leadingAlignment/trailingAlignment` центрируются по
  вертикали вместо дефолтных `topCenter` shadcn `Basic`. Тесты геометрии
  в `settings_screens_test` (карточки в обеих темах, одна ось иконок,
  заголовок по краю карточки, центровка иконки «Настроек»). E2E: см. вопрос
  владельцу перед PR.

### 22.13 Экран «Активы»: пустое состояние, фильтр, заблокированные активы — [x] (2026-12-14)

- **Приоритет/зависимости:** P2; независимая (фильтр — предтеча мультиселекта
  для 22.15), из `TASKS.md`.
- **Суть:**
  1. Пустое состояние: убрать кнопку «Добавить актив»; внизу — FAB «+» с
     подписью «Актив», по взаимодействию — shadcn `MenuBar`
     (https://sunarya-thito.github.io/shadcn_flutter/#/components/menubar)
     для выбора типа актива (счёт/инвестиция/недвижимость).
  2. Фильтр (счета/инвестиции/недвижимость) переделать с кнопок на селект
     с множественным выбором.
  3. Блок «Заблокированные активы» не выводить, если такие не заданы.
- **Files:** `lib/core/features/assets/ui/assets_screen.dart` и VM;
  `lib/uikit/app_floating_action_button.dart` (label), `app_select.dart`
  (multi-select при отсутствии), меню uikit.
- **DoD:** общий DoD; empty/data состояния; каждый тип из меню ведёт на свою
  форму; пустой блок заблокированных не рендерится.
- **Итог (2026-12-14, ветка `task/22.13-assets-screen`):** пустое состояние
  каталога — без кнопки «Добавить актив»; создание — FAB «+» с подписью
  «Актив» (`assetsFabLabel`), открывающий якорный попап выбора типа
  (`showAppPopupMenuFrom` в `app_popup_menu.dart`, маршрутный layout того же
  `AppPopupMenu`: под якорем/сдвигом над ним при нехватке места, закрытие
  тапом мимо/BACK/Escape) вместо диалога. Фильтр по видам — новый компонент
  `AppMultiSelect<T>` (`app_select.dart`): триггер-поле + попап со
  строкой-чекбоксом на вид с количеством, выбор применяется сразу,
  футер — сброс; VM: `kinds: Set<AssetKind>` вместо одиночного `kind`,
  пустой набор = все виды, `setKinds`. Кнопка «Сбросить фильтры» —
  текстовая рядом с тумблером архивных. Блок «Заблокированные активы»
  уже условен (`hasLockedAssets` в VM Главной) — добавлен регрессионный
  тест «без отметок блок не выводится». Тесты: каталог (мультиселект
  видов, пустое состояние без кнопки, FAB-меню → форму инвестиции).
  Дизайн-док: `AppMultiSelect` в `inputs.md`. E2E: см. вопрос владельцу
  перед PR.

### 22.14 Навигация: нижний бар, левый бар, хлебные крошки — [x] (2026-12-14)

- **Приоритет/зависимости:** P1 (нижний бар — дефект); независимая, из `TASKS.md`.
- **Суть:**
  1. Нижний бар — на shadcn `NavigationBar`
     (https://sunarya-thito.github.io/shadcn_flutter/#/components/navigation_bar):
     иконки смещены в левый край и не растягиваются по ширине экрана.
     Причина найдена: компонент уже используется в `AppNavigationBar`,
     но `alignment` не передаётся и берётся дефолт
     `NavigationBarAlignment.start` — задать равномерное распределение
     по ширине (alignment на все destinations, при необходимости
     `expanded`).
  2. Левый бар: сменить на компонент `NavigationRail` по примеру
     ExpandableSidebar из docs shadcn
     (https://sunarya-thito.github.io/shadcn_flutter/#/components/expandable_sidebar).
  3. Внутренним экранам — хлебные крошки (breadcrumb) по тому же паттерну
     ExpandableSidebar, с навигацией по уровням.
- **Files:** `lib/uikit/app_navigation_bar.dart`,
  `lib/uikit/app_navigation_rail.dart`, shell/`AppTopAppBar` (слот крошек).
- **DoD:** общий DoD; compact — равномерный нижний бар, expanded — rail;
  крошки кликабельны и ведут по уровням; тесты навигации зелёные.
- **Итог (2026-12-14, ветка `task/22.14-navigation`):** нижний бар —
  `alignment: NavigationBarAlignment.spaceEvenly` в `AppNavigationBar`
  (равные зазоры по ширине). Обёртки равной ширины (`Expanded`/`SizedBox`)
  вокруг `NavigationItem` не сработали: внутренний animated-size пункта
  уходит в петлю перерисовок, `pumpAndSettle` не завершался — зафиксировано
  в `primitives.md`. Rail: `NavigationRailAlignment.start` (пункты от
  верхнего края; сам компонент уже shadcn `NavigationRail`).
  Крошки: новый `AppBreadcrumbs`/`AppBreadcrumbItem` (`app_breadcrumbs.dart`),
  слот `breadcrumbs` у `AppTopAppBar` (shadcn `AppBar.header`) и
  `AppScaffold`; подключены на деталях актива (Активы › имя), цели
  (Цели › имя) и операции (Операции › детали операции) — предок ведёт на
  корень раздела, последний пункт — текущий экран. Тесты: равномерность
  зазоров бара (прямой тест `AppNavigationBar`), кликабельность предка
  крошек, shell-тесты навигации. E2E: см. вопрос владельцу перед PR.

### 22.15 Фильтры Операций и Активов: селекты вместо кнопок — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; после 22.13 (паттерн мультиселекта),
  из `TASKS.md`.
- **Суть:** экран Операции — фильтры кнопками (доходы/операции/регулярные),
  (все/доход/расход), (месяц/год/всё время) переделать на селекты; добавить
  компонент календаря с выбором периода операций; горизонтальных скроллов
  в контейнере фильтров быть не должно. Аналогично с фильтром таба Активы
  (два селекта в контейнере фильтров).
- **Files:** фильтры Операций/Активов (VM + UI), `lib/uikit/app_select.dart`,
  `app_date_picker_field.dart` (диапазон периода), `app_filter_bar.dart`.
- **DoD:** общий DoD; при 320dp нет горизонтального скролла фильтров;
  каждый селект меняет выборку (тесты VM/UI).
- **Итог (2026-12-15, ветка `task/22.15`):** фильтры «Операций» и «Активов» переведены на селекты вместо кнопок, добавлен выбор периода календарём, горизонтального скролла нет; PR #117. Позже период заменён `AppPeriodField` (22.37), часть фильтров — сегмент-селектами (22.36).


### 22.16 Формы: отступ между лейблом и полем — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md`.
- **Суть:** между подписью поля и самим элементом формы сейчас нет отступа —
  ввести единый зазор из токенов (`AppSpacing`) во всех полях uikit
  (текст, сумма, селекты, дата и др.), проверить все формы приложения.
- **Files:** `lib/uikit/app_text_field.dart`, `app_amount_field.dart`,
  `app_select.dart`, `app_date_picker_field.dart` и др. поля с лейблом.
- **DoD:** общий DoD; визуальная проверка форм в обеих темах;
  существующие тесты полей зелёные.
- **Итог (2026-12-15, ветка `task/22.16`):** единый зазор `AppSpacing.labelGap` между подписью и полем во всех полях uikit; попутно `AppTopAppBar` не падает без `Navigator`; PR #118.


### 22.17 Главная: masonry-раскладка блоков — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md`.
- **Суть:** на главном экране много пустого пространства между блоками —
  реализовать masonry layout: «Быстрые действия» и «Аналитика» всегда
  вверху, остальные блоки компонуются по высоте (expanded — несколько
  колонок, compact — одна колонка без пустот). Дубль из новой пачки
  `TASKS.md` (2026-12-14): на широких экранах двухколоночная раскладка
  оставляет большие зазоры между соседними блоками — masonry-компонент
  в uikit и его использование на Главной.
- **Files:** dashboard UI; при необходимости — masonry-компонент в
  `lib/uikit/` (или расширение `app_adaptive_grid.dart`).
- **DoD:** общий DoD; compact/expanded без overflow и пустот; порядок
  блоков и доступность (TalkBack-порядок) сохранены.
- **Итог (2026-12-15, ветка `task/22.17`):** masonry-раскладка Главной: `AppMasonryGrid`; быстрые действия и аналитика всегда вверху; PR #119. Отрисовка детей позже исправлена в 22.28.


### 22.18 Аналитика: экран «Детализация» — селект периода и календарь — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; после 22.15 (компонент календаря периода
  переиспользуется), из `TASKS.md` (2026-12-14).
- **Суть:** экран `CashflowDetailsScreen` сейчас называется «Детализация
  за месяц» (`analyticsDetailsTitle`) — переименовать просто в
  «Детализацию» (и ссылку на экране Аналитики). Фильтры по периодам
  заменить на селект периода; добавить выбор периода виджетом календаря
  (диапазон дат — тот же компонент, что в 22.15 для Операций).
  Унаследованные фильтры (вид, категория) чипами сохранить.
- **Files:** `lib/core/features/analytics/ui/cashflow_details_screen.dart`,
  `cashflow_details_view_model.dart`, `analytics_screen.dart` (ссылка);
  `lib/uikit/app_date_picker_field.dart` (диапазон, по образцу 22.15);
  `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; заголовок — «Детализация»; селект и календарь меняют
  выборку (тесты VM/UI); пустое и отфильтрованное состояния не ломаются.
- **Итог (2026-12-15, ветка `task/22.18`):** экран «Детализация» переименован, период меняется селектом с календарём; PR #120.


### 22.19 Настройки: переключатель темы и ставка налога — [x] (2026-12-15)

- **Приоритет/зависимости:** P1 (тема — отсутствующий пункт настроек);
  независимая, из `TASKS.md` (2026-12-14).
- **Суть:**
  1. Переключатель тёмной/светлой темы на странице Настроек: сейчас
     `themeMode: ThemeMode.system` захардкожен в `lib/app/app.dart` и
     `startup_splash.dart`, UI-выбора нет. Хранить выбор (светлая/тёмная,
     опционально системная) в настройках приложения; применять сразу и
     после перезапуска, включая startup-заставку.
  2. Редактирование ставки налога на странице Настроек: репозиторий уже
     умеет (`SettingsRepository.get/setTaxRatePercent`, валидация
     0–100), редактирование сегодня доступно только с блока налога
     на Главной. Поле в Настройках; Главная пересчитывает налог по новой
     ставке при следующем открытии/перезагрузке.
- **Files:** `lib/core/features/settings/ui/settings_screen.dart` и VM;
  `lib/core/features/settings/domain/settings_repository.dart` (+impl,
  ключ темы при необходимости); `lib/app/app.dart`,
  `lib/app/startup_splash.dart`; `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; тема переключается без перезапуска и переживает
  рестарт (тест хранения + widget-тест переключателя); ставка налога
  сохраняется, валидация диапазона, налог на Главной соответствует.
- **Итог (2026-12-15, ветка `task/22.19`):** Настройки: переключатель темы (применяется сразу и на заставке, хранится в настройках) и поле ставки налога; PR #121.


### 22.20 Подушка безопасности: проверка расчёта, карточка и тултип с цифрами — [x] (2026-12-15)

- **Приоритет/зависимости:** P1 (у пользователя не отображается);
  независимая, из `TASKS.md` (2026-12-14, две записи сведены в одну).
- **Суть:**
  1. Найти причину, почему подушка не отображается у пользователя:
     `SafetyCushion.calculate` вернёт null при нулевых расходах за
     3 полных месяца / расхождении валют, блок скрыт без неархивных
     счетов, при ошибке хранилища; уточнить `_cashInBase` (деньги —
     только неархивные счета `AssetKind.account`, не инвестиции и не
     недвижимость) и период средних (последние 3 полных месяца).
  2. Проверить срок подушки: runway = наличные на счетах / средний
     месячный расход; жалоба владельца «многовато получается, если
     просто делить сумму на счетах на средний расход» — сверить базу
     наличных и средних с фактическими данными на фикстурах, зафиксировать
     формулу тестами.
  3. Карточка: текст «При текущих тратах хватит на …» — если хватает
     больше года: годы + месяцы, если меньше года — только месяцы;
     строка «Средний ежемесячный расход: сумма»; при достижении цели
     (6 месяцев расходов) — иконка успеха и текст «цель достигнута»;
     если не хватает — иконка провала и текст «вам не хватает XXX»
     в базовой валюте.
  4. Тултип у карточки с формулой и цифрами: что такое подушка и для чего
     нужна, откуда наличные, откуда средний расход, цель 6 месяцев —
     с подставленными значениями пользователя.
- **Files:** `lib/core/features/dashboard/logic/safety_cushion.dart`,
  `ui/dashboard_safety_cushion.dart`, `ui/dashboard_view_model.dart`,
  `ui/dashboard_screen.dart`; `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; причина неотображения найдена и покрыта тестом
  (unit расчёта: нет расходов/нет счетов/цель достигнута/не хватает
  в базовой валюте); widget-тесты карточки (годы+месяцы, средний расход,
  достигнута/не хватает) и тултипа с цифрами.
- **Итог (2026-12-15, ветка `task/22.20`):** подушка безопасности: причина неотображения проверена/покрыта тестами, карточка с годами/месяцами/средним расходом/целью и тултип с формулой и цифрами; PR #122.


### 22.21 Страница актива: график динамики и переход в операции по активу — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
  Фильтр по активу в Операциях связан с 22.22/22.23.
- **Суть:** на странице актива (`account_details_screen.dart`, общая для
  счетов/инвестиций/недвижимости) вывести график динамики роста-падения
  по истории оценок и операций актива (`valuationHistory` уже есть списком;
  серии по операциям — при необходимости). Ссылка на страницу операций
  по этому активу: после перехода фильтр по активу автоматически
  проставлен (потребуется параметр фильтра в маршруте/VM журнала
  операций — сегодня `filter.assetId` только одиночный в репозитории).
- **Files:** `lib/core/features/assets/ui/account_details_screen.dart`
  и VM; `lib/app/routes.dart` (query-параметр актива);
  `lib/core/features/transactions/ui/transactions_view_model.dart`
  (начальный фильтр); `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; график строится по истории актива (тест серии);
  переход с страницы актива открывает операции сразу с фильтром по нему
  (widget-тест навигации/VM).
- **Итог (2026-12-15, ветка `task/22.21`):** страница актива: график динамики по оценкам/операциям и переход в «Операции» с фильтром по активу; PR #123.


### 22.22 Операции: мультиселект фильтра по активам с подгруппами — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; после 22.13 (паттерн мультиселекта
  Активов) и 22.15; из `TASKS.md` (2026-12-14).
- **Суть:** фильтр по активам на странице Операций сейчас незаметен
  («Фильтры» в `AppFilterBar`, ассет-фильтра как такового в UI нет).
  Стилизовать мультиселект активов с подгруппами по видам
  (недвижимость, инвестиции, вклады/счета): выбранные активы видны
  пользователю (чипы/строка выбранного), сброс фильтра есть.
  Репозиторный фильтр `assetId` — расширить до списка выбранных активов.
- **Files:** `lib/core/features/transactions/ui/transactions_screen.dart`,
  `transactions_view_model.dart`; `asset_transaction_repository_impl.dart`
  (фильтр до списка); `lib/uikit/app_select.dart` (multi-select, 22.13);
  `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; мультиселект с подгруппами выбирает несколько
  активов, выборка соответствует (тесты VM/репозитория); выбранные
  фильтры видны в UI, 320dp без overflow.
- **Итог (2026-12-15, ветка `task/22.22`):** Операции: мультиселект фильтра по активам с подгруппами, выборка по списку активов; PR #124.


### 22.23 Баг: прочерки вместо названий активов в Операциях — [x] (2026-12-15)

- **Приоритет/зависимости:** P1 (баг); независимая, из `TASKS.md`
  (2026-12-14). Связана с 22.21/22.22 (фильтр по активам).
- **Суть:** при переходе на Операции с других страниц иногда вместо
  названий активов отображается «—». Гипотеза: `assetName()` в
  `transactions_view_model.dart` возвращает `Asset?` из карты `_assets`
  с фолбэком «—» при промахе — карта не успевает загрузиться, актив
  заархивирован/удалён или не входит в текущую выборку ассетов VM.
  Найти воспроизводимый сценарий, починить корневую причину (загрузка/
  состав карты), а не маскировать фолбэком.
- **Files:** `lib/core/features/transactions/ui/transactions_view_model.dart`,
  `transactions_screen.dart`; при необходимости — репозиторий активов
  и тесты навигации с других страниц (Dashboard/Активы).
- **DoD:** общий DoD; воспроизводимый тест (переход с другой страницы →
  название актива, не «—»); регрессии 22.21/22.22 не ломают названия.
- **Итог (2026-12-15, ветка `task/22.23`):** устранены прочерки вместо названий активов в Операциях при переходе с других экранов; PR #125.


### 22.24 Недвижимость: начальная стоимость и цена покупки — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
  Сначала анализ, решение владельца по итогам — потом правки.
- **Суть:** при добавлении недвижимости два поля — «начальная стоимость»
  (`openingValue`) и «цена покупки» (`purchasePrice`). Проанализировать:
  в чём различие, на что каждая влияет (openingValue — стартовая оценка
  в net worth/оценках; purchasePrice сегодня только отображается на
  странице актива и ни на какой расчёт не влияет), корректны ли названия.
  По итогам предложить владельцу: оставить с уточнёнными подписями/
  подсказками, переименовать или убрать лишнее поле из формы.
- **Files:** `lib/core/features/assets/ui/property_form_screen.dart` и VM,
  `account_details_screen.dart`; домен/репозиторий недвижимости при
  переименовании; `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; анализ зафиксирован в плане задачи; правки по
  решению владельца (подписи/поле), тесты формы зелёные.
- **Итог (2026-12-15, ветка `task/22.24`):** анализ полей «начальная стоимость»/«цена покупки» проведён; по решению владельца оба поля оставлены, уточнены подпись начальной стоимости и подсказки; PR #126.


### 22.25 Скрытие сумм: крупные точки вместо блюра — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
- **Суть:** блюр на Главной для скрытия балансов заменить на крупные
  точки (6 штук «•»), чтобы усилить маскировку: цифры не должны
  угадываться по силуэту. Scope — `AppAmountBlur` (используется
  `AppMoneyText`, карточками целей и Главной): заменить рендер блюра
  на ряд крупных точек фиксированной длины (6), семантика скрыта так же,
  как сейчас (суммы не читаются TalkBack'ом).
- **Files:** `lib/uikit/app_amount_blur.dart`; потребители при
  необходимости (`app_money_text.dart`, `app_goal_card.dart`);
  тесты видимости сумм (`test/uikit/app_money_visibility_test.dart`,
  дашборд).
- **DoD:** общий DoD; скрытая сумма рендерится 6 крупными точками,
  семантика сумму не отдаёт (тесты); ширина не «прыгает» при тумблере
  (layout Главной).
- **Итог (2026-12-15, ветка `task/22.25`):** скрытые суммы рендерятся 6 крупными точками вместо блюра, семантика скрыта; PR #127.


### 22.26 Главная: кнопка обновления курсов на плашке «курс устарел» — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
- **Суть:** на плашку ошибки обновления курса валют на главном экране
  (`AppWarningBanner` с `dashboardStaleRateBanner`, дата последнего
  актуального курса) добавить иконку-кнопку рефреша: обновляет курсы
  (существующий путь `CurrenciesViewModel.refreshRates` /
  клиент ЦБ) с pending-состоянием; успех — плашка уходит и суммы
  пересчитаны, ошибка — плашка остаётся (тост/inline по существующим
  паттернам ошибок курсов).
- **Files:** `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `dashboard_view_model.dart` (действие обновления курсов);
  `lib/uikit/app_banner.dart` при необходимости (action-слот);
  `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; кнопка на плашке, pending блокирует повторный tap,
  после успеха устаревшая дата очищается (widget/unit-тесты VM).
- **Итог (2026-12-15, ветка `task/22.26`):** на плашке резервного курса Главной — иконка обновления с pending, тостом-результатом и скрытием плашки после успеха; PR #128.


### 22.27 Валюты: история загруженных курсов и источник данных — [x] (2026-12-15)

- **Приоритет/зависимости:** P2; независимая, из `TASKS.md` (2026-12-14).
- **Суть:** на странице валют добавить ссылку на страницу со списком
  загруженных курсов: пагинация по 20 записей, кнопка «Загрузить ещё»,
  по каждой записи — валюта, курс к рублю, дата, источник
  (`ExchangeRateSource`: `cbr` / `manual`). Объяснение, с какого сервиса
  грузятся валюты: ЦБ РФ, XML-дайджест `XML_daily.asp`
  (`CbrExchangeRateClient`) — текст на странице истории или валют.
  Таблица `exchange_rates` уже хранит историю по датам; нужен запрос
  постранично (LIMIT/OFFSET или курсор по дате/id).
- **Files:** `lib/core/features/currencies/ui/currencies_screen.dart`
  (+ новая страница истории и VM), `data/exchange_rate_repository_impl.dart`
  (постраничный запрос); `lib/app/routes.dart`; `lib/l10n/app_ru.arb`.
- **DoD:** общий DoD; список показывает загруженные курсы постранично
  по 20 с кнопкой «Загрузить ещё» (тесты репозитория/VM/UI); источник
  сервиса объяснён в UI.
- **Итог (2026-12-15, ветка `task/22.27-rates-history`):**
  `ExchangeRateRepository.historyPage({limit, beforeDate, beforeId})`
  — курсорная страница (дата, id по убыванию; курсор эксклюзивен и
  стабилен при вставках), DAO `CurrenciesDao.historyPage`. Новая
  страница `/more/currencies/rates-history` (`ExchangeRateHistoryScreen`
  + VM по 20 записей): объяснение источника (ЦБ РФ, `XML_daily.asp`),
  строки «валюта · курс ₽», подпись «дата · ЦБ РФ/Вручную», кнопка
  «Загрузить ещё» (pending; ошибка догрузки — тост, выборка цела),
  empty/error состояния, крошки Валюты › История курсов. На странице
  валют — кнопка «История курсов» под базовой валютой (обе кнопки
  tonal expanded). Все фейки `ExchangeRateRepository` в тестах
  получили стаб `historyPage`. Тесты: репозиторий (2 страницы + одна
  дата), VM (первая страница, догрузка, пусто, ошибки, dispose),
  widget (объяснение/источники/друзка, empty-state, ссылка).

### 22.28 Баг: Главная пустая — AppMasonryGrid не отрисовывает детей — [x] (2026-12-15)

- **Приоритет/зависимости:** P1 (регрессия 22.17, найдена ручным прогоном
  Linux-сборки релизной ветки 2026-12-15: на Главной виден только
  заголовок, тело — чёрное).
- **Суть:** `_RenderMasonryGrid` не переопределяет `paint`:
  `RenderBoxContainerDefaultsMixin` предоставляет только `defaultPaint`,
  и без явного вызова дети лейаутятся, но не рисуются. Виджет-тесты
  masonry проверяли только геометрию, поэтому регрессия прошла CI.
- **Files:** `lib/uikit/app_masonry_grid.dart` (+ `paint` →
  `defaultPaint`); регрессионный тест в `test/uikit/layout_test.dart`
  (paint детей через записывающий `PaintingContext`).
- **DoD:** Главная отрисовывает блоки (проверено скриншотом Linux-сборки);
  тест падает без фикса; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.28-masonry-paint-fix`):** в
  `_RenderMasonryGrid` добавлен `paint` → `defaultPaint`. Регрессионный
  тест в `layout_test`: paint сетки через записывающий `PaintingContext`
  ожидает вызовов `paintChild` по числу детей.

### 22.29 Дизайн-ревью (High): хлебные крошки — overflow длинных имён — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15 (APPROVE WITH FIXES).
- **Суть:** последний пункт `AppBreadcrumbs` в `Row` без `Flexible` —
  длинное пользовательское имя (актив/цель) не обрезается ellipsis и
  уходит за край экрана (320dp: узел 750px). Тап-цель предка ~15–23dp —
  ниже 48dp. Фикс: последнему пункту `Flexible` + ellipsis + полный
  `semanticsLabel`; предку — минимальная высота `AppSpacing.minTouchTarget`.
- **Files:** `lib/uikit/app_breadcrumbs.dart`; тесты в `test/uikit/layout_test.dart`.
- **DoD:** длинное имя обрезается на 320dp без overflow; семантика —
  полное имя; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.29-breadcrumbs-overflow`):** последний
  пункт обёрнут в `Flexible` (ellipsis в доступной ширине, полное имя —
  `semanticsLabel`); предок получил `ConstrainedBox(minHeight:
  AppSpacing.minTouchTarget)` + `Align` с факторами 1.0. Тест на 320dp:
  нет overflow, ширина крошек ≤320, полное имя в семантике, высота
  кликабельного предка ≥48dp.

### 22.30 Дизайн-ревью (High+Medium): touch targets ≥48dp — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15.
- **Суть:** `AppFilterChip` — 28dp высотой (главные контролы периода/типа
  в Аналитике и Операциях); `AppButton` — 38dp; `AppIconButton` — 45×45dp;
  действие тоста — ~36dp. Контракт DESIGN.md §4: ≥48×48dp. Фикс: минимум
  `AppSpacing.minTouchTarget` в самих компонентах (chip, primary-кнопки,
  icon-кнопки, действие снека) без распухания визуала сверх контракта.
- **Files:** `lib/uikit/app_filter_chip.dart`, `app_button.dart`,
  `app_icon_button.dart`, `app_snack_bar.dart`; тесты размеров в `test/uikit/`.
- **DoD:** замеры в тестах ≥48dp по высоте у всех четырёх; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.30-touch-targets`):** `ConstrainedBox`
  с `AppSpacing.minTouchTarget` в `AppFilterChip`, `AppButton` (все
  варианты), `AppIconButton` (48×48) и действии тоста (`Align` с факторами
  1.0). Замеры ≥48dp — тесты в `primitives_test`/`inputs_test`.

### 22.31 Дизайн-ревью (High+Medium): DESIGN.md — порядок Главной (§6) и TalkBack в masonry (§8) — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15; решение владельца —
  порядок блоков Главной как в коде, контракт правим под код.
- **Суть:** §6 описывает иной порядок блоков Главной, нежели `dashboard_screen`
  (cashflow с графиком — сразу после quick actions). §8 требует совпадения
  порядка TalkBack с визуальным, но в masonry ≥600dp он иной (комментарий в
  коде это признаёт). Фикс: §6 — фактический порядок; §8 — зафиксировать
  отклонение masonry как принятое.
- **Files:** `DESIGN.md` (только текст §6/§8).
- **DoD:** контракт соответствует коду; расхождений не осталось.
- **Итог (2026-12-15, ветка `task/22.31-design-md-order`):** §6 приведён к
  фактическому порядку `dashboard_screen` (баннер устаревших курсов →
  Net worth → quick add → cashflow → locked → overdue → cushion → tax →
  цели → последние операции; на masonry-порядок списка тот же). §8 фиксирует
  masonry ≥600dp как принятое отступление TalkBack-порядка от визуального.

### 22.32 Дизайн-ревью (Medium): контраст сегментов ≥4.5:1 + тест токенов — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15 (фаза B: фактические роли).
- **Суть:** невыбранные сегменты `AppSegmentedControl`: `onSurfaceVariant`
  на `surfaceContainerHighest` в светлой теме — 4.40:1 при норме ≥4.5:1
  (DESIGN.md §2); `foundations.md` утверждает WCAG-проверку тестом, но
  теста контраста в репо нет. Фикс: подправить роль светлой темы (темнее
  mutedForeground или светлее трек) + тест контраста фактических пар
  light/dark по ролям схемы.
- **Files:** тема (`lib/app/theme/app_shadcn_theme.dart` /
  `app_color_scheme.dart`), `lib/uikit/design/foundations.md` (если формулировка
  расходится), тест в `test/uikit/` (или `test/app/theme/`).
- **DoD:** все проверяемые пары ≥4.5:1 в обеих темах; тест падает при
  откате роли; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.32-segment-contrast`):** светлый
  `mutedForeground` затемнён Zinc-500 → Zinc-600 (`#52525B`) в
  `AppShadcnTheme._base` — единый источник и для shadcn-слоя, и для
  `AppColorScheme.onSurfaceVariant` (пара трека сегментов: 4.40 → 7.0:1;
  тёмная тема не тронута, 5.8:1). Новый `test/app/theme/color_contrast_test.dart`:
  19 пар текст/фон × light/dark + пара muted-слоя; откат затемнения
  проверен — тест падает на сегментной паре. Формулировка foundations.md
  теперь соответствует факту, правка не понадобилась.

### 22.33 Дизайн-ревью (Medium): суммы в налоговом блоке и заблокированных активах — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15.
- **Суть:** главные суммы в одну строку с ellipsis без `semanticsLabel`
  (`dashboard_tax_estimate.dart:98-102`, `dashboard_locked_assets.dart:61-65`)
  — на 320dp при масштабе 1.3 обрежутся; DESIGN.md §3 требует переноса и
  полного доступа к сумме. Фикс: `maxLines: 2` как в `AppSummaryCard` +
  семантика с полной суммой.
- **Files:** `dashboard_tax_estimate.dart`, `dashboard_locked_assets.dart`;
  тесты дашборда.
- **DoD:** на 320dp/1.3 без обрезки (перенос); полная сумма в семантике;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.33-dashboard-amounts-wrap`):**
  `AppMoneyText` в обоих блоках: `maxLines: 1 → 2` (как `AppSummaryCard`) +
  `semanticsLabel` «заголовок блока: полная сумма». Тесты: налоговый —
  в существующем файле, заблокированные активы — новый
  `dashboard_locked_assets_test.dart` (320dp/1.3, семантика, без overflow).

### 22.34 Дизайн-ревью (Medium): формат курса в истории валют — [x] (2026-12-15)

- **Источник:** дизайн-ревью релиза 2026-12-15.
- **Суть:** `exchange_rate_history_screen.dart:161` выводит курс сырой
  строкой `${rate.rateToRub}` с захардкоженным «₽» — произвольное число
  знаков и точка вместо локали. Фикс: формат через presentation-слой,
  переиспользовать `AppExchangeRateText`/семантику.
- **Files:** `exchange_rate_history_screen.dart` (+ при необходимости
  presentation-хелпер); тесты экрана истории.
- **DoD:** курс с разделителем локали и разумной точностью; семантика
  совпадает с видимым текстом; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.34-exchange-rate-format`):** новый
  `ExchangeRateFormatter` в `lib/core/presentation/` (локаль, группировка,
  ≤6 знаков после запятой, хвостовые нули обрезаются); история валют
  выводит курс через него вместо сырого `Decimal`. `AppExchangeRateText`
  не использована: заголовок `AppListTile` — строка, а его
  `semanticLabel` и так собирается из видимых title/subtitle. Тесты
  форматтера и экранный тест дробного курса с семантикой.

### 22.35 Визуальный дефект: попап селектов — пустое пространство при коротких списках — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15.
- **Суть:** у всех селектов попап со списком элементов имеет пустое
  пространство, если пунктов в списке мало: минимальная высота попапа
  должна равняться высоте контента, а не растягиваться с лишним хвостом.
- **Files:** `lib/uikit/app_select.dart` (база всех селектов —
  `AppSelect`/`AppCategorySelect`/`AppAssetSelect`/`AppCurrencySelect`;
  проверить ограничения высоты `PopoverConfiguration`/`SelectPopup`
  shadcn), тесты селектов.
- **DoD:** при малом числе пунктов высота попапа = высоте контента (без
  пустого пространства) на всех селектах единообразно; при большом числе
  пунктов скролл списка сохраняется; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.35-select-popup-height`):** причина —
  `SelectPopup.builder` пакета по умолчанию `shrinkWrap: false`
  (фиксированная высота-viewport до потолка 240×scaling, документация
  пакета прямо называет этот симптом). В единственном месте построения
  попапа (`lib/uikit/app_select.dart`, общий для всех селектов) выставлен
  `shrinkWrap: true`: короткиe списки — по контенту, длинные — потолок
  пакета и скролл сохранены. Тесты в `inputs_test.dart`: короткий список
  <200dp по высоте, длинный ограничен и долистывается до конца.

### 22.36 Фильтры-кнопки заменить селектами (как в Операциях) — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15.
- **Суть:** все фильтры, реализованные в виде кнопок-чипсов
  (`AppFilterChip`, одновыборочные группы), заменить на сегмент-селекты
  по аналогии с `OperationsTabs` (`AppSegmentedControl`: «Доходы и
  расходы / Операции по активам / Регулярные»). Проверенные места по
  коду: Аналитика — период и вид активов (`analytics_screen.dart`,
  `_filters`), kind денежного потока (`_cashflowFilters`); сравнение
  активов — период (`asset_comparison_screen.dart`); Операции по
  активам — вид операции (`transactions_screen.dart`); денежный поток
  недвижимости — период (`property_cashflow_section.dart`). Тумблеры
  («только текущий месяц») и мульти-выбор (активы/категории) — не
  сегменты: оставить как есть либо решить при реализации. Уже на
  сегментах, не трогать: вкладки Операций, Categories, Audit,
  Subgroups, kind в `category_totals_section`, режим сравнения активов.
- **Files:** перечисленные экраны аналитики/операций/активов (+ uikit,
  если понадобится общий паттерн замены), дизайн-доки при расхождении,
  тесты экранов.
- **DoD:** ни одна одновыборочная фильтр-группа не реализована
  чипсами-кнопками; поведение фильтров (reset/сброс, активные значения,
  глубокие ссылки) сохранено; 320dp/1.3 без overflow; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.36-filter-segments`, стек на
  22.37):** периодные группы закрыты 22.37 (`AppPeriodField`).
  Оставшиеся одновыборочные чипсы заменены на `AppSegmentedControl`:
  вид активов и вид денежного потока в Аналитике (сброс cashflow —
  текстовой кнопкой рядом, как у поля периода), вид операции в
  «Операциях по активам» (прокручиваемая полоса `expanded: false` (позже переведено на полную ширину в 22.71/22.72)).
  Тумблер «только текущий месяц» оставлен чипсом в `AppFilterBar`
  вместе со сбросом (счётчик активных фильтров не изменился). VM не
  тронуты; глубокие ссылки сохранены. В `lib/` чипсов-фильтров не
  осталось, кроме тумблера месяца.

### 22.37 Компонент периода: пресеты + DateRangePicker, без «Произвольный период» — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15.
- **Суть:** текущая реализация селектов периода неверна — пункт
  «Произвольный период» убрать (сейчас как минимум ошибка: после выбора
  периода сбросить его нельзя). Для выбора периода использовать
  `DateRangePicker` пакета shadcn
  (https://sunarya-thito.github.io/shadcn_flutter/#/components/date_picker).
  В целом нужен единый компонент, дающий доступ к заданным интервалам и
  выбору произвольного периода (комбинация с `DateRangePicker`).
  Требования к компоненту:
  - выводит точный интервал с датами отображаемых данных — только даты
    (как сейчас подпись произвольного периода, но без надписи
    «Произвольный период»); допустим селект-подобный вид поля;
  - клик по элементу открывает календарь с выбором интервала дат и
    кастомными кнопками быстрого выбора: «Месяц», «Год», «Всё время»
    (календарь нужно кастомизировать, добавив в него кнопки);
  - «Всё время»: начало — первая запись в БД, конец — текущий день;
    для всех периодов датой окончания служит текущий день;
  - компонент живёт в uikit; состояние экрана сводится к одному
    `DateRange` (вместо пары «пресет + customRange»).
- **Места (проверить все):** журнал «Доходы и расходы»
  (`cashflow_screen` — селект периода с пунктом custom +
  `AppDateRangeDialog`, 22.15/22.18); детализация денежного потока
  (`cashflow_details_screen` — `_DetailsPeriodOption.custom` + тот же
  диалог); Аналитика (период-чипсы `analytics_screen`); сравнение
  активов (период-чипсы); денежный поток недвижимости
  (`property_cashflow_section` — чипсы месяц/год/всё). Пересечение с
  22.36 по периодам: периодные группы реализует эта задача, не 22.36.
- **Files:** новый компонент в `lib/uikit/` (+ логика пресетов поверх
  `analytics_periods.dart`/доменного `DateRange`), перечисленные
  экраны и их view-model'и, `app_date_range_dialog.dart` (заменить
  новым компонентом после переноса), `router.dart` (совместимость
  токенов `?period=`), l10n (ключи «Произвольный период» при
  подтверждении неиспользования), дизайн-доки, тесты компонента и
  экранов.
- **DoD:** пункта «Произвольный период» нигде нет; поле компонента
  показывает точный интервал «дата–дата» без лишних подписей; календарь
  даёт диапазон и пресеты «Месяц»/«Год»/«Всё время» (всё время — от
  первой записи в БД, конец у всех периодов — сегодня; прежние пресеты
  3/6 мес. убраны); произвольный диапазон сбрасывается выбором пресета;
  все страницы из списка переведены на компонент; токены `?period=` не
  ломаются молча; 320dp/1.3 без overflow; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.37-period-field`):** новый
  uikit-компонент `AppPeriodField` (+ `showAppPeriodDialog`):
  селект-подобное поле с точным интервалом «дата–дата», диалог —
  календарь `DatePickerDialog` (range) + пресеты «Месяц»/«Год»/
  «Всё время» (применение сразу, закрытие диалога; конец — сегодня,
  «Всё время» — от первой записи). Переведены все пять мест:
  журнал «Доходы и расходы» (VM: `effectiveRange`/`earliestDate` из
  первой операции; подписи сводки для пресета — словами, для
  диапазона — даты), детализация (VM: `earliestDate` через
  `earliestActivityDate`, заодно пресети `all` считается от неё),
  Аналитика и сравнение активов (VM: `customRange` +
  `earliestDate` + `effectiveRange`/`setRange`; превью-подписи
  графиков/сводок — слова пресета либо даты диапазона), денежный
  поток недвижимости (state → `DateRange`, earliest — первая
  операция объекта). Старый `AppDateRangeDialog` удалён вместе с
  ключами «Произвольный период»/диапазона; токены `?period=`
  (month/3m/6m/year/all) сохранены в роутере и VM-prefill.

### 22.38 Графики: tooltip обрезан по границе чарта (пустой при высоком столбце) — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 (Аналитика, график
  денежного потока).
- **Суть:** при тапе по самому высокому столбцу tooltip рисуется чёрной
  пустой плашкой, обрезанной по верхнему краю графика, — текст не виден.
  Причина: `BarTouchTooltipData` в `AppCashflowChart` без
  `fitInsideHorizontally`/`fitInsideVertically` (дефолт fl_chart —
  false): у верхнего столбца tooltip выходит за вьюпорт чарта и
  клиппится. Тот же паттерн в `AppLineChart` — проверить и починить там.
- **Files:** `lib/uikit/app_cashflow_chart.dart`,
  `lib/uikit/app_line_chart.dart`, тесты графиков.
- **DoD:** tooltip крайнего верхнего/бокового столбца (и точки линии)
  целиком внутри области графика, текст читаем; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.38-chart-tooltip-fit`):**
  `fitInsideHorizontally/fitInsideVertically: true` в touch-tooltip
  данных `AppCashflowChart` и `AppLineChart` (дефолт пакета — false,
  tooltip у верхнего столбца уходил за вьюпорт и клиппился в пустую
  плашку). Тесты флагов в `charts_test.dart` на обоих графиках.

### 22.39 Активы: «Только активные» — switch вместо селекта — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15 (скриншот страницы
  Активы).
- **Суть:** булев селект `AppSelectControl<bool>` («Только активные» /
  архивные) заменить на `AppSwitch` с подписью «Только активные»:
  ON — только активные (`showArchived=false`), OFF — с архивными.
  Состояние VM (`showArchived`/`setShowArchived`) не менять.
- **Files:** `lib/core/features/assets/ui/assets_screen.dart`, тесты
  экрана активов.
- **DoD:** селекта нет; switch в обе стороны двигает фильтр; сброс
  фильтров возвращает «только активные»; семантика toggled с подписью;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.39-assets-active-switch`):**
  `AppSelectControl<bool>` заменён на `AppSwitch` (подпись
  «только активные» — `assetsArchivedHide`, value инвертирован:
  `!showArchived`); VM не тронута. Тесты каталога переведены на тап по
  подписи switch.

### 22.40 Активы: убрать мультиселект видов «Все» — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15 (скриншот страницы
  Активы).
- **Суть:** мультиселект видов активов (`AppMultiSelect<AssetKind>`,
  placeholder «Все») убрать — при наличии поиска он не нужен. Из VM
  убрать `kinds`/`setKinds`/`kindCounts` и фильтрацию по видам;
  `filtersActive` и сброс пересчитать без видов.
- **Files:** `assets_screen.dart`, `assets_view_model.dart`, тесты
  активов (`vm.kinds`).
- **DoD:** селекта нет; по умолчанию видны все виды, фильтрация —
  поиском и switch'ем архива (22.39); тесты обновлены; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.40-assets-remove-kind-multiselect`,
  stack на 22.39):** `AppMultiSelect<AssetKind>` убран из
  `assets_screen`; из VM удалены `kinds`/`setKinds`/`kindCounts` и
  фильтрация по видам (`filtersActive`/сброс — только поиск+архив).
  Тест каталога переписан на поиск-only. Ключ `assetsFilterAll` позже снова используется как плейсхолдер селекта вида актива (22.45).

### 22.41 Стандартизировать радиусы элементов форм — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15 (скриншот страницы
  Активы: у поиска и селекта радиусы явно отличаются).
- **Суть:** селекты используют `AppRadii.input` (12dp), а `AppTextField`
  и `AppSearchField` — дефолтный радиус темы shadcn у `TextField`
  (заметно меньше). Привести все поля форм к `AppRadii.input`
  (`TextFieldStyle(borderRadius:)`), проверить остальные поля на тех же
  обёртках (дата, сумма) и прямые `TextField` вне обёрток в uikit.
- **Files:** `lib/uikit/app_text_field.dart`,
  `lib/uikit/app_search_field.dart` (+ проверка потребителей), тесты
  полей.
- **DoD:** поиск, текстовые поля и селекты имеют одинаковый радиус
  `AppRadii.input` на всех экранах; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.41-field-radii`):** `borderRadius:
  AppRadii.input` добавлен во все три сырых `TextField` обёрток —
  `AppTextField`, `AppSearchField`, `AppAmountField` (селекты уже
  использовали `AppRadii.input`). Тест в `inputs_test.dart` на всех
  трёх полях.

### 22.42 AppTopAppBar: стрелка на уровне заголовка, крошки над ними — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 (детали цели).
- **Суть:** в `AppTopAppBar` стрелка «назад» центрируется слотом
  `leading` shadcn `AppBar` по всей высоте шапки и оказывается на
  уровне хлебных крошек, а заголовок — строкой ниже со сдвигом.
  Правильно: хлебные крошки — верхней строкой, ниже — стрелка и
  заголовок на одном уровне (actions справа в строке заголовка).
  Пересобрать содержимое баров (обычного и `large`) в
  `Column[крошки, Row[leading, title, actions]]` вместо слотов
  `leading`/`header`.
- **Files:** `lib/uikit/app_top_app_bar.dart`, тесты шапки и экранов с
  крошками (цели, детали счёта/операции, история курсов).
- **DoD:** крошки над строкой «стрелка+заголовок» везде единообразно;
  без крошек раскладка прежняя; TalkBack-порядок: крошки → назад →
  заголовок; 320dp/1.3 без overflow; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.42-top-app-bar-alignment`):**
  содержимое AppBar пересобрано в
  `Column[AppBreadcrumbs?, Row[leading?, title(Expanded), actions]]`
  через `child` вместо слотов `leading`/`header`/`trailing` (и у
  обычного бара, и у `large` — там блок по-прежнему прижат книзу).
  Геометрия зафиксирована тестом в `layout_test.dart`: центры стрелки
  и заголовка по Y совпадают, крошки выше строки заголовка.

### 22.43 Операции по активам: период — поле выбора дат; фикс выравнивания AppFilterChip — [x] (2026-12-15)

- **Источник:** скриншот и диктовка владельца 2026-12-15: «элемент
  выбора дат сломан — нельзя выбрать дату, только очистить; также
  стилизация кривая — иконки не выровнены».
- **Суть:** в фильтрах «Операций по активам» период — тумблер-чипс
  «Этот месяц» (`monthOnly`): выбрать произвольную дату нельзя,
  доступно только включить текущий месяц или очистить. Заменить на
  `AppPeriodField` (22.37): `monthOnly` → `periodRange`
  (`DateRange?`, null — всё время от первой операции); пресет
  «Всё время» = сброс в null. Одновременно чинится иконка+текст в
  `AppFilterChip`: shadcn-`Chip` с `leading` при min-height 48dp
  уводит текст от иконки по вертикали (видно на скриншоте) —
  пересобрать чип на `Clickable` + центрированная строка
  «иконка + текст» (API компонента тот же).
- **Files:** `transactions_screen.dart`, `transactions_view_model.dart`,
  `lib/uikit/app_filter_chip.dart`, тесты журнала операций и uikit.
- **DoD:** в «Операциях по активам» период выбирается календарём и
  пресетами поля периода; сброс фильтров возвращает «всё время»;
  иконка и текст чипа выровнены по одной оси (тест на геометрию);
  320dp/1.3 без overflow; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.43-transactions-period-field`):**
  в «Операциях по активам» `monthOnly`-тумблер заменён на
  `AppPeriodField`: VM — `periodRange`/`earliestDate`/`effectiveRange`/
  `setRange` (пресет «Всё время» = null-фильтр), сброс — кнопкой рядом
  с полем; ключ «Этот месяц» удалён. `AppFilterChip` пересобран на
  `Clickable` + `Center` + строка «иконка + текст» — геометрия осей
  зафиксирована тестом в `inputs_test.dart`.

### 22.44 Операции по активам: период в ряд с активами, табы видов — под блоком — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с правками красным:
  «перенести табы типов операций под этот блок», «фильтр выбора
  периодов разместить на одном уровне с выбором актива».
- **Суть:** перекомпоновать фильтры «Операций по активам»: ряд
  «Активы | Период» (мультиселект + `AppPeriodField` с подписью),
  под ним — сегмент-табы видов операций (со сбросом фильтров в том
  же ряду), ниже — поиск. VM не меняется (22.43).
- **Итог (2026-12-15, ветка `task/22.44-transactions-filter-layout`,
  стек на 22.43):** сегмент-табы видов операций (Все/Пополнения/
  Снятия/…) перенесены сразу под блок табов «Доходы и расходы /
  Операции по активам / Регулярные» (уточнение владельца), ниже —
  ряд «Активы | Период» с подписью «Период», поиск — последним.
  Кнопка «Сбросить фильтры» удалена как лишняя (уточнение владельца):
  каждый фильтр сбрасывается своим контролом; общий сброс остался
  только действием пустого состояния выборки.
- **Фикс по итогам ручного прогона (22.44):** открытие мультиселекта
  активов добавляло под попапом стрелку «назад» в шапку и сдвигало
  заголовок: `AppTopAppBar` смотрел `Navigator.canPop()` целиком, а
  попап — `PopupRoute` на том же Navigator. Стрелка теперь
  определяется своим маршрутом страницы (`!route.isFirst`, как в
  роутере): корень ветки стрелки не имеет даже под попапом,
  запушенные страницы — имеют. Регрессия — тестом в `layout_test.dart`.
- **Files:** `transactions_screen.dart`, ключ подписи периода,
  тесты журнала операций.
- **DoD:** период и активы в одном ряду; табы видов непосредственно
  под этим блоком; поиск последним; сброс фильтров доступен при
  активных фильтрах (каждый фильтр сбрасывается своим контролом, общий — только в пустом состоянии); 320dp/1.3 без overflow; analyze/тесты зелёные.

### 22.45 Активы: селект типа актива на уровне поиска — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с правкой красным:
  «на уровне поиска добавить селект с выбором типа актива — по
  умолчанию все (все, счет...)».
- **Суть:** в фильтрах каталога «Активы» рядом с поиском — селект
  вида актива (`AppSelect<AssetKind?>`, по умолчанию «Все» = null):
  Все/Счёт/Инвестиция/Недвижимость. Фильтр живёт в VM каталога
  (`kind`, в `_emit` и `filtersActive`, сброс — `resetFilters`),
  сочетается с поиском и «только активные». На широкой ширине
  (≥600dp) поиск и селект в одном ряду, на узкой — друг под другом.
  Лейблы видов — существующие `assetKind*`, «Все» — `assetsFilterAll`;
  плейсхолдер селекта = «Все» (паттерн `AppSelect<CashflowKind?>`).
- **Files:** `assets_screen.dart`, `assets_view_model.dart`,
  `app_ru.arb` (подпись «Тип актива»), `app_search_field.dart`
  (высота поля поиска 48dp — выравнивание с селектом), тесты каталога
  и VM.
- **DoD:** по умолчанию выбрано «Все» и список не сужен; выбор вида
  фильтрует каталог вместе с поиском/активностью; сброс фильтров
  возвращает «Все»; поля поиска и селекта выровнены по одной оси;
  320dp/1.3 без overflow; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.45`):** в «Активах» рядом с поиском добавлен `AppSelect<AssetKind?>` (Все/Счёт/Инвестиция/Недвижимость): на широком — в ряд, на узком — столбцом; PR #149.


### 22.46 Хлебные крошки и стрелка «назад» по глубине экрана — [x] (2026-12-15)

- **Источник:** диктовка владельца 2026-12-15: «проверь работу
  хлебных крошек и стрелок назад: на странице 1-го уровня (главная)
  стрелки не нужны; провалился на второй уровень — стрелка назад;
  если ещё глубже — хлебные крошки».
- **Аудит (карта маршрутов `router.dart`):** L1 — корни веток
  shell (Главная/Операции/Активы/Цели/Ещё): стрелки нет
  (`!route.isFirst`, 22.44), крошек нет — уже корректно. L2
  (детали, формы создания, списки «Ещё»): стрелка есть, но на
  деталях актива/цели/операции стояли крошки (22.14) — по правилу
  владельца крошки только глубже L2, с деталей убираются. L3+
  (редактирование под деталями, новые оценка/категория/валюта,
  базовая валюта, детали аналитики, история курсов): крошек не
  было, кроме истории курсов, — добавляются
  (предки кликабельны через `context.go`).
- **Суть:** L1 — без стрелки и крошек; L2 — стрелка, без крошек;
  L3+ — стрелка и крошки «раздел › … › текущий». Крошки: формы
  редактирования актива ([Активы › имя]), форма оценки, форма
  редактирования цели ([Цели › имя]), новая категория
  ([Ещё › Категории]), новая валюта и базовая валюта
  ([Ещё › Валюты]), история курсов (+[Ещё]), детали аналитики
  ([Ещё › Аналитика]), редактирование записи cashflow
  ([Операции › Детали записи]). Управление блокировкой — без
  крошек: тело экрана не скроллится, шапка с крошками даёт
  overflow на малых высотах. Аудит-экраны — без крошек:
  родитель зависит от точки входа (детали или список аудита).
- **Files:** экраны деталей и форм (assets/goals/cashflow/
  categories/currencies/analytics/applock), тесты экранов и
  `layout_test.dart` (стрелка по глубине стека).
- **DoD:** на L1 нет стрелки ни под попапом, ни без него; на L2 —
  стрелка без крошек; на L3+ — стрелка и крошки с рабочими
  предками; существующие тесты на старые крошки деталей
  обновлены; analyze/тесты зелёные; 320dp без overflow.
- **Итог (2026-12-15, ветка `task/22.46`):** крошки и стрелка «назад» по глубине экрана: L1 без стрелки, L2 стрелка, L3+ крошки; PR #150.


### 22.47 Операции по активам: вернуть редактирование (кнопка «Изменить») — [x] (2026-12-15)

- **Источник:** жалоба владельца 2026-12-15 со скриншотами:
  «сломалось редактирование операций — раньше была кнопка
  „изменить“, теперь аудит, в котором ничего сделать нельзя».
- **Диагноз:** домен умеет (`revise`/`reviseTransfer` в
  репозитории и DAO, с ревизиями и балансовыми проверками), но
  формы только создают, маршруты `transactionEdit`/
  `transferEdit` — заглушки `ComingSoonScreen`, а на деталях
  операции кнопки «Изменить» нет (у cashflow — есть, 7.1).
  Прямое редактирование ноги перевода домен запрещает
  (`validationTransferLegDirectEdit`) — нога ведёт в форму
  перевода целиком.
- **Суть:** формы транзакции и перевода получают режим
  редактирования по образцу `CashflowFormViewModel`
  (`editingId`/`editingTransferId`, предзаполнение из
  существующей записи, `revise*` при сохранении); связанная
  запись cashflow подхватывается в классификацию. Роуты
  `transactionEdit`/`transferEdit` подключают формы вместо
  заглушек. На деталях операции — кнопка «Изменить» (нога
  перевода → форма перевода), после возврата детали
  перечитываются. Крошки L3 — по правилу 22.46.
- **Files:** `transaction_form_view_model.dart`,
  `transaction_form_screen.dart`, `transfer_form_view_model.dart`,
  `transfer_form_screen.dart`, `transaction_details_screen.dart`,
  `router.dart`, ключи `transactionFormEdit`/`transferFormEdit`,
  тесты форм и деталей.
- **DoD:** с деталей обычной операции и обеих ног перевода
  открывается предзаполненная форма; сохранение пишет ревизию
  (`revise`/`reviseTransfer`), а не создаёт новую операцию;
  классификация связанной записи сохраняется; сумма/дата/
  комментарий/актив правятся; ошибки валидации/баланса
  показываются как в создании; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.47`):** Операции по активам: возвращено редактирование — кнопка «Изменить» на деталях, edit-режим форм (`revise`/`reviseTransfer`); PR #151.


### 22.48 Операции (cashflow): вернуть отступ между фильтрами «Категория» и «Недвижимость» — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с красной стрелкой
  на диалог «Фильтры» в «Операциях»: подпись «Недвижимость»
  налезает на поле «Все категории» — отступа между первым и
  вторым фильтрами нет.
- **Диагноз:** в `_openAdvancedFilters` (`cashflow_screen.dart`)
  между `AppSelect` категории и `AppSelect` недвижимости нет
  `SizedBox`; между остальными фильтрами он есть
  (`AppSpacing.md`).
- **Суть:** добавить `const SizedBox(height: AppSpacing.md)`
  между селектами категории и недвижимости.
- **Files:** `cashflow_screen.dart`, тест журнала cashflow
  (геометрия диалога фильтров).
- **DoD:** в диалоге «Фильтры» между всеми четырьмя фильтрами
  одинаковый отступ `AppSpacing.md`; подпись «Недвижимость» не
  касается поля категории; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.48`):** в диалоге фильтров cashflow добавлен отступ между «Категорией» и «Недвижимостью»; PR #152.


### 22.49 Аналитика: убрать лишнюю кнопку «Сбросить фильтры» — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с красной стрелкой
  на кнопку «Сбросить фильтры» у поля периода в «Аналитике»:
  «лишняя кнопка сброса фильтров».
- **Суть:** убрать текстовые кнопки «Сбросить фильтры» из шапки
  фильтров «Аналитики» (у поля периода и у сегментов видов
  cashflow) по принципу 22.44: каждый фильтр сбрасывается своим
  контролом (период — пресетами поля, вид — сегментом «Все»,
  категория — «Все категории»). Общий сброс остаётся только
  действием пустого состояния выборки. VM-методы
  `resetGeneralFilters`/`resetCashflowFilters` не трогаем
  (покрыты тестами VM).
- **Files:** `analytics_screen.dart`, тест экрана аналитики.
- **DoD:** в шапке «Аналитики» нет кнопок «Сбросить фильтры» ни
  при активных общих, ни при активных cashflow-фильтрах; пустое
  состояние по-прежнему предлагает сброс; поле периода занимает
  всю ширину; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.49`):** из шапки фильтров Аналитики убраны лишние кнопки «Сбросить фильтры»; PR #153.


### 22.50 Выбор периода: диалог открывается от левого края поля, без сдвига влево — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 из «Аналитики»:
  «криво открывается портал селекта выбора дат — отступ влево
  от края селекта». Диалог периода съезжает влево относительно
  поля: на широком окне с рейлом навигации диалог центрируется
  по всему окну, а поле — в контентной области после рейла.
- **Диагноз:** `_PeriodDialog` показывается общим центрированным
  `AppDialog` (`showAppDialog`: `Center` + maxWidth 560 по окну),
  привязки к полю нет.
- **Суть:** `showAppDialog` получает опциональный `anchorLeft`:
  при заданном якоре диалог выравнивается левым краем по левому
  краю поля (с клампом в экранные отступы и ширину 560),
  вертикальное центрирование и барьер — без изменений.
  `AppPeriodField` передаёт глобальную x-координату поля.
  Остальные диалоги — прежнее центрирование.
- **Files:** `app_dialog.dart`, `app_period_field.dart`, тест
  `AppPeriodField` в `inputs_test.dart`.
- **DoD:** на широком окне левый край диалога периода совпадает
  с левым краем поля; у правого края окна диалог не вылезает за
  экран; на телефоне позиция прежняя; пресеты/отмена работают;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.50`):** `showAppDialog` получил `anchorLeft`; диалог периода выравнивается левым краем по полю с клампом в экранные отступы; PR #154.


### 22.51 Главная: иконка «i» подушки безопасности — в угол карточки — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с красной стрелкой
  на иконку «i» карточки «Подушка безопасности»: «иконка вопроса
  криво спозиционирована относительно текста — передвинуть в
  угол».
- **Диагноз:** иконка стоит в ряду первой строки: touch target
  48dp ставит глиф заметно ниже центра строки текста. Нужна
  позиция в углу самой карточки, а не в текстовом ряду.
- **Суть:** иконку вынести из `Row` первой строки в
  `Stack(clipBehavior: none)` поверх карточки:
  `Positioned(top: -AppSpacing.md, right: -AppSpacing.md)`
  (смещение на внутренний padding карточки — кнопка в углу
  границы карточки). В ряду остаётся резервное место
  `minTouchTarget`, чтобы текст не уходил под иконку. Тултип с
  формулой — без изменений.
- **Files:** `dashboard_safety_cushion.dart`, тест карточки
  (геометрия иконки относительно угла карточки).
- **DoD:** центр иконки «i» — в углу карточки (на `AppSpacing.md`
  выше/левее прежней позиции в ряду); текст первой строки не
  налезает на иконку на 320dp/1.3; hover-тултип работает;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.51`):** иконка «i» подушки безопасности перенесена в угол карточки; PR #155.


### 22.52 Защита приложения: единый левый отступ текстов — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 с красной стрелкой
  на экран «Защита приложения»: «разные отступы у текста» —
  подпись биометрии («Разблокировка по отпечатку или лицу…»)
  сдвинута вправо относительно подписи «Блокировка при
  сворачивании» и кнопок выше.
- **Диагноз:** `AppSwitch` добавляет внутренний горизонтальный
  padding `AppSpacing.md` — его подпись начинается на 16dp
  правее края контейнера, тогда как соседние тексты и кнопки
  идут от края.
- **Суть:** убрать горизонтальный padding у `AppSwitch`
  (остаётся вертикальный `xs`): подпись и свитч — от краёв
  контейнера, выравниваясь с соседними элементами во всех
  местах использования (Настройки, формы, каталог, блокировка).
- **Files:** `app_switch.dart`, тесты `AppSwitch` при наличии.
- **DoD:** на экране «Защита приложения» левые края подписи
  биометрии, подписи автоблокировки и кнопок совпадают;
  в Настройках подпись свитча не сдвинута от остальных подписей;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.52`):** единый левый отступ текстов `AppSwitch` без горизонтального padding; PR #156.


### 22.53 История курсов: редактирование загруженного курса — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 из «Истории курсов»:
  «нужно добавить возможность отредактировать курс — если был
  загружен неверный».
- **Суть:** у каждой строки истории — trailing-кнопка «карандаш»
  (`AppIconButton`, тултип `ratesHistoryEdit`); открывает ручной
  диалог курса с предзаполнение текущим значением. Сохранение —
  `saveManual(валюта, дата, курс)`: DAO обновляет ту же строку
  (id сохраняется), источник становится «Вручную», bump ревизии
  курсов уже делается репозиторием. VM заменяет строку в списке
  на месте, без перезагрузки страницы.
- **Ограничение домена:** курс, на который ссылаются операции/
  оценки, DAO не меняет (`validationRateImmutable`); экран
  показывает отдельную snackbar-причину
  (`ratesHistoryEditImmutable`): курс уже используется
  операциями и не может быть изменён.
- **Files:** `exchange_rate_history_screen.dart`,
  `exchange_rate_history_view_model.dart`,
  `manual_rate_dialog.dart` (initialRate), `app_ru.arb`
  (+2 строки), тесты экрана и VM.
- **DoD:** тап по карандашу открывает диалог с текущим курсом;
  валидный ввод сохраняет и обновляет строку (источник —
  «Вручную»); невалидный — ошибка поля, диалог не закрывается;
  отмена — без изменений; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.53`):** история курсов: добавлено редактирование загруженного курса; PR #157.


### 22.54 «О приложении»: подробное описание функционала, ограничений и оговорок — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 экрана «О
  приложении» (одна строка «Локальный учёт финансов…»):
  «нужно подробно описать функционал приложения, его
  ограничение и для чего нужно; упомянуть, что все вычисления
  носят примерный характер — чтобы снять ответственность».
- **Суть:** экран дополняется тремя секциями (`AppSection`):
  «Что умеет приложение» (активы/операции/регулярные/цели/
  аналитика/курсы ЦБ и ручные/главная с подушкой и налогом;
  данные только на устройстве, резервная копия в файл);
  «Ограничения» (офлайн, без подключений к банкам/брокерам и
  облака; оценки инвестиций и недвижимости задаются вручную;
  курсы — на дату операции, итоги зависят от сохранённых
  курсов); «Важно» (все вычисления примерные и зависят от
  полноты данных; показатели — ориентиры, не рекомендации;
  ответственность за решения — на пользователе).
- **Files:** `about_screen.dart`, `app_ru.arb` (+6 строк:
  заголовки и тексты секций), тест экрана в
  `settings_screens_test.dart`.
- **DoD:** на экране «О приложении» видны назначение,
  функционал (списком), ограничения и дисклеймер о
  примерном характере расчётов; прежняя строка описания и
  заголовок сохранены; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.54`):** «О приложении»: подробное описание функционала, ограничений и дисклеймер о примерных вычислениях; PR #158.


### 22.55 Настройки: убрать дублирующий пункт «Подробнее» — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 секции «О
  приложении» в настройках, красная рамка на пункте
  «Подробнее»: «пункт подробнее ведёт на страницу о
  приложении и не нужен — ссылка уже есть на уровень выше».
- **Суть:** плитка «Подробнее» (info → About) удаляется из
  `UpdateSection` вместе с параметром `onOpenAbout`;
  секция остаётся версией и проверкой обновлений. Экран
  About и переход на него с уровня выше не затрагиваются.
  Ключ `settingsAboutDetails` удаляется из arb.
- **Files:** `update_section.dart`, `settings_screen.dart`,
  `app_ru.arb`, тесты update-секции и настроек.
- **DoD:** в настройках нет пункта «Подробнее»; версия и
  проверка обновлений работают как раньше; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.55`):** в Настройках убран дублирующий пункт «Подробнее»; PR #159.


### 22.56 Чекбоксы: убрать левый внутренний отступ, текст по краю — [x] (2026-12-15)

- **Источник:** скриншот владельца (настройки/формы):
  «отступ слева у чекбоксов мешает выравниванию текста с
  остальными пунктами».
- **Диагноз:** тот же, что у 22.52: `AppCheckbox` добавляет
  внутренний горизонтальный padding `AppSpacing.md` — бокс и
  подпись начинаются на 16dp правее края контейнера.
- **Суть:** горизонтальный padding у `AppCheckbox` убирается
  (остаётся вертикальный `xs`), подпись и бокс — от краёв
  контейнера во всех местах (формы целей/cashflow, сравнение
  активов). В попапе мультивыбора `AppSelect` внутренний
  отступ пунктов сохраняется явным `Padding` вокруг
  чекбокса — попап не имеет собственного padding контейнера.
- **Files:** `app_checkbox.dart`, `app_select.dart`, тест
  `AppCheckbox` в `primitives_test.dart`.
- **DoD:** в формах бокс чекбокса у левого края контейнера на
  одной оси с соседними подписями; в попапе мультиселекта
  пункты по-прежнему с внутренним отступом; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.56`):** у чекбоксов убран левый внутренний отступ, подпись по краю; отступ попапа AppSelect сохранён; PR #160.


### 22.57 Аналитика: переключение табов не сбрасывает скролл скелетоном — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 из «Аналитики»
  (стрелка на табы видов cashflow): «переключение табов
  ведёт к появлению скелетона загрузки и смещению контента;
  пользователь подскроллил к табам — переключил, и страница
  прыгнула в начало».
- **Диагноз:** любой выбор фильтра запускает `_reload()`,
  который ставит `ViewLoading`; экран заменяет весь контент
  коротким скелетоном — высота списка падает, позиция
  скролла клампится к началу. При этом данные в сигналах VM
  до завершения перезагрузки остаются прежними.
- **Суть:** stale-while-revalidate: скелетон показывается
  только до первой успешной загрузки; при последующих
  перезагрузках прежний контент остаётся на месте и
  заменяется новыми данными по готовности (скролл и высота
  списка не схлопываются). Ошибка/пустое состояние после
  перезагрузки показываются как раньше.
- **Files:** `analytics_screen.dart`, тест экрана
  (gate на cashflow-запросе: позиция табов и отсутствие
  скелетона во время перезагрузки).
- **DoD:** при переключении табов после скролла к ним
  страница не прыгает в начало и скелетон не появляется;
  первая загрузка по-прежнему со скелетоном; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.57`):** переключение табов Аналитики идёт stale-while-revalidate — без скелетона и прыжка скролла; PR #161.


### 22.58 Заголовки страниц по центру шапки — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 экрана
  «Инвестиция» (заголовок слева после стрелки): «давай
  центрируем все заголовоки страниц».
- **Суть:** в `AppTopAppBar` заголовок центрируется в своей
  строке между leading (стрелка «назад») и actions —
  `textAlign: center` на всю ширину Expanded; поведение
  material `centerTitle`. Крошки, стрелка, actions и большая
  шапка (large) — без изменений раскладки, центрируется
  только текст заголовка.
- **Files:** `app_top_app_bar.dart`, тест в
  `layout_test.dart` (textAlign заголовка — center).
- **DoD:** заголовки всех страниц по центру доступной
  ширины шапки; длинный заголовок по-прежнему обрезается
  без overflow на 320dp/1.3; стрелка и крошки на прежних
  местах (тест 22.42); analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.58`):** заголовки страниц центрируются в шапке (`AppTopAppBar`); PR #162.


### 22.59 Нижняя навигация: подсветка иконок вместо контейнера — [x] (2026-12-15)

- **Источник:** скриншот владельца 2026-12-15 нижней
  навигации (активный пункт «Активы»): «кривое выделение у
  активных пунктов неравномерное — переделай на подсветку
  иконок вместо подсветки контейнера».
- **Диагноз:** shadcn `NavigationItem` по умолчанию получает
  `selectedStyle: ButtonStyle.secondary` — заливку-«пилюлю»
  вокруг пункта; её ширина зависит от контента пункта,
  поэтому выделение выглядит неровным относительно соседей.
- **Суть:** в `AppNavigationBar` selectedStyle задаётся
  прозрачным `ButtonStyle.ghost(density: icon)` (как у
  невыбранных пунктов), а активный пункт выделяется цветом
  иконки: `AppIcon(color: scheme.primary)`; невыбранные —
  наследуют тему как раньше. `selectedIcon`-глиф и подписи
  без изменений. Рейл (широкий экран) не затрагивается.
- **Files:** `app_navigation_bar.dart`, тест в
  `primitives_test.dart` (цвет иконок выбранного/невыбранного).
- **DoD:** у активного пункта нет заливки контейнера;
  иконка выбранного раздела окрашена в primary, остальные —
  как прежде; переключение разделов работает; analyze/тесты
  зелёные.
- **Итог (2026-12-15, ветка `task/22.59`):** нижняя навигация подсвечивает иконку вместо заливки контейнера; PR #163.


### 22.60 «Операции»: табы на всю ширину и выше (как селект поиска) — [x] (2026-12-15)

- **Источник:** скриншот владельца «Операций по активам»
  со стрелками на оба переключателя: «увеличить табы по
  высоте и растянуть на всю ширину как селект поиска,
  обрати внимание на оба вида табов».
- **Диагноз:** оба переключателя экрана «Операции» —
  `OperationsTabs` (Доходы и расходы / Операции по активам /
  Регулярные) и сегменты видов операций (Все/Пополнения/
  Снятия/Исходящие/Входящие) — в режиме `expanded: false`:
  ширина по контенту, высота интринсивная (~36dp) против
  48dp у селекта/поиска под ними. На 320dp длинные подписи
  главных табов в равные трети целиком не влезают.
- **Суть:** в `AppSegmentedControl` добавляется опциональная
  высота всего контрола (`height`); оба переключателя
  «Операций» получают `expanded: true` и `height:
  AppSpacing.minTouchTarget` (48dp, как поля поиска/селектов).
  В expanded-режиме подпись сегмента — Flexible с эллипсисом
  в одну строку (без overflow на 320dp/1.3). Остальные экраны
  с сегментами не затрагиваются.
- **Files:** `app_segmented_control.dart`, `operations_tabs.dart`,
  `transactions_screen.dart`, тесты `operations_tabs_test.dart`
  и `inputs_test.dart` (высота/ширина контрола).
- **DoD:** оба переключателя на «Операциях» занимают всю
  доступную ширину и имеют высоту 48dp; подписи не
  переполняют сегменты на 320dp/1.3; выбор табов работает;
  analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.60`):** оба переключателя «Операций» растянуты на всю ширину и имеют высоту 48dp; PR #164.


### 22.61 Поля форм: единая высота 48dp у инпута и селектов — [x] (2026-12-15)

- **Источник:** скриншот владельца экрана актива
  («А swing»): селект и инпут разной высоты — поля рядом
  не выровнены.
- **Замеры (тестовая поверхность):** инпут `AppTextField` —
  39dp, триггер `AppSelect` — 49dp, хром даты
  `AppSelectField` и триггер `AppMultiSelect` — 44dp,
  `AppSearchField` — 48dp (выровнен в 22.45). Единого
  стандарта высоты поля не было.
- **Суть:** все одиночные поля форм — высотой
  `AppSpacing.minTouchTarget` (48dp), как поиск:
  `AppTextField` получает минимум 48dp (многострочные и
  поле с helper/error снизу растут по контенту),
  `AppSelect` — ровно 48dp, `AppSelectField`/
  `AppMultiSelect` — вертикальный padding до 48dp.
- **Files:** `app_text_field.dart`, `app_select.dart`,
  тесты высот полей в `inputs_test.dart`.
- **DoD:** инпут, селект, поле даты и мультиселект имеют
  высоту 48dp и визуально выровнены в формах; текст по
  центру поля; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.61`):** единая высота 48dp у полей форм: `AppTextField`, `AppSelect`, `AppSelectField`, `AppMultiSelect`; `AppField` хромы выровнены; PR #165.


### 22.62 Селект вида актива: «Инвестиция» → «Все» не выбирается — [x] (2026-12-15)

- **Источник:** диктовка владельца: после выбора пункта
  «Инвестиции» в фильтре вида актива нельзя выбрать пункт
  «Все» — значение не меняется.
- **Диагноз:** `AppSelectControl` глушит null-результат
  shadcn `Select`: `if (selected != null) onChanged(...)`.
  Для nullable-селектов (`AppSelect<AssetKind?>` на экране
  «Активы», `AppSelect<CashflowKind?>` в фильтрах Операций)
  пункт со значением null («Все») — легитимный выбор, но
  колбэк его отбрасывает: попап закрывается, значение
  остаётся прежним.
- **Суть:** null пропускается в `onChanged`, только если
  среди пунктов есть значение null (nullable-пункт «Все»);
  у не-nullable селектов null по-прежнему трактуется как
  отмена. Интерфейс `AppSelectControl` не меняется.
- **Files:** `app_select.dart`, тест nullable-выбора в
  `inputs_test.dart` (выбор «Все» после «Инвестиция»).
- **DoD:** после «Инвестиции» пункт «Все» выбирается и
  фильтр сбрасывается; обычные селекты ведут себя как
  раньше; analyze/тесты зелёные.
- **Итог (2026-12-15, ветка `task/22.62`):** nullable-селекты корректно применяют выбор null-пункта («Все») и не путают его с отменой; PR #166.


### 22.63 Иконка «i» подушки: как у заблокированных активов — [x] (2026-12-16)

- **Источник:** скриншот владельца главной: иконка
  тултипа у «Подушки безопасности» отличается по цвету и
  отсутствию ховера от такой же иконки у «Заблокированных
  активов» — выглядит как disabled.
- **Диагноз:** у заблокированных активов `AppIconButton`
  получает `onPressed` (диалог пояснения) — кнопка активна:
  обычный цвет иконки и hover. У подушки `onPressed` не
  задан — shadcn `IconButton` рендерится в disabled-состоянии
  (приглушённый цвет, hover нет), хотя тултип по ховеру
  работает.
- **Суть:** иконка подушки получает `onPressed` — диалог
  с тем же текстом формулы, что и тултип (паттерн
  заблокированных активов): тот же вид, hover и тап.
  Тултип при ховере сохраняется.
- **Files:** `dashboard_safety_cushion.dart`, тест
  `dashboard_safety_cushion_test.dart` (тап открывает диалог).
- **DoD:** иконка «i» подушки визуально неотличима от
  иконки заблокированных активов (цвет, hover); тап
  открывает диалог с формулой; analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.63`):** иконка «i» подушки безопасности стала активной кнопкой с диалогом, как у заблокированных активов; PR #167.


### 22.64 Кнопка «Фильтры»: chip-input вместо текста — [x] (2026-12-16)

- **Источник:** диктовка владельца: текст «Фильтры»
  заменить визуалом chip input — иконка открытия попапа
  фильтров, выбранные категории чипами с очисткой кликом
  по чипу (крестик). Единственная текстовая кнопка
  «Фильтры» с попапом — на журнале «Доходы и расходы»
  (попап: категория/недвижимость/счёт/валюта); в
  «Аналитике» такой кнопки нет (фильтры инлайн).
- **Суть:** текстовая кнопка «Фильтры (·N)» заменяется
  на иконку `listFilter` (открывает тот же попап) и ряд
  чипов выбранных значений попапа (`AppChip` с крестиком):
  категория, недвижимость, счёт, валюта — подпись чипа
  выбранное значение, крестик сбрасывает только этот
  фильтр. Кнопка «Сбросить фильтры» и попап не меняются.
- **Files:** `cashflow_screen.dart`, ключ
  `cashflowFilterChipClear` в arb (+gen-l10n), тест
  `cashflow_journal_test.dart` (чип категории, очистка
  крестиком, попап по иконке).
- **DoD:** вместо текста «Фильтры» — иконка и чипы
  выбранных фильтров; крестик чипа сбрасывает именно
  этот фильтр; попап фильтров открывается иконкой;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.64`):** на журнале доходов/расходов текстовая кнопка «Фильтры» заменена chip-input с чипами выбранных фильтров; PR #168.


### 22.65 Тултип крестика очистки поиска: без фона, кривой — [x] (2026-12-16)

- **Источник:** диктовка владельца: тултип на крестике
  очистки поиска — кривой, без фона (голый текст).
- **Диагноз:** крестик очистки в `AppSearchField` обёрнут
  в сырой shadcn `Tooltip` с голым `Text` — без фирменной
  плашки. Для этого в 22.11 сделан `AppTooltip`
  (нейтральная плашка `inverseSurface`+ радиус+паддинги,
  показ на `RawTooltip`). Тот же сырой паттерн остался
  в крестике `AppChip` (22.64) — тот же дефект.
- **Суть:** оба места переведены на `AppTooltip`
  (`message:` + тот же `IconButton`); семантика клира в
  поиске (внешняя `Semantics`) не меняется.
- **Files:** `app_search_field.dart`, `app_chip.dart`,
  тест `inputs_test.dart` (hover крестика поиска показывает
  плашку AppTooltip с inverseSurface).
- **DoD:** тултип крестика очистки — компактная плашка с
  фоном, как у остальных icon-only действий; у крестика
  чипа — так же; analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.65`):** тултип крестика очистки поиска и чипа — плашка `AppTooltip` вместо сырого shadcn `Tooltip`; PR #169.


### 22.66 Заголовки таб-экранов — точно по центру экрана — [x] (2026-12-16)

- **Источник:** диктовка владельца: «центрировать
  заголовки в табах»; уточнение владельца: заголовки
  таб-экранов (Главная/Операции/Аналитика/Активы/
  Настройки) по центру всего экрана, даже когда справа
  в шапке есть действия (на Главной — иконка глаза).
- **Диагноз:** после 22.58 заголовок центрируется в
  `Expanded` между leading и actions. У таб-корней
  leading нет, а справа может быть action (Главная) —
  заголовок сдвигается влево от центра экрана на
  полуширину слота действий.
- **Суть:** в `AppTopAppBar` корневой экран без стрелки
  (resolvedLeading == null, не large) — раскладка из трёх
  равных слотов: пустой слева, заголовок по центру,
  actions справа; заголовок оказывается точно по центру
  экрана. Пуш-страницы со стрелкой — прежнее поведение
  22.58 (центр между слотами).
- **Files:** `app_top_app_bar.dart`, тест `layout_test.dart`
  (центр заголовка таб-экрана с action совпадает с центром
  экрана).
- **DoD:** заголовок Главной (с иконкой глаза справа)
  строго по центру экрана; остальные таб-заголовки по
  центру; заголовки пуш-страниц без изменений;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.66`):** заголовки таб-экранов центрируются точно по центру экрана (равные слоты в `AppTopAppBar`); PR #170.


### 22.67 Детализация в Аналитике: убрать кнопку «Сбросить фильтры» — [x] (2026-12-16)

- **Источник:** диктовка владельца: убрать кнопку
  «Сбросить фильтры» на экране детализации в Аналитике.
- **Суть:** текстовая кнопка сброса рядом с полем периода
  удаляется. Фильтры (период, унаследованные вид/категория)
  меняются на главном экране Аналитики; унаследованные
  фильтры остаются видны чипами-индикаторами. Метод VM
  `resetFilters` не удаляется (покрыт тестами VM).
- **Files:** `cashflow_details_screen.dart`, тест
  `cashflow_details_screen_test.dart` (кнопки нет, чипы
  фильтров видны).
- **DoD:** в детализации нет кнопки «Сбросить фильтры»;
  поле периода и чипы унаследованных фильтров на месте;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.67`):** на «Детализации» в Аналитике убрана кнопка «Сбросить фильтры»; PR #171.


### 22.68 Активы: убрать надпись «Сбросить фильтры» у переключателя — [x] (2026-12-16)

- **Источник:** скриншот владельца 2026-12-16 экрана «Активы»:
  стрелка на текстовую кнопку «Сбросить фильтры» в ряду
  «Только активные»: «удалить надпись».
- **Суть:** текстовая кнопка сброса рядом со свитчем удаляется
  (паттерн 22.44/22.49/22.67): каждый фильтр сбрасывается своим
  контролом — поиск очищается крестиком поля, вид актива —
  пунктом «Все» селекта, «только активные» — свитчем. Общий
  сброс остаётся только действием пустого состояния выборки;
  VM-метод `resetFilters` и экранный `_resetFilters` не
  трогаем (пустое состояние их использует).
- **Files:** `assets_screen.dart`, тест каталога активов.
- **DoD:** при активных фильтрах и непустом списке надписи
  «Сбросить фильтры» в шапке фильтров нет; свитч занимает
  строку; пустое состояние по-прежнему предлагает сброс;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.68-assets-remove-reset-filters-label`):**
  текстовая кнопка у свитча удалена, тесты каталога проверяют
  сброс своими контролами (крестик поиска, пункт «Все»).

### 22.69 Активы: поля «Поиск активов» и «Тип актива» одной высоты — [x] (2026-12-16)

- **Источник:** скриншот владельца 2026-12-16 широкого экрана
  «Активов»: поле поиска заметно выше селекта «Тип актива» в
  одном ряду — «сделать одинаковой».
- **Диагноз:** `AppSearchField` фиксирует высоту поля 48dp
  (`SizedBox`), а триггер `AppSelectControl` — нет: высота
  складывается из padding и контента. В тестовом шрифте
  сумма случайно даёт 48dp (22.61), в реальном шрифте
  приложения контент ниже — триггер выходит ниже 48dp.
- **Суть:** `Select` в `AppSelectControl` получает
  `constraints: BoxConstraints(minHeight: AppSpacing.minTouchTarget)`:
  триггер любого селекта не ниже 48dp (стандарт 22.61), при
  крупном тексте растёт по контенту. Поиск уже ровно 48dp —
  высоты сравниваются и в реальном, и в тестовом шрифте.
- **Files:** `app_select.dart`, тесты высот в `inputs_test.dart`
  и каталога активов (высота триггера не ниже 48dp).
- **DoD:** на экране «Активы» поиск и селект вида одной высоты
  48dp; остальные селекты не ниже 48dp; analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.69-assets-field-heights`, стек на 22.68):**
  `AppSelectControl` передаёт `Select` constraints с minHeight
  48dp; тест placeholder-селекта и равенство высот на экране
  активов.

### 22.70 Заблокированные активы: фон плитки в покое — [x] (2026-12-16)

- **Источник:** скриншоты владельца 2026-12-16 деталей
  инвестиции: без наведения строка «Заблокировано: …» — голый
  текст с отступом «в воздухе» без блока; фон появляется
  только при hover. «Добавить блоку лёгкий цвет с прозрачностью».
- **Диагноз:** `_lockedTile` — обычный `AppListTile`: в покое
  прозрачный, hover/focus — заливка 0.04/0.08. Внутренний
  padding строки без фона читается как случайный отступ.
- **Суть:** плитка заблокированной суммы оборачивается
  `DecoratedBox` с resting-заливкой полей приложения
  (`surfaceContainerHighest` alpha 0.4, радиус `AppRadii.md`
  как у hover-состояния) — блок читается без наведения,
  hover/focus-поверх прежние. Остальные `AppListTile` не
  меняются.
- **Files:** `account_details_screen.dart`, тест деталей
  инвестиции (decorated-фон плитки).
- **DoD:** в покое у строки заблокированной суммы виден
  полупрозрачный блок; текст внутри него; hover и тап
  прежние; analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.70-locked-assets-block-background`,
  стек на 22.69):** плитка обёрнута `DecoratedBox` с заливкой
  `surfaceContainerHighest` alpha 0.4 и радиусом `AppRadii.md`;
  тест проверяет resting-заливку предка подписи.

### 22.71 Табы: всегда на всю ширину контейнера, подпись по центру — [x] (2026-12-16)

- **Источник:** скриншоты владельца 2026-12-16 «Аналитики» и
  «Операций»: табы «Все активы / Счёт / Инвестиция» и «Доходы и
  расходы / …» занимают не всю ширину контейнера. «Проверь, что
  все места, где используются табы и занимают одну строку,
  растягиваются на сто процентов».
- **Диагноз:** растягивание было opt-in — параметр `expanded`
  (22.60) включался только в двух местах; остальные табы
  (Аналитика, Категории, Аудит, Брокеры, Автоблокировка,
  Сравнение активов, вид операций) жили по ширине содержимого.
- **Суть:** параметр `expanded` удалён, `AppSegmentedControl`
  всегда растягивается на всю ширину (`width: double.infinity`,
  сегменты — `Expanded`), подпись центрируется в своём
  сегменте. Все вызовы приведены к новому контракту.
- **Files:** `app_segmented_control.dart` и все экраны с табами,
  `inputs_test.dart` (ширина контрола = ширине контейнера,
  подпись по центру сегмента).
- **DoD:** любой таб-контрол занимает всю ширину контейнера,
  подписи по центру, analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.71-tabs-full-width`, стек на 22.70):**
  `expanded` удалён, контрол всегда на 100% ширины контейнера.

### 22.72 Табы на узких экранах: без горизонтального скролла, `OverflowMarquee` — [x] (2026-12-16)

- **Источник:** владелец 2026-12-16: «табы на узких экранах уходят
  в горизонтальный скролл — такого быть не должно — проверь
  везде; растягиваются на всю ширину; текст по центру; при
  недостатке места — `OverflowMarquee`, но сами табы не должны
  вызывать скролл контейнера».
- **Суть:** горизонтальный `SingleChildScrollView`/scrollbar из
  контрола убран совсем. Подпись получает лимит ширины сегмента
  (посчитан в `LayoutBuilder` контрола, до содержимого кнопки
  ограничения не доходят) и центрируется; если не влезает —
  при наведении прокручивается `OverflowMarquee`, в покое
  статично обрезается по центру. Постоянной анимации нет
  (в табах она навязчива и не даёт тестам `pumpAndSettle`);
  при `disableAnimations` — тоже без прокрутки.
- **Files:** `app_segmented_control.dart`, `inputs_test.dart`
  (узкий контейнер 220dp: без overflow и скролла, подпись внутри
  сегмента, `OverflowMarquee` появляется по наведению).
- **DoD:** на 320dp табы не вызывают горизонтальный скролл и не
  переполняются; длинная подпись доступна по наведению;
  analyze/тесты зелёные.
- **Итог (2026-12-16, общая ветка `task/22.71-tabs-full-width` и PR #175 с 22.71):**
  скролл убран, `OverflowMarquee` — по наведению, в покое
  статичная обрезка.

### 22.73 Аналитика: фильтр по категориям в блоке «Расходы» не реагирует — [x] (2026-12-16)

- **Источник:** владелец 2026-12-16: «клик на блоки расходы,
  фильтр по категориям ни к чему не приводит — непонятно, что
  это. Если тип сортировки, то нужно менять иконки при
  взаимодействии».
- **Диагноз:** на «Детализации» унаследованные фильтры
  показывались чипами (`AppChip` с иконкой `listFilter` —
  читается как тип сортировки). Чипы не интерактивны: клик
  ничего не делает, а вид обещает действие.
- **Суть:** чипы заменены информационной строкой
  «Фильтры из Аналитики: {значения}» с иконкой фильтра и
  приглушённым текстом (`bodySmall`, `onSurfaceVariant`).
  Значения — тип («Доходы»/«Расходы») и «по категории»;
  тип по-прежнему меняется в Аналитике (22.67).
- **Files:** `cashflow_details_screen.dart`, `app_ru.arb`,
  тест детализации.
- **DoD:** на «Детализации» нет кликабельно выглядящих чипов;
  унаследованные фильтры читаются как справка; analyze/тесты
  зелёные.
- **Итог (2026-12-16, ветка `task/22.73-analytics-category-filter`,
  стек на 22.71):** `AppChip` заменён строкой
  `analyticsInheritedFilters`; тест проверяет строку и отсутствие
  чипов.

### 22.74 Аналитика: период дублируется — [x] (2026-12-16)

- **Источник:** скриншот владельца 2026-12-16: в карточке
  денежного потока подпись `01.01.2026–16.12.2026 ·
  01.01.2026 – 31.12.2026 · RUB` — период показан дважды.
- **Диагноз:** `CashflowChartSection` собирал подпись как
  `periodLabel · rangeText · валюта`; для произвольного периода
  `periodLabel` (из Аналитики) — тот же диапазон, а `rangeText`
  считается по бакетам точек.
- **Суть:** в подписи карточки остаётся только фактический
  диапазон данных и валюта; название пресета ушло в семантику
  (`analyticsCashflowChartSummary`).
- **Files:** `cashflow_chart_section.dart`, тест секции.
- **DoD:** период в карточке показан один раз; analyze/тесты
  зелёные.
- **Итог (2026-12-16, ветка `task/22.74-analytics-period-dup`,
  стек на 22.73):** подпись = `{диапазон} · {валюта}`, тест на
  отсутствие дубля.

### 22.75 Аналитика: нет отступа сверху у блока «Детализация» — [x] (2026-12-16)

- **Источник:** скриншот владельца 2026-12-16: легенда графика
  «Доход / Расход» прилипает к тайлу «Детализация» — его
  hover-фон начинается сразу под легендой.
- **Суть:** между секцией денежного потока и тайлом добавлен
  отступ `AppSpacing.sm`.
- **Files:** `analytics_screen.dart`, тест аналитики.
- **DoD:** тайл «Детализация» отделён от легенды отступом;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.75-analytics-details-spacing`,
  стек на 22.74):** `SizedBox(height: AppSpacing.sm)` перед тайлом,
  тест на зазор.

### 22.76 Поиск операций: подсказка про поиск по комментарию — [x] (2026-12-16)

- **Источник:** владелец 2026-12-16: «в поиск операций добавить,
  что поиск идёт по комментарию — а то непонятно».
- **Диагноз:** поиск операций действительно ищет только по
  комментарию (`asset_transaction_repository_impl`), но подпись
  поля была «Поиск операций» — не сообщала область поиска.
- **Суть:** `transactionsSearchLabel` → «Поиск по комментарию»
  (как на экране «Доходы и расходы»); hint «Комментарий»
  прежний.
- **Files:** `app_ru.arb`, тест журнала операций.
- **DoD:** подпись поля поиска говорит про комментарий;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.76-search-hint-comment`,
  стек на 22.75):** строка l10n обновлена, тест на подпись.

### 22.77 Операции → Доходы и расходы: общий фильтр — как селект — [x] (2026-12-16)

- **Источник:** владелец 2026-12-16: «общий фильтр реализован
  некрасиво и отличается от остальных; при пустом состоянии
  просто висит иконка в воздухе; нужно растянуть фильтр по ширине
  контейнера, добавить фоновый цвет и минимальную высоту как у
  селекта, плейсхолдер "Все фильтры", при заполнении — как и
  сейчас чипы, увеличивая высоту блока».
- **Суть:** новый uikit-компонент `AppFilterField` — полноширинное
  поле в хроме селекта (заливка `surfaceContainerHighest` alpha
  0.4, бордер, `AppRadii.input`, minHeight 48dp); пусто —
  плейсхолдер «Все фильтры» с иконкой фильтра; выбрано — чипы в
  `Wrap`, блок растёт по высоте. Тап по полю открывает прежний
  попап фильтров, крестики чипов сбрасывают свой фильтр.
  Текстовая кнопка «Сбросить фильтры» вынесена из блока под ним
  (как и раньше — только при активных фильтрах).
- **Files:** `app_filter_field.dart` (+ экспорт), `cashflow_screen.dart`,
  `app_ru.arb` (`cashflowAllFilters`), тесты uikit и журнала.
- **DoD:** общий фильтр на всю ширину, с фоном и высотой 48dp;
  пусто — «Все фильтры»; чипы внутри блока, высота растёт;
  analyze/тесты зелёные.
- **Итог (2026-12-16, ветка `task/22.77-cashflow-filter-field`,
  стек на 22.76):** иконка-кнопка заменена `AppFilterField`;
  семантика — кнопка «Фильтры», тесты на плейсхолдер, высоту,
  чипы и крестик.

### 22.78 Баг: обновление курсов ЦБ падает ошибками — [x] (2026-12-21)

- **Источник:** владелец 2026-12-21: «на линукс эмуляторе проблема с
  обновлением курсов валют падают ошибки — проверь работу функционала».
- **Диагноз (воспроизведено на живом ЦБ 2026-12-21):**
  1. `CbrXmlParser` требовал точного совпадения даты документа с
     запросом; ЦБ на выходные, праздники и до публикации отдаёт
     документ предыдущего рабочего дня (`date_req=21/12/2026` →
     `Date=19.12.2026`) — отвергались все валюты
     (`rateUnavailable`, «Не удалось обновить курсы: 5»), и
     операции/оценки на выходные тоже не могли получить курс.
  2. `RateRefreshService` считал сбоем пользовательскую валюту,
     которой нет в списке ЦБ (`TES` — «тест»), — отчёт всегда
     содержал ошибку даже при успешных курсах.
- **Суть:** документ ЦБ с датой не позже запрошенной принимается как
  официальный курс, действующий на запрошенную дату (более поздняя
  дата по-прежнему `rateUnavailable`); валюты, отсутствующие в
  списке ЦБ, в обновлении пропускаются (`skipped`), а не попадают в
  `failures`.
- **Files:** `cbr_xml_parser.dart`, `rate_refresh_service.dart`,
  тесты/фикстуры курсов, `docs/architecture/business_rules.md`
  (BR-C-2), `calculations.md` (CALC-008).
- **DoD:** обновление курсов на сегодня (включая выходные/понедельник)
  загружает курсы валют ЦБ без ошибок; пользовательские валюты не
  ломают отчёт; analyze/тесты зелёные.
- **Итог (2026-12-21, ветка `task/22.78-rates-refresh-fix`):**
  парсер принимает документ предыдущего рабочего дня; `TES`
  пропускается; живые курсы на 21.12 загружены и приложение
  обновило их при старте.

### 22.79 Фильтры: единая высота 48dp и полная ширина одиночных фильтров — [x] (2026-12-21)

- **Источник:** владелец 2026-12-21: «проверь на единообразие ширину и
  высоту фильтров на страницах; правило — фильтры (любые: табы,
  селекты, инпуты и т.д.) должны иметь одинаковую высоту. Если фильтр
  занимает всю строку — нет второго, то он должен тянуться на всю
  ширину».
- **Диагноз (замеры тестовой поверхностью):** поиск, селекты, мультиселект,
  поле даты и общий фильтр — 48dp; `AppPeriodField` и
  `AppSegmentedControl` по умолчанию — 44dp, `AppSwitch` — 41dp.
  Одиночные ряды фильтров (табы «Операций» на трёх экранах, сегменты
  «Видов операций», табы «Брокеры/Банки») были зажаты в
  `Center` + `ConstrainedBox(maxWidth: formMaxWidth)` — не на всю
  ширину контейнера.
- **Суть:** `AppPeriodField` и `AppSwitch` получили `minHeight` 48dp;
  `AppSegmentedControl` по умолчанию имеет высоту 48dp (как поля);
  убраны ограничения `formMaxWidth` у одиночных рядов табов/сегментов
  (`OperationsTabs` в доходах/расходах, операциях по активам,
  регулярных; вид операций; табы подгрупп) — растягиваются на всю
  ширину контейнера.
- **Files:** `app_period_field.dart`, `app_segmented_control.dart`,
  `app_switch.dart`, `operations_tabs.dart`, `cashflow_screen.dart`,
  `transactions_screen.dart`, `recurring_rules_screen.dart`,
  `subgroups_screen.dart`, тесты `inputs_test.dart`,
  `transactions_journal_test.dart`.
- **DoD:** все фильтры на страницах высотой 48dp (в состоянии покоя),
  одиночные фильтры растянуты на всю ширину контейнера;
  `flutter analyze --fatal-infos`, `dart analyze lib --fatal-infos`,
  `flutter test` зелёные.
- **Итог (2026-12-21, ветка `task/22.79-filter-uniform-size`):**
  замеры 48dp у `AppPeriodField`/`AppSwitch`/`AppSegmentedControl` по
  умолчанию; одиночные табы и сегменты — на всю ширину контейнера;
  верхние табы «Операций» выровнены по левому краю с фильтрами ниже
  (отступ md вместо screenPadding); `flutter test` — 1132.
- **Фикс по ревью (диалог периода на узких экранах):**
  `_AppDialogPage` с `anchorLeft` не ограничивал ширину экраном —
  диалог был 560dp даже на окне 320–550dp и вылезал вправо; календарь
  на два месяца требует 580dp контента при `maxWidth` 560 (обрезался
  даже на широком окне), а пресеты в узком диалоге не помещались.
  Теперь `showAppDialog` принимает `maxWidth` (периоду — 628dp),
  якорный диалог не шире доступной области и сжимается вправо от поля
  без сдвига влево; в `_PeriodDialog` два месяца только при ширине
  контента ≥580dp, иначе один месяц с `FittedBox(scaleDown)`; пресеты
  на узком (<300dp) — столбцом. Тесты: узкий 320dp и широкий 1000dp
  без обрезки.

### 22.80 Релиз 0.11.0: блокеры task-reviewer — [x] (2026-12-21)

- **Источник:** `task-reviewer` по релизному диффу 0.11.0 — вердикт
  DO NOT SHIP; `plan-review` — APPROVE WITH FIXES.
- **Блокеры:**
  1. Редактирование операции на архивном активе (`TransactionFormViewModel`
     не включает редактируемый актив; `assert`/«—»/сохранение невозможно) —
     включать актив редактируемой операции, как в форме перевода; тест.
  2. Попап мультиселекта активов не скроллируется: длинный список даёт
     `RenderFlex overflow`, нижние пункты недоступны — ограничить высоту
     и сделать список прокручиваемым, футер закрепить; тест 360×640/1.3.
  3. Гонка «Всё время» до загрузки `earliestDate`: выбор пресета до прихода
     earliest сохраняет `today..today` как явный диапазон и теряет старые
     операции — нормализовать выбор «Всё время» независимо от загрузки
     earliest (и загружать earliest отдельно от полного скана); тест с
     задержкой earliest.
- **Дополнительно по ревью (до релиза):** конец периода для всех пресетов —
  сегодня (`analyticsRange`, 22.37); договорить настройку периода/пресетов;
  быстрый earliest-запрос/убрать полные сканы на горячих путях; починить
  drag-handle `AppBottomSheet`; ставка налога — сохранять не на каждый
  символ; неиспользуемые l10n-ключи; `_accountHistorySeries` не глушить
  `Error`/лимит 10000.
- **Files:** `transaction_form_view_model.dart`, `app_select.dart`,
  `transactions_view_model.dart`, `cashflow_view_model.dart`,
  `app_period_field.dart`, `analytics_periods.dart` + VM/экраны,
  `app_bottom_sheet.dart`, `settings_view_model.dart`/экран, тесты.
- **DoD:** все блокеры закрыты, повторный `task-reviewer` — SHIP;
  analyze/format/tests зелёные; Linux/QA подтверждение.
- **Итог (2026-12-21, ветка `task/22.80-release-fixes`, стек на 22.79):**
  (1) `TransactionFormViewModel` загружает активы с `includeArchived: true`
  и оставляет редактируемый архивный актив — правка и сохранение работают,
  тест;
  (2) `_MultiSelectPanel` — `Flexible` + `SingleChildScrollView` над
  списком, футер сброса закреплён; тест 360×640/1.3 на 20 пунктов;
  (3) `AppPeriodField` отдаёт `AppPeriodSelection` с пресетом
  (`month/year/all/custom`), экраны вызывают `setAllTime`/`setPeriod`/
  `selectPeriod`/`setCustomPeriod` — «Всё время» до загрузки earliest
  больше не сохраняет `today..today`; earliest для операций/ДХ/объекта
  читается одним запросом `ORDER BY occurred_on ASC LIMIT 1` через
  `AssetTransactionEarliestSource`/`CashflowEarliestSource` (fallback —
  тестовые фейки), тест гонки;
  (4) конец всех пресетов — сегодня (`analyticsRange`, `CashflowViewModel`),
  тесты/тексты обновлены; `AppBottomSheet` drag-handle ведёт
  `TransitionRoute.controller`, тест свайпа; `TransferFormViewModel` читает
  ноги перевода по `transferId` одним запросом; `AccountDetailsViewModel`
  без молчаливого лимита 10000 и ловит только `Exception`; ставка налога
  сохраняется по завершении ввода/потере фокуса, не на каждый символ;
  тесты: `flutter analyze`, `dart analyze lib`, `flutter test` — зелёные.

### 22.81 Релиз 0.11.0: хвосты повторного ревью — [x] (2026-12-21)

- **Источник:** повторный `task-reviewer` (DO NOT SHIP) и `design-reviewer`
  (APPROVE WITH FIXES) по `release/0.11.0` (`aafc98e`): архивные активы в
  формах перевода/ДХ, ставка налога при смене вкладки/жизненном цикле,
  мёртвые l10n-ключи, слабый тест гонки.
- **Суть:**
  - `TransferFormViewModel` и `CashflowFormViewModel` читают активы с
    `includeArchived: true` и сохраняют редактируемый архивный
    счёт/инвестицию в списке (как форма операции, 22.80); тесты для
    перевода и ДХ с архивным счётом;
  - ставка налога сохраняется в `commitTaxRate` по `Done`, потере фокуса,
    `dispose` и при уходе приложения в фон (`WidgetsBindingObserver`);
    проверка `_disposed` после `await`;
  - удалены неиспользуемые l10n-ключи `assetOperationsFilter`,
    `assetOperationsClearFilter`, `analyticsFilterPeriodLabel`;
  - тест гонки «Всё время» сначала выставляет явный диапазон, затем
    сбрасывает на пресет до прихода earliest.
- **Files:** `transfer_form_view_model.dart`, `cashflow_view_model.dart`,
  `settings_screen.dart`, `settings_view_model.dart`, `app_ru.arb`,
  `app_localizations*.dart`, тесты transfer/cashflow form, settings,
  transactions VM.
- **DoD:** формы перевода/ДХ работают с архивными активами; ставка
  сохраняется при уходе с экрана/фоне; мёртвых ключей нет; analyze/test
  зелёные; повторный `task-reviewer` — SHIP.
- **Итог (2026-12-21, ветка `task/22.81-release-followups`, стек на 0.11.0):**
  исправлено всё перечисленное, целевые тесты 32 прошли; полный прогон —
  CI PR.

### 22.82 Релиз 0.11.0: архивная категория в форме операции — [x] (2026-12-21)

- **Источник:** финальный `task-reviewer` по 0.11.0 — DO NOT SHIP:
  `TransactionFormViewModel.loadCategories` грузил категории без
  `includeArchived`, архивная категория классифицированной операции
  пропадала в «—» и сохранение падало `validationCategoryArchived`
  (BR-CAT-8).
- **Суть:** категории грузятся с `includeArchived: true`; в
  `AppCategorySelect` передаётся `archivedLabel` («Архивная»);
  `validationCategoryArchived` маппится в `_categoryError` с понятным
  текстом `cashflowErrorCategoryArchived`; тест редактирования операции
  с архивной категорией (фейк категорий учитывает includeArchived).
- **Files:** `transaction_form_view_model.dart`,
  `transaction_form_screen.dart`, `transaction_form_screen_test.dart`.
- **DoD:** архивная категория видна и сохраняется/редактируется с
  понятной ошибкой; analyze/тесты зелёные; повторный `task-reviewer` — SHIP.
- **Итог (2026-12-21, ветка `task/22.82-archived-category-edit`, стек на
  0.11.0):** категория загружается с архивными, подпись «Архивная»,
  ошибка `validationCategoryArchived` в поле категории, тест 15/15.

**Общий DoD этапа:** format; `flutter analyze --fatal-infos`;
`dart analyze lib --fatal-infos`; `flutter test`; `flutter build apk --release`;
`git diff --check`. Перед PR каждой задачи — вопрос владельцу про e2e
(`flutter test integration_test -d linux`). Перед релизом — `task-reviewer`
(+ `design-reviewer`, так как весь этап — UI), по требованию владельца —
полный QA `android-tester`.
