# docs/PROJECT.md — стабильный технический контекст FinanseApp

Документ содержит краткий стек и ссылки на нормативные архитектурные контракты.
Живые задачи и статусы находятся только в `PLAN.md`.

## Стек

- Flutter / Dart stable без пина; Android 12+ (minSdk 31), Linux desktop для integration.
- `signals` + `signals_flutter`, MVVM; Riverpod/Bloc/GetX запрещены.
- SQLite через Drift; generated Drift/l10n и schema dumps коммитятся.
- Деньги — `decimal` + `rational` (exact-арифметика без `double`), на границе —
  int64 `minorUnits`; округление half away from zero один раз на итоге.
- `go_router`, `fl_chart`, `flutter_localizations` + `intl`, русская локаль.
- Manual DI через конструкторы, feature-first внутри `lib/core/features/`.
- UI-ядро `shadcn_flutter` (`ShadcnApp.router`, пресет Zinc + бренд-токен primary); светлая и тёмная темы, M3-имена ролей сохранены только как совместимость токенов.
- `video_player` — только видео-заставка холодного старта (`assets/video/finsplash.mp4`,
  muted, ≤2.5 с, Android only); на Linux подменяется статичным/пропускается.
- Дизайн-система — пакет `flutter_uikit` (публичный `garryk3/flutter-uikit`, тег `v0.1.0`, `package:flutter_uikit/flutter_uikit.dart`); app-специфичные токены — `lib/app/theme/` (`AppBrandTheme`, `AppSplashTheme`, `appThemeModeOf`). Analyzer guard `restrict_raw_flutter` обязателен.
- Offline-first; сеть нужна для точных курсов ЦБ РФ и ручной проверки GitHub Updates.
- Защита доступа (12.5): `local_auth` (биометрия, graceful fallback на PIN),
  `flutter_secure_storage` (хэш PIN и флаги вне БД — backup их не переносит),
  `crypto` (PBKDF2-HMAC-SHA256 для salted hash PIN).
- CI: format, оба analyze-гейта, unit/widget tests и release APK; releases по тегам `v*`.
  versionCode релизного APK = `+N` из `pubspec.yaml` (не номер запуска workflow), иначе обновления
  поверх локальных сборок отклоняются как downgrade.
- Подпись: временный upload-ключ (`android/app/upload-keystore.jks`). Первая установка поверх
  debug-подписанной сборки невозможна (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) — нужен одноразовый
  `adb uninstall`/удаление приложения (данные экспортируйте заранее), далее обновления ставятся.

## Архитектурные контракты

Начинать с `docs/architecture/README.md`. Нормативные документы:

- `../PRODUCT.md` — пользователь, scope, принципы и accessibility.
- `architecture/business_rules.md` — канонические BR и матрица покрытия.
- `architecture/domain_model.md` — entities, drafts, repositories, use cases, ViewState.
- `architecture/calculations.md` — формулы и 36 числовых эталонов.
- `architecture/file_structure.md` — целевые пути lib/test/integration/drift_schemas.
- `architecture/data_schema.md` — Drift v1, constraints, indexes и DB-транзакции.
- `architecture/navigation_and_screens.md` — routes, экраны, prefill и состояния.
- `architecture/backup_and_updates.md` — SQLite export/import, rollback, SAF, GitHub Releases.
- `design/README.md` — контракты компонентов пакета `flutter_uikit` (копия `doc/` пакета).
- `../DESIGN.md` — визуальная система FinanseApp.

## Ключевые решения

- Деньги — integer minor units; курсы — Decimal TEXT; операции — LocalDate `yyyy-MM-dd`;
  timestamps — UTC. `rateToRub` означает RUB за единицу валюты, конвертация в RUB — умножение.
- RUB snapshot неизменяем; пользовательская базовая валюта применяется только к отчётам.
- Current projections отделены от append-only revisions; create/edit/delete атомарны.
- Cashflow и asset transactions имеют разные итоги. Единственная связь —
  `cashflow_entries.assetTransactionId`; reverse join производный.
- Перевод — две ноги transfer group, никогда не доход/расход. Отрицательный баланс запрещён.
- Backup проверяется до закрытия текущей БД; candidate мигрируется отдельно, rollback snapshot
  восстанавливает старые данные при любой ошибке replace/reopen/rebuild.
- Импорт/обновления находятся в Settings; backup не является облачной синхронизацией.

## Текущее состояние (v1)

Реализованы этапы 1–10 и задачи 11.1–11.8, 11.10–11.11: доменные деньги/даты, Drift v1
(17 таблиц, ревизии и триггеры), активы/счета/инвестиции/недвижимость, операции/переводы,
денежный поток, цели, аналитика, Dashboard, backup/restore, обновления GitHub, app lock,
golden/BR-тесты, Linux e2e и Android QA. 11.4 закрывает release readiness, 11.9 — ручные
проверки на устройстве (v1 не блокирует). Целевое дерево — `architecture/file_structure.md`.

Ключевые ограничения v1: только Android (Linux — для e2e), backup не зашифрован,
временный `TEMP_KEY` для подписи, нет облачной синхронизации, курсы ЦБ требуют сети.

Налог на вклады (26.7): налог = `max(0, проценты за год − 1 000 000 ₽ ×
макс. ключевая ставка ЦБ на 1-е число месяцев года) × ручная ставка / 100`;
для не-RUB базовой валюты рублёвый лимит пересчитывается по её курсу к RUB.
Ключевые ставки загружаются с ЦБ (SOAP `DailyInfo.KeyRate`) при отсутствии
ставки за текущий месяц и редактируются вручную в Настройках. Расчёт только
для налоговых резидентов РФ, прогрессивная шкала и нерезиденты не
моделируются; исключения (вклады со ставкой ≤1 %, эскроу, иностранные банки
без вычета лимита) в модели активов не выделяются и не рассчитываются.

## Окружение

- Android-эмулятор: любой доступный AVD (x86_64, Android 16), SDK `~/Android/Sdk`; имя AVD не пинится (список: `emulator -list-avds`).
- JDK 21 (Temurin); детали окружения — `docs/AGENTS_DETAILS.md`.
- Integration: `flutter test integration_test -d linux`, только после вопроса владельцу
  перед PR; в CI не запускаются.
