# docs/AGENTS_DETAILS.md — детали правил для агентов (читается по ссылке из AGENTS.md)

Сюда вынесены разделы `AGENTS.md`, которые нужны не каждой сессии: окружение,
generated-код, протокол `TASKS.md`, запуск тестировщика и дизайн-ревью,
симлинки opencode.

## Окружение

- Android-эмулятор: подходит **любой доступный AVD** (x86_64, Android 16); имя не пинить — берите первый из `~/Android/Sdk/emulator/emulator -list-avds` (на этой машине сейчас `flutter_pixel`), serial — из `adb devices`. adb: `~/Android/Sdk/platform-tools/adb`. Android SDK: `~/Android/Sdk`, NDK закреплён на `28.2.13676358`.
- JDK: Temurin 21 в `~/jdks/jdk-21.0.5+11` (поддерживается Gradle 9.1). Пин глобальный, на трёх уровнях: `~/.gradle/gradle.properties` → `org.gradle.java.home` (перекрывает автоопределение JDK из Android Studio для всех проектов машины), `JAVA_HOME` + `PATH` в `~/.profile`/`~/.bashrc`, и `flutter config --jdk-dir`.
- **Подводный камень (перенесённый опыт):** bundled `jbr` в Android Studio — это Java 25, а Gradle 9.1 держит максимум Java 24; стоит снять пин, и сборка упадёт с `Could not determine the dependencies of task ':app:compileFlutterBuildDebug'. > Index: 1, Size: 1`. Если каталог с JDK переедет или удалят, `org.gradle.java.home` начнёт указывать в пустоту и вернётся ровно эта же ошибка — чинится восстановлением JDK 21 и возвратом пути в пин.
- **Flutter в CI — плавающий stable, БЕЗ пина** (перенесённое решение): репо в ногу со стейблом; deprecation-волна (в референсе инцидент 2026-11-12 — внезапный подъём stable уронил CI) митигируется оперативным миграционным этапом, не пином. Локальный SDK может отставать от CI — синхронизировать при первых расхождениях гейтов.
- Integration-тесты (`integration_test/`) в CI НЕ прогоняются. Локально — на Linux desktop: `flutter test integration_test -d linux` (холодный прогон пересобирает desktop-бандл — закладывайтесь generously; в референсе 20 тестов заняли 7m42s).
- **Пакет `flutter_uikit`:** подключается git-зависимостью из публичного репозитория `garryk3/flutter-uikit` на тег `v0.1.0` (см. `pubspec.yaml`), поэтому CI делает обычный `flutter pub get`. Для локальной правки пакета можно временно переключить зависимость на `path: ../flutter-uikit` (соседний checkout), но коммитить только git-зависимость.

## Generated code (commit it, CI never regenerates)

- Drift: `lib/core/database/app_database.g.dart` via `dart run build_runner build`. После изменения схемы — также дамп `drift_schemas/drift_schema_v<N>.json` (`dart run drift_dev schema dump ...`) — миграционных тестов нет, JSON — версионная запись.
- Аннотацию `@DriftDatabase` держать на классе БД, НЕ на top-level `const` — иначе drift_dev не видит БД.
- Если `build_runner` после смены схемы отдаёт stale/skipped outputs: `rm -rf .dart_tool/build` и пересборка.
- l10n: `app_localizations*.dart` генерируются из `lib/l10n/app_ru.arb`; коммитятся и исключены из анализа (`flutter gen-l10n` или автозапуск через `generate: true`).

## Симлинки opencode

`opencode` грузит markdown-агентов только из `.opencode/agents/` (gitignored). Держим их симлинками на `.agents/agents/`, чтобы opencode был синхронен с закоммиченными определениями:

```sh
# from repo root, if .opencode/agents is missing:
mkdir -p .opencode/agents
ln -sf ../../.agents/agents/task-reviewer.md   .opencode/agents/task-reviewer.md
ln -sf ../../.agents/agents/plan-review.md     .opencode/agents/plan-review.md
ln -sf ../../.agents/agents/release-manager.md .opencode/agents/release-manager.md
ln -sf ../../.agents/agents/android-tester.md  .opencode/agents/android-tester.md
ln -sf ../../.agents/agents/design-reviewer.md .opencode/agents/design-reviewer.md
```

## Работа с TASKS.md (входной ящик пользователя)

- `TASKS.md` (repo root) — локальный «ящик» для новых пожеланий: файл в git, содержит шапку-инструкцию; задачи дописываются списком.
- При новом запросе пользователя с задачами (особенно «прочитай TASKS.md / добавь в TASKS.md и выполни»):
  1. Сначала проанализировать задачи и **запланировать**: для каждой — рабочий план в `PLAN.md` (обязательный шаг перед реализацией), продолжая нумерацию этапов/задач.
  2. **Перенести задачи в `PLAN.md`** (секция текущего этапа, задачи `### NN.NN` с рабочими планами).
  3. **Очистить `TASKS.md`** — удалить содержимое, оставив шапку-инструкцию и отметку «задачи перенесены в PLAN.md, этап NN». Файл **не удалять** и **коммитить** вместе с правками PLAN.md.
- Реализация перенесённых задач — по обычной конвенции: ветка `task/NN.NN-<slug>` → PR → зелёный CI → squash merge.

## Релизная ветка и ревью (один раз на релиз)

- Этап ведётся в ветке `release/<version>` от `main`; задачи (`task/<NN.NN>-<slug>`) вливаются в неё squash-merge после зелёного CI. Слияние `release/<version>` → `main` — только после релизного ревью (см. `AGENTS.md`).
- **Ревью-гейты запускаются один раз на релиз, по релизной ветке, до слияния в `main`:** `task-reviewer`, `design-reviewer` (при UI-изменениях) и `plan-review`. Дифф — `git diff --name-status origin/main...release/<version>`; generated исключён (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `lib/l10n/app_localizations*.dart`, `test/generated_migrations/**`, `drift_schemas/**`).
- Ревьюерам **передавайте дифф/список файлов прямо в промпте** и просите не перечитывать `REPO_CONTEXT.md`/`DESIGN.md` целиком; полный `flutter test`/`flutter analyze` они не гоняют (это CI) — только точечные проверки под гипотезу.
- `release-manager` сливает `release/<version>` в `main` (merge-коммит, чтобы сохранить задачи), поднимает версию/тег и сжимает `PLAN.md`.

## Как запустить тестировщика (`android-tester`)

- **Короткий прогон (append сценариев):** **пачкой на этап** (перед релизным ревью), а не после каждой задачи — «запусти android-tester: добавь тест-кейсы для этапа <NN>». Агент только допишет новые сценарии в `TEST_PLAN.md` (TC-<NNN>, шаги, ожидаемый результат), полный прогон НЕ выполняет.
- **Полный QA-прогон:** «запусти android-tester: проверь все экраны» (или конкретную область). Стартует только по требованию пользователя или обязательно перед публикацией релиза. Агент сам поднимет эмулятор, соберёт/установит debug-сборку, обойдёт экраны, придумает stress-сценарии и запишет каждый сценарий в `TEST_PLAN.md`.
- **Задачи на фикс:** после прогона каждый найденный дефект (`FAIL`/`BLOCKED`) агент заводит как новую задачу в `PLAN.md` (продолжая нумерацию, без `✅`) — краткое описание, причина, ссылка на TC. Код не чинит.
- Ручной запуск вне агента: см. `.agents/agents/android-tester.md` (окружение, команды UI-взаимодействия, протокол `TEST_PLAN.md`).

## Как запустить дизайн-ревью (`design-reviewer`)

- Агент `.agents/agents/design-reviewer.md` — ревью UI против `DESIGN.md` по методу скилла `.agents/skills/impeccable` (только native-референсы `audit.native.md`/`android.md`): фаза A — дизайн (visual hierarchy, composition, типографика, цвет, состояния, microcopy, affordance, анти-«AI slop», mobile-минимум), фаза B — техаудит (a11y/touch targets, theming/хардкод, `restrict_raw_flutter`, перф UI, консистентность с пакетом `flutter_uikit` (`docs/design/`)). Вердикт `REDESIGN REQUIRED` и не закрытые `High` из `APPROVE WITH FIXES` блокируют слияние в `main`.
- Запуск: «запусти design-reviewer: ревью экрана <путь в lib/core/features/.../ui/>» (или ветки/задачи `NN.NN`). Формат отчёта, шкала severity и правила отсечения находок — в самом агенте; код агент не правит.
- Область ревью по умолчанию (запуск из-под релизной ветки) — **только изменённые и новые UI-файлы релиза** (`git diff --name-status origin/main...release/<version>`): `lib/core/features/**/ui/**`, `lib/app/theme/**`, UI-shell/router и `lib/l10n/app_ru.arb` (изменения пакета `flutter_uikit` ревьюятся отдельно в его репозитории); generated исключён; фокус прогона — 1–3 экрана/компонента; полный экран — по запросу владельца.
- Запуск с готовым диффом в промпте; полный `flutter test`/`flutter analyze` агент не гоняет (это CI).
- В opencode суб-агенты второго уровня недоступны (лимит глубины 1) — штатный режим двухфазный инлайн: вывод фазы A фиксируется текстом до детерминированной фазы B; degraded-banner не требуется.
- Скриншоты: если эмулятор доступен (`adb devices`) — агент снимает их сам по протоколу `android-tester`; иначе ревью по коду с явной пометкой «без визуального подтверждения». Полноценное редизайн-ревью экрана — со скриншотами.
