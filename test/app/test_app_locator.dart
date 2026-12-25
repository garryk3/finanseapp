import 'package:finanseapp/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/core/di/register_core_services.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/features/app_info/ui/not_found_view_model.dart';
import 'package:finanseapp/core/features/applock/domain/applock_service.dart';
import 'package:finanseapp/core/features/applock/logic/applock_controller.dart';
import 'package:finanseapp/core/features/analytics/domain/analytics_queries.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_view_model.dart';
import 'package:finanseapp/core/features/applock/logic/applock_settings_view_model.dart';
import 'package:finanseapp/core/features/backup/data/platform_backup_file_gateway.dart';
import 'package:finanseapp/core/features/backup/domain/backup_service.dart';
import 'package:finanseapp/core/features/backup/logic/backup_view_model.dart';
import 'package:finanseapp/core/features/applock/logic/applock_view_model.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_view_model.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_view_model.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/settings/ui/about_view_model.dart';
import 'package:finanseapp/core/features/settings/logic/update_check_view_model.dart';
import 'package:finanseapp/core/features/settings/domain/update_service.dart';
import 'package:finanseapp/core/features/onboarding/domain/onboarding_repository.dart';
import 'package:finanseapp/core/features/settings/ui/settings_view_model.dart';
import 'package:finanseapp/core/features/goals/domain/goal_repository.dart';
import 'package:finanseapp/core/features/goals/ui/goals_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/more_view_model.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_view_model.dart';

import '../core/database/database_fixtures.dart';
import '../core/features/applock/fakes.dart';

/// Locator для widget-тестов: in-memory БД, fake-защита, factory ViewModel.
Future<ServiceLocator> buildTestLocator({
  AppDatabase? database,
  BackupServiceFactory? backupServiceFactory,
  BackupFileGateway backupFileGateway = const PlatformBackupFileGateway(),
  bool onboardingCompleted = true,
}) async {
  final ServiceLocator locator = ServiceLocator();
  await registerCoreServices(locator, database: database ?? openTestDatabase());

  final storage = FakeApplockStorage();
  final biometrics = FakeBiometricGateway();
  final service = ApplockService(storage: storage);
  final controller = ApplockController(service: service);
  await controller.init();

  if (onboardingCompleted) {
    await locator.get<OnboardingRepository>().complete();
  }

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
        service: _FakeUpdateService(),
        installedVersionProvider: () async => '0.1.0',
      ),
    )
    ..register<BackupViewModel>(
      BackupViewModel(
        // В widget-тестах backup-действия не вызываются; e2e передаёт реальный.
        backupServiceFactory ?? () => throw UnimplementedError(),
        backupFileGateway,
      ),
      dispose: (value) => value.dispose(),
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
  return locator;
}

final class _FakeUpdateService implements UpdateService {
  @override
  Future<ReleaseInfo?> fetchLatestRelease() async => null;
}
