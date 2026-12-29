# AGENTS.md — ядро правил FinanseApp

Краткие правила, нужные каждой сессии. Детали по ссылкам:
- `docs/AGENTS_DETAILS.md` — окружение (JDK/эмулятор/NDK), generated-код, протокол `TASKS.md`, запуск `android-tester`/`design-reviewer`, симлинки opencode.
- `docs/REPO_CONTEXT.md` — контекст репозитория для субагентов (читают целиком при старте).
- `docs/PROJECT.md` — стек и принятые решения. `DESIGN.md` — дизайн-система.

## Repo layout

- **Git root = Flutter package root** (`pubspec.yaml`, `lib/`, `test/`, `integration_test/`). Все `flutter`/`dart` команды — из корня.
- Трекеры: `PLAN.md` (живой план), `PLAN_ARCHIVE.md` (архив этапов), `TASKS.md` (ящик пользователя), `TEST_PLAN.md` (накопительный тест-план, ведёт `android-tester`).
- Дизайн-система — внешний пакет `glfuikit` (`package:glfuikit/glfuikit.dart`, pub.dev `glfuikit 0.3.1`, исходный репозиторий `garryk3/flutter-uikit`); `lib/app/theme/` содержит только app-специфичные токены (`AppBrandTheme.seedColor`, `AppSplashTheme`, `appThemeModeOf`).
- `.agents/`: `rules/FLUTTER.md` (стиль/state), `skills/` (скиллы), `agents/` (субагенты). `rules/FLUTTER.md` соблюдать: native-first state (signals, `ChangeNotifier`, `ValueNotifier`), **без Riverpod/Bloc/GetX**, MVVM, manual DI.

## Как читать PLAN.md

**Не читать целиком** — найди секцию задачи (`grep -n -E '^### NN\.' PLAN.md`) и прочитай только её диапазон (`sed -n 'A,Bp' PLAN.md`). Статус задачи (`[x]` + дата) обновляется при завершении, **до открытия PR**. Рабочий план задачи записывается в `PLAN.md` **до начала кода**.

## Commands (CI in `.github/workflows/ci.yml` is the source of truth)

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool integration_test
flutter analyze --fatal-infos
dart analyze lib --fatal-infos   # гейт restrict_raw_flutter; таргет `lib` ОБЯЗАТЕЛЕН (Dart 3.14: плагин-диагностики отдаются только при каталоге-таргете, dart-lang/sdk#64208)
flutter test
flutter build apk --release
```

- Single test: `flutter test test/<path>_test.dart`. e2e (`integration_test/`) в CI не прогоняются — локально `flutter test integration_test -d linux` (долго на холодном прогоне; подробности — детали).
- Stack: Flutter/Dart stable (без пина), `drift`, `signals`/`signals_flutter`, `go_router`, `fl_chart`, `flutter_localizations`, UI-ядро `shadcn_flutter` (`ShadcnApp`), виджеты и тема — из пакета `glfuikit` (pub-зависимость `glfuikit: ^0.3.1` с pub.dev). Окружение и подводные камни — `docs/AGENTS_DETAILS.md`.

## Workflow & conventions

- Язык репо — русский: `PLAN.md`, commit messages (`task/NN.NN: <описание> (#PR)`), UI-строки — только через `lib/l10n/app_ru.arb`.
- **Модель этапа — релизная ветка:** этап ведётся в `release/<version>` от `main`, где `<version>` — **полная версия следующего релиза приложения** (не номер этапа плана; напр. для следующего минорного после 0.10.0 — `release/0.11.0`). Уровень подъёма версии (минорный/патч) определяет владелец при создании ветки; `release-manager` при публикации поднимает `pubspec.yaml` ровно до версии ветки и ставит тег `v<version>`. Задача = ветка `task/<NN.NN>-<slug>` от `release/<version>` → PR **в `release/<version>`** → зелёный CI → squash merge, в порядке зависимостей. Перед коммитом/PR ветка синхронизируется с `origin/release/<version>` через **`git merge origin/release/<version>` (никогда не `rebase`)**; реальный diff задачи — только фактически изменённые файлы (`git diff --name-status origin/release/<version>..HEAD`). `release/<version>` периодически синхронизируется с `origin/main` тем же merge.
- **Пока проверяется PR — не простаивать:** статус CI/ревью контролирует `watch_pull_request` (спит между проверками, разбудит при зелёном/красном/конфликте/комментарии), а в это время начинай **следующую задачу этапа** в новой ветке. Задача, зависящая от открытого PR, ветвится от его ветки (stack); нижний PR сливается первым, верхний потом синхронизируется обычным `git merge origin/release/<version>`. Независимые задачи ветвятся от `release/<version>` как обычно. CI **не ждать вхолостую** — без `sleep`, циклов ожидания и `gh --watch`.
- **Перед открытием PR — проверить очередь:** посмотреть незакрытые PR в `release/<version>`; если у какого-то валидация успешна (зелёный CI) — сначала смержить его (squash, в порядке зависимостей), и только потом открывать следующий PR. Незакрытые PR с успешной валидацией не накапливать.
- **Состояние задачи в `PLAN.md` — до открытия PR, а не после.**
- **Перед PR спросите пользователя, запускать ли e2e** (`flutter test integration_test -d linux`). Молча не запускать и не пропускать вопрос нельзя.
- **Перед публикацией релизного тега спросите владельца, нужен ли полный QA-прогон android-tester** (~час; иначе релиз на unit-тестах и CI). Отказ не блокирует релиз; молчать нельзя.
- **Гейты ревью (субагенты, `.agents/agents/`) — один раз на релиз, в релизной ветке:**
  - Перед слиянием `release/<version>` → `main` — **`task-reviewer`** по релизному диффу (`git diff --name-status origin/main...release/<version>`); вердикт `DO NOT SHIP` блокирует слияние.
  - Если в релизе есть UI-изменения в `lib/` — также **`design-reviewer`** по тем же diff-файлам; вердикт `REDESIGN REQUIRED` блокирует, а не закрытые `High` из `APPROVE WITH FIXES` обязательны до слияния в `main`.
  - Область ревью — только изменённые/новые файлы; generated исключён (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `lib/l10n/app_localizations*.dart`, `test/generated_migrations/**`, `drift_schemas/**`). Ревьюеры **не** запускают полный `flutter test`/`flutter analyze` (это CI) — только точечные проверки под гипотезу; родитель передаёт им готовый дифф/список файлов в промпте.
  - **Перед релизом — `plan-review`** (задачи с `[x]`+датой и рабочими планами в `PLAN.md`).
  - **Слияние и публикация — `release-manager`**: `release/<version>` → `main`, версия, тег; **после релиза** сжимает `PLAN.md` (завершённые этапы → `PLAN_ARCHIVE.md`, индекс и нумерация сохраняются).
  - **`android-tester` коротким прогоном** дополняет `TEST_PLAN.md` (только append сценариев) — **пачкой на этап** (перед релизным ревью), не после каждой задачи. Полный QA — по требованию или перед релизом.
- **UI — только через `glfuikit`** (`package:glfuikit/glfuikit.dart`): заголовки секций — `AppSectionHeader`/`AppSection`, primary CTA — `AppButton` (без градиентов), карточки/списки — `AppCard`/`AppListTile`. Полный каталог контрактов — `docs/design/README.md` (копия docs пакета); правила запрета сырых Material-виджетов (`restrict_raw_flutter`: `Text`→`AppText`, `Scaffold`→`AppScaffold`, `FilledButton`→`AppButton`, `Colors.*`/`Color(...)` вне theme — запрещены и т.д.) — в `analysis_options.yaml` и CI-гейтах; зоны исключения — `lib/app/theme/**`, `lib/core/presentation/app_period_field.dart`, `test/**`, `integration_test/**`.
- Generated-код коммитится (drift, l10n) — команды и тонкости: `docs/AGENTS_DETAILS.md`.
