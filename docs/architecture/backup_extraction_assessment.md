# Оценка выноса backup/import-export БД (задача 31.3)

**Дата:** 2026-12-29  
**Статус:** оценка, код не переносится.  
**Вывод кратко:** backup-подсистема почти нейтральна по архитектуре, но
`LocalDatabaseBackupService` и `PlatformBackupFileGateway` сейчас жёстко завязаны
на FinanseApp (тип `AppDatabase`, его `application_id`/`schemaVersion`, имена
файлов, method channel `com.example.finanseapp/file_saver` и
`BackupValidationError.notFinanseApp`). После параметризации это хороший кандидат
в **отдельный пакет** (рабочее имя `flutter_sqlite_backup`), а **не** в
`flutter_uikit`: у него нет UI-зависимостей, но есть зависимость от Drift/SQLite,
нативных каналов и политики приложения. В FinanseApp должны остаться
конфигурация, UI/l10n, DI и перезапуск приложения.

## 1. Карта зависимостей

| Файл | Зависимости | Привязка к FinanseApp | Переиспользуемость |
|---|---|---|---|
| `lib/core/features/backup/domain/backup_service.dart` | чистый Dart | нет (только имена доменных типов) | **как есть** (`BackupFile`, `BackupService`, `BackupFileGateway`, `BackupShareOutcome`) |
| `lib/core/features/backup/domain/backup_exception.dart` | чистый Dart | имя варианта `BackupValidationError.notFinanseApp`; тексты ошибок — в UI-слое | **после переименования** `notFinanseApp` → `wrongApplication` (или `otherApp`) |
| `lib/core/features/backup/logic/backup_view_model.dart` | `signals`, domain backup | нет привязки к платформе/БД; `BackupStatusKind`/`BackupState` нейтральны | **как есть** (если пакет готов тянуть `signals`; либо оставить ViewModel в приложении как тонкий адаптер) |
| `lib/core/features/backup/data/local_database_backup_service.dart` | `dart:io`, `drift`, `path`, `path_provider`, `sqlite3`, `app_database.dart` | `AppDatabase` в `_migrateCandidate`; `appDatabaseApplicationId`; дефолт `installedSchemaVersion = appDatabaseSchemaVersion`; имена `finanseapp_backup_*`, `finanseapp.staging.*`, `finanseapp.candidate.*`, `finanseapp.rollback.*`; ошибка `notFinanseApp` | **после параметризации** (см. §2) |
| `lib/core/features/backup/data/platform_backup_file_gateway.dart` | `dart:io`, `file_picker`, `share_plus`, `flutter/services` | `MethodChannel('com.example.finanseapp/file_saver')`; iOS/desktop ветка на `FilePicker.saveFile` | **после параметризации канала** (конструктор `channelName`/`MethodChannel`) |
| `android/app/src/main/kotlin/com/example/finanseapp/MainActivity.kt` | Android SDK, Flutter embedding | имя пакета/канала `com.example.finanseapp/file_saver`, `requestCode = 4041`, `saveFile` | нативный host-код остаётся у приложения либо выносится в отдельный плагин; в пакет — только контракт канала |
| `lib/core/features/settings/ui/widgets/backup_section.dart` | `flutter_uikit`, `signals_flutter`, `AppLocalizations`, `BackupViewModel` | UI-строки `app_ru.arb`, предупреждение, confirm-диалог, restart-диалог, маппинг ошибок | **остаётся в приложении** (это feature UI и app copy) |
| `lib/l10n/app_ru.arb` | — | строки `backup*` | **остаётся в приложении** (пакет не содержит словаря; строки статусов/ошибок передаёт потребитель) |
| `lib/main.dart` (DI) | `ServiceLocator` | регистрация `BackupServiceFactory`/`BackupViewModel`, `appDatabaseFilePath`, `AppDatabase` | **остаётся в приложении** (конфигурация) |
| `lib/app/app_restart.dart` | Flutter/DI | перезапуск приложения после импорта | **остаётся в приложении** |
| `test/core/features/backup/*` | тесты FinanseApp | фикстуры `AppDatabase` | переносимая часть — после параметризации; интеграционные тесты БД — в приложении |

Дополнительно `android/app/src/main/AndroidManifest.xml` не требует
`MANAGE_EXTERNAL_STORAGE`/storage permissions — SAF-канал работает без них, это
нейтральное свойство подхода, его можно описать в README будущего пакета.

## 2. Что именно параметризовать

### 2.1. `LocalDatabaseBackupService`

Сейчас уже внедрены через конструктор:
`databaseProvider`, `databasePath`, `closeDatabase`, `installedSchemaVersion`
(дефолт из константы FinanseApp), `failOn`, `tempDirectory`, `clock`.

Не хватает следующих зависимостей:

1. **Идентичность БД**
   - `applicationId` (`int`) — вместо импорта `appDatabaseApplicationId`.
   - `expectedSchemaVersion` / `installedSchemaVersion` — оставить параметром без
    default-значения из `app_database.dart`.
2. **Открытие/миграция candidate** — сейчас `_migrateCandidate` создаёт
     `AppDatabase(executor: NativeDatabase(File(path)))` напрямую. Нужен callback:
     ```dart
     typedef BackupCandidateOpener = Future<void> Function(String path);
     ```
     (открыть БД по пути, выполнить миграцию/проверку `SELECT 1`, закрыть). Для
     FinanseApp реализация: `final db = AppDatabase(executor:
     NativeDatabase(File(path))); try { await db.customSelect('SELECT 1').get(); }
     finally { await db.close(); }`.
3. **Имена файлов и staging**
   - `filePrefix` (сейчас `finanseapp_backup_` / `finanseapp.staging/candidate/rollback`).
   - Суффикс `.pre-import`/`.sqlite` можно оставить контрактом пакета или
     вынести в опции; формат имени зафиксировать в README и тестах.
4. **Ошибки**
   - `BackupValidationError.notFinanseApp` → `BackupValidationError.otherApplication`
     (публичное API пакета не должно содержать имя FinanseApp).
   - `BackupStorageOperation` уже нейтрален.
5. **Платформенные зависимости**
   - `path_provider` нужен только для `getTemporaryDirectory()` — можно оставить как
     optional callback `tempDirectory`; пакет всё равно зависит от `path_provider`
     или принимает его. `sqlite3`/`drift` нужны для probe/opener; без Drift можно
     оставить только `sqlite3`, если opener делает приложение.
   - `VACUUM INTO` и проверки `PRAGMA integrity_check/application_id/user_version/
     foreign_key_check` — нейтральные и переносятся как есть.

### 2.2. `PlatformBackupFileGateway`

- Вынести имя канала в параметр конструктора (`MethodChannel channel` или
  `String channelName`) с дефолтом, который задаёт приложение:
  `com.example.finanseapp/file_saver` остаётся в FinanseApp-конфигурации.
- `pickDatabase`/`share`/`save` (desktop/iOS fallback через `FilePicker.saveFile`)
  уже нейтральны. Зависимости `file_picker`, `share_plus` — платформенные, но не
  FinanseApp-специфичные.
- Для Android-части в README пакета описать контракт канала (`saveFile`,
  `sourcePath`, `fileName` → `bool`) и требование `ACTION_CREATE_DOCUMENT`;
  сам `MainActivity.kt` либо остаётся в приложении, либо в будущем выносится в
  отдельный Flutter-плагин с method channel + Android implementation.
- Проверить требование `FlutterFragmentActivity`/`startActivityForResult` (в
  FinanseApp используется `FlutterFragmentActivity`).

### 2.3. `BackupViewModel` и `backup_service.dart`

- `BackupViewModel` не знает о FinanseApp; статусы перечислений нейтральны.
  Вариант A — включить его в пакет (зависимость `signals`), вариант B — оставить
  в приложении, а в пакет положить только domain/data. Предпочтительно **A**,
  чтобы не дублировать state machine, но решить при выделении пакета с учётом
  политики зависимостей (`signals` версии).
- `BackupFileGateway`/`BackupService`/`BackupValidationException` — перенести в
  пакет без изменений сигнатур (кроме переименования ошибки).

### 2.4. Что остаётся в FinanseApp

- `BackupSection` и все строки `app_ru.arb` (`backup*`), маппинг
  `BackupValidationError` → l10n (включая «Это не база FinanseApp» для
  `otherApplication`).
- DI-регистрация в `lib/main.dart`: `applicationId:
  appDatabaseApplicationId`, `installedSchemaVersion:
  appDatabaseSchemaVersion`, `candidateOpener` с `AppDatabase`, `databasePath:
  appDatabaseFilePath`, `channelName: 'com.example.finanseapp/file_saver'`.
- `MainActivity.kt` (или переход на плагин), `app_restart.dart`, confirm/restart
  диалоги, предупреждение о незашифрованном файле, интеграционные тесты с реальной
  схемой/миграциями FinanseApp.
- `docs/architecture/backup_and_updates.md` остаётся app-контрактом; в пакете —
  свой README про API/ограничения/SAF.

## 3. Предлагаемый API пакета (эскиз, не реализовывать в 31.3)

```dart
// package:sqlite_backup_backup (рабочее имя)
final class BackupDatabaseConfig {
  const BackupDatabaseConfig({
    required this.applicationId,
    required this.installedSchemaVersion,
    required this.databaseProvider,
    required this.databasePath,
    required this.closeDatabase,
    required this.openCandidate,
    this.filePrefix = 'backup',
    this.tempDirectory,
    this.failOn,
    this.clock,
  });
}

abstract interface class BackupService {
  Future<BackupFile> exportDatabase();
  Future<void> importDatabase(String sourcePath);
}

enum BackupValidationError {
  notADatabase,
  corrupted,
  schemaNewer,
  otherApplication,
  invalidReferences,
}

final class PlatformBackupFileGateway implements BackupFileGateway {
  const PlatformBackupFileGateway({
    MethodChannel channel = const MethodChannel('app/file_saver'),
  });
}
```

Публичный вход пакета: `BackupService`, `BackupFileGateway`,
`LocalDatabaseBackupService(config)`, `PlatformBackupFileGateway`,
`BackupViewModel` (если выбран вариант A), `BackupFile`, `BackupShareOutcome`,
`BackupValidationError/Exception`, `BackupStorageOperation/Exception`.

## 4. Этапы выноса (если владелец решит делать)

1. **Пакет + перенос domain/data (0.5–1 день):** создать репозиторий/пакет,
   перенести `backup_service.dart`, `backup_exception.dart` (переименовать
   `notFinanseApp`), `local_database_backup_service.dart` с конфигом,
   `platform_backup_file_gateway.dart` с параметром канала; перенести/адаптировать
   unit-тесты с fake БД/opener; README с SAF-контрактом и примером Android
   `MainActivity`.
2. **Миграция FinanseApp (0.5 дня):** заменить интерфейсы на пакетные, зарегистрировать
   `BackupDatabaseConfig` с `appDatabaseApplicationId`/`appDatabaseSchemaVersion`
   и `openCandidate` на `AppDatabase`; обновить `backup_section.dart` под
   `otherApplication`; сохранить все строки в `app_ru.arb`; тесты FinanseApp
   остаются интеграционными для реальной схемы.
3. **Опционально:** вынести Android-канал в отдельный плагин
   (`sqlite_backup_saver`), если понадобится второму приложению; до этого
   host-код в приложении.

## 5. Риски и ограничения

- **Публикация/CI:** как и `flutter-uikit`, пакет потребует решения владельца о
  видимости/публикации или git-зависимости; локальная `path`-зависимость в CI не
  разрешится без checkout соседнего репозитория.
- **Drift-версия:** `_migrateCandidate` должен использовать ту же версию Drift,
  что и приложение-потребитель; opener callback снимает эту связь, но версия
  `sqlite3`/Drift должна быть совместима в lockfile.
- **Нативный SAF:** поведение `ACTION_CREATE_DOCUMENT` и `startActivityForResult`
  зависит от host-активности; без плагина каждый потребитель обязан реализовать
  канал по README. Это главная причина не включать gateway в UI-пакет и не считать
  пакет полностью платформенно-независимым.
- **Имена файлов:** смена `finanseapp_backup_*` на `backup_*` — осознанное
  изменение пользовательских имён; для FinanseApp можно сохранить
  `filePrefix: 'finanseapp_backup'` в конфиге, чтобы не менять поведение.
- **Ошибка «не база FinanseApp»:** текст остаётся в `app_ru.arb`; переименование
  enum — breaking change только внутри FinanseApp (внешних потребителей ещё нет).

**Рекомендация:** выносить backup/import-export **в отдельный пакет** после
параметризации по §2, отдельным этапом (не в рамках `flutter-uikit`). Код 31.3 не
меняется; эта оценка фиксирует границы и объём будущей задачи.
