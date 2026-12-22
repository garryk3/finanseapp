# docs/REPO_CONTEXT.md — контекст репозитория для субагентов

Прочитайте этот файл в начале прогона. Пути не угадывать.

## Каркас и пути

- Git-корень = Flutter-пакет (`pubspec.yaml`, `lib/`, `test/`, `integration_test/`). Все `flutter`/`dart` команды — из корня репозитория.
- `lib/main.dart` → `lib/app/` (`ShadcnApp.router`, темы, ru-локаль), `lib/app/router.dart` (go_router), `lib/app/theme/` (дизайн-токены).
- `lib/core/`: `di/service_locator.dart` (manual DI), `features/<feature>/{data,ui}/` — контекстные виджеты в `ui/`.
- `lib/uikit/` — единый источник базовых компонентов (`AppScaffold`, `AppText`, `AppButton`, `AppSection`/`AppSectionHeader`, `AppCard`, `AppListTile`, `AppDialog`, `AppSpinner` и др. — полный список в `AGENTS.md`). Новый UI собирается только из них.
- Импорты вне `lib/uikit/` и `lib/app/theme/` — `package:flutter/widgets.dart` (базовые виджеты) и `package:shadcn_flutter/shadcn_flutter.dart` только через контракты `lib/uikit/`; сырые виджеты пакета в feature UI запрещены `restrict_raw_flutter`. Делегат локализации — `AppLocalizations.delegate`.
- Видимые строки — только через `lib/l10n/app_ru.arb` (ключи, не «голые» строки). Тесты проверяют русские строки `AppLocalizations`.

## Трекеры

- `PLAN.md` (корень): «Индекс этапов» + текущий этап. **Читать только секцию задачи**: `grep -n -E '^### NN\.' PLAN.md` → `sed -n 'A,Bp'`, не весь файл. Завершённые этапы — `PLAN_ARCHIVE.md` (только при необходимости). Стабильный техконтекст — `docs/PROJECT.md`.
- Статус задачи обновляется (`[x]` + дата) **до** открытия PR.
- `TEST_PLAN.md` (корень): накопительный ручной тест-план, ведёт `android-tester`. Протокол: `TC-<NNN>` (монотонно), статусы `PASS`/`FAIL`/`SKIP`/`BLOCKED`, даты `YYYY-MM-DD`, прошлые записи не трогать.
- `TASKS.md` — входной ящик пользователя (протокол — `AGENTS.md`).

## Правила стиля и архитектуры

Детали — `.agents/rules/FLUTTER.md`. Ключевое:

- State: `signals`/`signals_flutter`, `ChangeNotifier`, `ValueNotifier`. **Запрещены Riverpod/Bloc/GetX.** MVVM, manual DI (зависимости — через конструктор, не создаются внутри).
- Сырые Material-виджеты запрещены вне `lib/uikit/` (analyzer-плагин `restrict_raw_flutter`, гейт `dart analyze lib --fatal-infos`; список банов — `analysis_options.yaml`). Подавление `// ignore_for_file: type=lint` разрешено только в `lib/uikit/**`, `lib/app/theme/**`, `test/**`, `integration_test/**`.
- Generated-код коммитится, CI не перегенерирует: drift `*.g.dart` + дамп `drift_schemas/`, l10n `app_localizations*.dart`.
- Тесты зеркалят `lib/` под `test/`; DB-тесты — `AppDatabase(executor: NativeDatabase.memory())`.

## Субагенты (`.agents/agents/`)

- Ревью запускается **один раз на релиз, в релизной ветке** `release/<version>` (до слияния в `main`), по релизному диффу; generated-файлы вне области ревью.
- `task-reviewer` — ревью релизного диффа (вердикт SHIP / SHIP WITH FIXES / DO NOT SHIP).
- `design-reviewer` — ревью UI по `DESIGN.md` (вердикт APPROVE / APPROVE WITH FIXES / REDESIGN REQUIRED; не закрытые `High` из APPROVE WITH FIXES и `REDESIGN REQUIRED` блокируют слияние в `main`).
- `plan-review` — проверка `PLAN.md` перед релизом.
- `release-manager` — публикация релизов (слияние `release/<version>` → `main`, теги `v*`), сжатие `PLAN.md` после релиза.
- `android-tester` — ручной QA в Android-эмуляторе, ведёт `TEST_PLAN.md` (короткие прогоны — пачкой на этап).

Полные протоколы запуска — `AGENTS.md` и `docs/AGENTS_DETAILS.md`.
