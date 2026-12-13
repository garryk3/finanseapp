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
   `origin/main...release/<NN>` (перед слиянием в `main`): `task-reviewer`, при UI — также
   `design-reviewer`; DO NOT SHIP/REDESIGN REQUIRED блокирует. Короткий `android-tester`
   (append-only `TEST_PLAN.md`) — пачкой на этап перед релизным ревью.
6. Каждая задача — ветка `task/<NN.NN>-<slug>` **из `release/<NN>`** (PR в `release/<NN>`),
   sync только `git merge origin/release/<NN>`. Слияние `release/<NN>` → `main` — после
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
| 22 | Миграция дизайн-системы на shadcn_flutter | 22.1–22.9 | ⏳ | 22.1–22.4 ✅ 2026-12-13 |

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

**Задачи (в порядке зависимостей, каждая зелёная по DoD):**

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

### 22.5 uikit: контейнеры, навигация и оверлеи

- **Приоритет/зависимости:** P1; после 22.4 (перекрывает общие зависимости).
  Меняет 17 файлов.
- **Суть:** `app_scaffold`, `app_top_app_bar`, `app_navigation_bar`,
  `app_navigation_rail`, `app_dialog`, `app_bottom_sheet`, `app_snack_bar`,
  `app_popup_menu`, `app_list_tile`, `app_card`, `app_ink_well`,
  `app_divider`, `app_tooltip`, `app_progress`, `app_spinner`,
  `app_refresh_indicator`, `app_floating_action_button`.
- **Ключевые замены:** `Scaffold(appBar/floatingActionButton/bottomNavigationBar/
  drawer)` → `Scaffold(child, headers, footers)` (шапка/подвал — через
  `headers:`/`footers:`, FAB и drawer — композицией: FAB в shadcn отсутствует);
  `AppBar` → shadcn `AppBar` (**не** `PreferredSizeWidget` — `AppTopAppBar`
  теряет `preferredSize`, выравнивание через `headers`); `showDialog` →
  `showOverlay(ctx, DialogConfiguration(), builder: AlertDialog(…))`
  (`showDialog` в пакете нет); `showModalBottomSheet` → `showOverlay(ctx,
  SheetConfiguration(…), builder: SheetContainer(…))` (проверено: закрывается
  back); `SnackBar/ScaffoldMessenger` → `showToast`; `ListTile` → `Basic`;
  `RefreshIndicator` → `RefreshTrigger`; `CircularProgressIndicator/
  LinearProgressIndicator` → shadcn-аналоги; `Tooltip` → shadcn `Tooltip`.
- **Контракт:** K1; `AppScaffold(title:/appBar:)` сохраняет сигнатуру.
- **Files:** Modify — 17 файлов `lib/uikit/` + их тесты.
- **DoD:** общий DoD.

### 22.6 Ядро: ShadcnApp, шим вызовов, feature-код, тесты

- **Приоритет/зависимости:** P0-блокер релиза; после 22.5 — все uikit мигрированы.
- **Суть:** финальный переход:
  - `MaterialApp.router` → `ShadcnApp.router` (локализация ru, dark theme,
    `routerConfig`); `startup_splash`/`splash_screen` — `AnnotatedRegion` остаётся.
  - Шим для call-site'ов: `Theme.of(context).textTheme` (86) и
    `colorScheme.onSurfaceVariant/error/onSurface/…` (65), `scrollbarTheme` (2),
    `.extension<>` (2) — расширения на shadcn `ThemeData`/`ColorScheme`.
  - Feature/app: 50 файлов — `Icons.*` → `LucideIcons.*` (36), `Theme.of` (26),
    `MaterialPageRoute` (1), `Colors.` (1); смена импортов `material_ui` →
    `shadcn_flutter`/uikit.
  - Тесты: `test/uikit/` (8 файлов / 1 719 LOC — переписать), правки
    feature-тестов, `test/generated_migrations` не трогаем.
- **Контракт:** K2 — больше ничего в feature не меняем; K5.
- **Files:** Modify — `lib/app/**`, 50 файлов `lib/core/**`, `test/**`;
  Create — шим-расширения `lib/app/theme/`.
- **DoD:** общий DoD; e2e — по отдельному вопросу владельцу перед PR.

### 22.7 Уборка: material_ui и cupertino_icons из pubspec

- **Приоритет/зависимости:** P2; после 22.6, когда `material_ui` никто не импортирует.
- **Суть:** убрать `material_ui` и `cupertino_icons` из `dependencies`
  (`material_ui`/`cupertino` останутся транзитивно у `go_router`/`fl_chart` —
  это нормально, наш код их не импортирует); проверить `restrictedLibraryUriPrefixes`
  (снять `package:material_ui/`, оставить `package:flutter/` и `package:shadcn_flutter/`).
- **Files:** Modify — `pubspec.yaml`, `pubspec.lock`,
  `vendor/restrict_raw_flutter/lib/src/utils/restricted_uris.dart`.
- **DoD:** общий DoD; `grep -r "material_ui" lib test` пуст (кроме комментариев).

### 22.8 Документация дизайн-системы

- **Приоритет/зависимости:** P2; после 22.7.
- **Суть:** переписать контракты под shadcn: `lib/uikit/design/README.md` и
  `lib/uikit/design/*.md`, `DESIGN.md` (§2 цвета — shadcn `ColorScheme`,
  компоненты — shadcn-аналоги), `lib/uikit/uikit.dart` (шапка-докоммент).
- **Files:** Modify — `lib/uikit/design/*.md`, `DESIGN.md`, `lib/uikit/uikit.dart`.
- **DoD:** общий DoD; документация не противоречит коду.

### 22.9 Доработки по диктовке владельца

- **Приоритет/зависимости:** P1; визуальные правки по итогам ручного прогона
  (Linux hover / Android tap). Список пополняется диктовкой владельца; каждый
  пункт получает `[ ]`/`[x]` и дату. Правки карточек/контейнеров делать в рамках
  22.5 (переписывание `AppCard`), чтобы не исправлять одно и то же дважды.
- **Пункты:**
  - [ ] **Главная, карточка «Аналитика» (net worth):** при наведении hover-подсветка
    прямоугольная — не повторяет радиус карточки (`AppRadii.card`, 16) и выходит
    за скругления. Причина: `AppCard` оборачивает `Material(shape: …,
    clipBehavior: antiAlias)` в `InkWell` без `borderRadius`/клипа, поэтому
    ink/hover-слой рисуется вне формы карточки. Ожидание: hover/ripple/focus
    клипаются по радиусу карточки на всех tappable-карточках (Dashboard summary,
    Активы, Цели, Настройки); в shadcn-версии — `Clickable` с радиусом или
    `ClipRRect`.
  - [ ] **Главная, «Быстрые действия»:** кнопки «Доход»/«Расход» (`tonal`) и
    «Перевод» (`outlined`) визуально не отличаются по цвету; раньше `tonal` был
    заметно залит (`secondaryContainer` M3). Причина: в 22.4 `tonal` →
    shadcn `SecondaryButton` (нейтральный `secondary`, почти совпадает с фоном
    карточки), `outlined` → `OutlineButton` (прозрачный + border) — в светлой
    теме оба выглядят одинаково. Ожидание: вернуть цветовую иерархию
    filled > tonal > outlined: `tonal` — заметная заливка из семантических
    токенов (secondaryContainer-аналог), `outlined` — прозрачный с бордером.
    **Регрессия 22.4 — исправлять в ветке `task/22.4-uikit-controls` до PR.**
  - [ ] **Форма расхода (`CashflowForm`), табы «Расход/Доход»:** в тёмной теме
    невыбранный сегмент `AppSegmentedControl` сливается с фоном страницы
    (transparent `Toggle` на `surface`), не читается как таб. Ожидание: фон,
    отличный от страницы, — общий трек группы (`scheme.muted`/`secondary` +
    padding) либо заливка неактивного сегмента; выбранный — контрастнее;
    проверить светлую/тёмную темы, контраст текста ≥4.5:1. Касается всех
    сегментов (Операции, Аудит, Категории, Аналитика). **Регрессия 22.4 —
    исправлять в ветке `task/22.4-uikit-controls` до PR.**
  - [ ] **Селекты форм (страница расхода и всё приложение):** логические селекты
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
    **Доработка 22.4 — ветка `task/22.4-uikit-controls` до PR.**
- **Контракт:** K1, K4; вид — DESIGN.md §4 (карточка: radius 16, без теней).
- **Files:** Modify — `lib/uikit/app_card.dart`, `lib/uikit/app_button.dart`,
  `lib/uikit/app_segmented_control.dart`, `lib/uikit/app_select.dart`,
  `lib/uikit/app_asset_select.dart`, `lib/uikit/app_category_select.dart`,
  `lib/uikit/app_currency_select.dart` (+ `app_summary_card.dart` при
  необходимости); тест — клип hover/ripple в `test/uikit/` без golden.
- **DoD:** общий DoD; визуальная проверка на Linux (hover) и Android (ripple/tap).

**Общий DoD этапа:** format; `flutter analyze --fatal-infos`;
`dart analyze lib --fatal-infos`; `flutter test`; `flutter build apk --release`;
`git diff --check`. Перед PR каждой задачи — вопрос владельцу про e2e
(`flutter test integration_test -d linux`). Перед релизом — `task-review`
(+ `design-reviewer`, так как весь этап — UI), по требованию владельца —
полный QA `android-tester`.
