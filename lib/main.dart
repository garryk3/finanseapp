import 'dart:async';

import 'package:finanseapp/app/app_restart.dart';
import 'package:finanseapp/core/database/app_database_path.dart';
import 'package:finanseapp/core/features/backup/data/local_database_backup_service.dart';
import 'package:finanseapp/core/features/backup/data/platform_backup_file_gateway.dart';
import 'package:finanseapp/core/features/backup/domain/backup_service.dart';
import 'package:finanseapp/core/features/backup/logic/backup_view_model.dart';
import 'package:finanseapp/core/features/settings/data/github_update_service.dart';
import 'package:finanseapp/core/features/settings/logic/update_check_view_model.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/di/register_core_services.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/features/applock/data/local_auth_biometric_gateway.dart';
import 'package:finanseapp/core/features/applock/data/secure_storage_applock_storage.dart';
import 'package:finanseapp/core/features/applock/domain/applock_service.dart';
import 'package:finanseapp/core/features/applock/logic/applock_controller.dart';
import 'package:finanseapp/core/features/analytics/domain/analytics_queries.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_view_model.dart';
import 'package:finanseapp/core/features/applock/logic/applock_settings_view_model.dart';
import 'package:finanseapp/core/features/applock/logic/applock_view_model.dart';
import 'package:finanseapp/core/features/app_info/ui/not_found_view_model.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_view_model.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_view_model.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/startup_data_preloader.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/settings/ui/about_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/settings_view_model.dart';
import 'package:finanseapp/core/features/goals/domain/goal_repository.dart';
import 'package:finanseapp/core/features/goals/ui/goals_view_model.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_catchup_service.dart';
import 'package:finanseapp/core/features/settings/ui/more_view_model.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart' as intl_date_data;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // `ShadcnApp` (22.6) не ставит material-делегаты локализации, а intl-локали
  // дат («LLLL yyyy» в аналитике и property-секции) без инициализации бросают
  // LocaleDataException. Локаль приложения одна — ru.
  await intl_date_data.initializeDateFormatting('ru');
  runApp(AppRestartHost(build: buildAppLocator));
}

Future<ServiceLocator> buildAppLocator() async {
  final ServiceLocator locator = ServiceLocator();
  await registerCoreServices(locator);
  // Ранняя предзагрузка курсов и ключевой ставки (этап 29): стартует сразу
  // после сборки DI — во время splash и до PIN-экрана, не дожидаясь
  // монтирования FinanseApp.
  unawaited(locator.get<StartupDataPreloader>().start());
  // Догоняющая генерация не блокирует первый кадр (BR-RC-11, D8).
  unawaited(locator.get<RecurringCatchupService>().catchUp());

  final storage = SecureStorageApplockStorage();
  final biometrics = LocalAuthBiometricGateway();
  final service = ApplockService(storage: storage);
  final controller = ApplockController(service: service);
  // Cold start (BR-Sec-6): до runApp известно, показан ли лок-скрин.
  await controller.init();

  locator
    ..registerFactory<DashboardViewModel>(
      () => DashboardViewModel(
        queries: locator.get<AnalyticsQueries>(),
        goalRepository: locator.get<GoalRepository>(),
        assetRepository: locator.get<AssetRepository>(),
        transactionRepository: locator.get<AssetTransactionRepository>(),
        cashflowRepository: locator.get<CashflowRepository>(),
        settingsRepository: locator.get<SettingsRepository>(),
        displaySettings: locator.get<DisplaySettingsRepository>(),
        currencyRepository: locator.get<CurrencyRepository>(),
        rateRepository: locator.get<ExchangeRateRepository>(),
        categoryRepository: locator.get<CategoryRepository>(),
        now: () => LocalDate.fromDateTime(DateTime.now()),
        rateRefreshService: locator.get<RateRefreshService>(),
        keyRateRefreshService: locator.get<KeyRateRefreshService>(),
        subgroupRepository: locator.get<SubgroupRepository>(),
        keyRateRepository: locator.get<CbrKeyRateRepository>(),
      ),
    )
    ..registerFactory<CashflowViewModel>(
      () => CashflowViewModel(
        repository: locator.get<CashflowRepository>(),
        categoryRepository: locator.get<CategoryRepository>(),
        currencyRepository: locator.get<CurrencyRepository>(),
        assetRepository: locator.get<AssetRepository>(),
        today: LocalDate.fromDateTime(DateTime.now()),
      ),
    )
    ..registerFactory<TransactionsViewModel>(
      () => TransactionsViewModel(
        repository: locator.get<AssetTransactionRepository>(),
        assetRepository: locator.get<AssetRepository>(),
        subgroupRepository: locator.get<SubgroupRepository>(),
        today: LocalDate.fromDateTime(DateTime.now()),
      ),
    )
    ..registerFactory<GoalsViewModel>(
      () => GoalsViewModel(
        repository: locator.get<GoalRepository>(),
        currencyRepository: locator.get<CurrencyRepository>(),
        assetRepository: locator.get<AssetRepository>(),
        rateRepository: locator.get<ExchangeRateRepository>(),
        now: () => LocalDate.fromDateTime(DateTime.now()),
      ),
    )
    ..register<AnalyticsViewModel>(
      AnalyticsViewModel(
        queries: locator.get<AnalyticsQueries>(),
        settingsRepository: locator.get<SettingsRepository>(),
        currencyRepository: locator.get<CurrencyRepository>(),
        rateRepository: locator.get<ExchangeRateRepository>(),
        categoryRepository: locator.get<CategoryRepository>(),
        now: () => LocalDate.fromDateTime(DateTime.now()),
      ),
      dispose: (viewModel) => viewModel.dispose(),
    )
    ..registerFactory<SettingsViewModel>(
      () => SettingsViewModel(
        repository: locator.get<SettingsRepository>(),
        display: locator.get<DisplaySettingsRepository>(),
      ),
    )
    ..registerFactory<UpdateCheckViewModel>(
      () => UpdateCheckViewModel(
        service: GithubUpdateService(),
        installedVersionProvider: () async =>
            (await PackageInfo.fromPlatform()).version,
        opener: (url) =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      ),
    )
    ..registerFactory<AboutViewModel>(AboutViewModel.new)
    ..registerFactory<MoreViewModel>(MoreViewModel.new)
    ..registerFactory<NotFoundViewModel>(NotFoundViewModel.new)
    ..register<ApplockService>(service)
    ..register<ApplockController>(controller)
    ..register<ApplockViewModel>(
      ApplockViewModel(
        service: service,
        biometrics: biometrics,
        controller: controller,
      ),
    )
    ..register<ApplockSettingsViewModel>(
      ApplockSettingsViewModel(service: service, biometrics: biometrics),
    );

  locator.register<BackupServiceFactory>(
    () => LocalDatabaseBackupService(
      databaseProvider: () => locator.get<AppDatabase>(),
      databasePath: appDatabaseFilePath,
      closeDatabase: () => locator.get<AppDatabase>().close(),
      installedSchemaVersion: locator.get<AppDatabase>().schemaVersion,
    ),
  );
  locator.register<BackupViewModel>(
    BackupViewModel(
      locator.get<BackupServiceFactory>(),
      const PlatformBackupFileGateway(),
    ),
    dispose: (value) => value.dispose(),
  );

  return locator;
}
