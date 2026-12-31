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
| 26 | Цвета сущностей, размеры контролов, аналитика, scroll-aware, скрытие сумм, налог с ЦБ, фиксы Главной и фильтра активов | 26.1–26.9 | ✅ | 2026-12-24: все 26.1–26.9 закрыты (`[x]`+дата), PR #218 влит в `main` (релиз v0.14.0) |
| 27 | Главная (навигация, pull-to-refresh), ставка ЦБ и налог, аналитика по категориям | 27.1–27.6 | ✅ | 2026-12-25: все 27.1–27.6 закрыты (`[x]`+дата), PR #228–#233 влиты в `release/0.15.0` (релиз v0.15.0, PR #249) |
| 28 | Фильтры Операций, мультиселект активов и сравнение активов по TASKS.md | 28.1–28.6 | ✅ | 2026-12-25: все 28.1–28.6 закрыты (`[x]`+дата), PR #234–#239 влиты в `release/0.15.0` (релиз v0.15.0, PR #249) |
| 29 | Месячные ставки ЦБ с пагинацией, ранняя предзагрузка курсов, лимит налога, чипсы фильтра, диаграммы категорий, тост над баром, перенос ключевых ставок в Справочники, возврат категории из архива и фиксы релизных ревью | 29.1–29.9 | ✅ | 2026-12-25: все 29.1–29.9 закрыты (`[x]`+дата), PR #240–#248 влиты в `release/0.15.0` (релиз v0.15.0, PR #249); полный QA android-tester не проводился (решение владельца) |
| 30 | Единый вид селектов — anchored-попап | 30.1 | ✅ | 2026-12-29 |
| 31 | Вынос дизайн-системы в пакет glfuikit | 31.1–31.5 | ✅ | 2026-12-29: 31.1–31.4 закрыты (`[x]`+дата), пакет переименован в `glfuikit` и опубликован на pub.dev (исходный репозиторий `garryk3/flutter-uikit`); 2026-12-31: 31.5 — обновление до `glfuikit 0.4.0` и замена локальных копий компонентов |

Завершённые этапы 1–29 — `PLAN_ARCHIVE.md`.

### 30.1 Единый вид селектов — anchored-попап — [x] 2026-12-29

- **Суть:** все однозначные селекты (`AppSelect`, `AppCurrencySelect`,
  `AppCategorySelect`, `AppAssetSelect` через `AppSelectControl`) всегда
  открывают anchored-попап у поля (`adaptiveOverlay: false`), без
  adaptive-конверсии в шторку на Android — единое поведение вне и внутри
  диалогов. Системный BACK по-прежнему сначала закрывает попап: `PopScope`
  в `AppSelectControl` отслеживает открытый `OverlayCompleter`.
- **Files:** Modify: `lib/uikit/app_select.dart`,
  `lib/uikit/design/inputs.md`,
  `lib/core/features/onboarding/ui/onboarding_gate.dart`, `PLAN.md`.
  Test: `test/uikit/inputs_test.dart`,
  `test/core/features/onboarding/onboarding_test.dart`.
- **DoD:** общий DoD (e2e перед PR не запускались — решение владельца);
  format, analyze-гейты, `flutter test` зелёные.
  Commit: `task/30.1: единый вид селектов — anchored-попап`.
### 31.1 Вынос дизайн-системы в пакет `glfuikit` — [x] 2026-12-29

- **Суть:** превратить `lib/uikit/` и `lib/app/theme/` в переиспользуемый
  pub-пакет (переименован в `glfuikit`, опубликован на pub.dev `0.2.0`) в
  репозитории `/mnt/D/worktrees/flutter-uikit`: тема, компоненты,
  контракты, тесты, gallery-example и CI. Убрать связность с FinanseApp:
  локализация через `UIKitStrings` с русскими дефолтами и переопределением,
  seed/тема параметризуются потребителем, `AppPeriodField` остаётся в
  приложении из-за доменных `LocalDate`/`DateRange`. Универсальный
  `AppNavigationBar` входит в пакет и работает только с переданными
  `IconData`/destinations и callback, без иконок и маршрутов FinanseApp.
- **Files:** Create: `/mnt/D/worktrees/flutter-uikit/{pubspec.yaml,analysis_options.yaml,README.md,CHANGELOG.md,LICENSE,lib/**,doc/**,test/**,example/**,.github/workflows/ci.yml}`
  (docs пакета — `doc/` по конвенции pub).
  Modify: `PLAN.md`.
- **DoD:** `dart format`/`flutter analyze`/`flutter test` и
  `dart pub publish --dry-run` в пакете `glfuikit` зелёные (0 warnings, 1 hint
  про null-safety; репозиторий публичный, публикация `glfuikit 0.2.0` на
  pub.dev); тесты перенесены из
  `test/uikit` и `test/app/theme` без потери покрытия (кроме period-field →
  приложение). `AppNavigationBar` универсален (любые destinations/иконки/
  callback), есть gallery-example и тест кастомных `selectedIcon`.

### 31.2 Миграция FinanseApp на `glfuikit` — [x] 2026-12-29

- **Суть:** подключить пакет вместо локальных копий `lib/uikit/` и
  `lib/app/theme/`, перенести app-специфичное (seed/splash, маппинг
  `AppThemePreference`, `AppPeriodField` с доменными датами, l10n-мост
  `UIKitStrings` → `AppLocalizations`), заменить импорты и обновить
  документацию/гейты/CI-исключения.
- **Files:** Modify: `pubspec.yaml`, `analysis_options.yaml`,
  `lib/app/{app.dart,startup_splash.dart,splash_screen.dart}`,
  `lib/l10n/app_ru.arb`, `lib/core/**`, `test/**`, `DESIGN.md`, `AGENTS.md`,
  `README.md`, `docs/**`, `.github/workflows/ci.yml`, `PLAN.md`.
  Delete: `lib/uikit/**`, перенесённые `lib/app/theme/*`.
  Create: `lib/core/presentation/app_period_field.dart`,
  `lib/app/uikit_strings.dart`, `lib/app/splash_theme.dart`.
- **DoD:** общий DoD (format, analyze-гейты, `flutter test`, `flutter build apk --release`);
  `pubspec.yaml` указывает на pub-пакет `glfuikit: ^0.2.0` с pub.dev (исходный
  репозиторий `garryk3/flutter-uikit`); импорты — `package:glfuikit/glfuikit.dart`;
  CI резолвит зависимость без локального checkout.

### 31.3 Оценка выноса backup/import-export БД — [x] 2026-12-29

- **Суть:** проверить связность `lib/core/features/backup/**` с FinanseApp и
  зафиксировать рекомендацию: что параметризовать для отдельного пакета
  (application_id, schema version, имя файла/БД, channel, DB opener/migrator,
  тексты ошибок), что остаётся в приложении. Код не переносится.
- **Files:** Create: `docs/architecture/backup_extraction_assessment.md`.
  Modify: `PLAN.md`.
- **DoD:** документ с картой зависимостей, оценкой и предлагаемым API/этапами.
  Результат: `docs/architecture/backup_extraction_assessment.md` — выносимо в
  отдельный пакет (не в `glfuikit`) после параметризации
  `applicationId`/`schemaVersion`/candidate opener/имён файлов/канала/ошибки
  `otherApplication`; UI, l10n, DI, restart и `MainActivity` остаются в приложении.

### 31.4 Обновить `glfuikit` до 0.3.1 — [x] 2026-12-29

- **Суть:** поднять pub-зависимость `glfuikit` с `^0.2.0` до актуальной
  `^0.3.1` (палитры `classic`/`cheerful`, фикс `AppDatePickerField` на узких
  портретных экранах, реэкспорт потребительских символов `shadcn_flutter`),
  обновить lock и версии пакета в документации. Патч-релиз v0.15.1
  публикуется по упрощённой схеме — без ревью-гейтов и QA.
- **Files:** Modify: `pubspec.yaml`, `pubspec.lock`, `AGENTS.md`, `README.md`,
  `docs/PROJECT.md`, `docs/AGENTS_DETAILS.md`, `docs/REPO_CONTEXT.md`,
  `docs/design/README.md`, `PLAN.md`.
- **DoD:** `flutter pub get` резолвит `glfuikit 0.3.1`; релиз v0.15.1
  опубликован тегом и GitHub Release.

### 31.5 Обновить `glfuikit` до 0.4.0 и заменить локальные копии — [x] 2026-12-31

- **Суть:** поднять pub-зависимость `glfuikit` с `^0.3.1` до `^0.4.0`
  и заменить самописные копии компонентов, вынесенных в пакет, на его
  компоненты: `AppPeriodField` (доменный адаптер `DateRange`/`LocalDate` —
  `kit_date_adapter.dart`), `AppPinDots`/`AppPinKeypad`, `AppRevisionList`,
  `AppInfoGrid`, `AppCollapsibleFilterPanel`, `AppSkeletonList`,
  `AppInlineMessage`, `AppBreakdownSection`, `AppListCard`; обновить
  контракты `docs/design/` и документацию версии пакета.
- **Files:** Modify: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`,
  `.github/workflows/ci.yml`, `AGENTS.md`, `README.md`, `DESIGN.md`,
  `docs/**`, `PLAN.md`, `lib/core/**`, `test/**`, `integration_test/**`.
  Delete: `lib/core/presentation/app_period_field.dart`,
  `lib/core/features/applock/ui/pin_dots.dart`,
  `lib/core/features/applock/ui/pin_keypad.dart`,
  `lib/core/features/dashboard/ui/dashboard_info_grid.dart`,
  `test/core/presentation/app_period_field_test.dart`.
  Create: `lib/core/presentation/kit_date_adapter.dart`.
- **DoD:** `flutter pub get` резолвит `glfuikit 0.4.0`; `dart format`,
  `flutter analyze --fatal-infos`, `dart analyze lib --fatal-infos`,
  `flutter test` зелёные; локальных копий компонентов пакета не осталось.
