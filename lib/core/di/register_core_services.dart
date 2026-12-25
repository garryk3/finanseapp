import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/database/app_database_path.dart';
import 'package:finanseapp/core/database/daos/assets_dao.dart';
import 'package:finanseapp/core/database/daos/audit_dao.dart';
import 'package:finanseapp/core/database/daos/cashflow_dao.dart';
import 'package:finanseapp/core/database/daos/cbr_key_rates_dao.dart';
import 'package:finanseapp/core/database/daos/currencies_dao.dart';
import 'package:finanseapp/core/database/daos/goals_dao.dart';
import 'package:finanseapp/core/database/daos/notifications_dao.dart';
import 'package:finanseapp/core/database/daos/references_dao.dart';
import 'package:finanseapp/core/database/daos/recurring_dao.dart';
import 'package:finanseapp/core/database/daos/settings_dao.dart';
import 'package:finanseapp/core/database/daos/transactions_dao.dart';
import 'package:finanseapp/core/database/daos/valuations_dao.dart';
import 'package:finanseapp/core/features/analytics/data/analytics_queries_impl.dart';
import 'package:finanseapp/core/features/analytics/domain/analytics_queries.dart';
import 'package:finanseapp/core/features/assets/data/asset_repository_impl.dart';
import 'package:finanseapp/core/features/audit/data/audit_repository_impl.dart';
import 'package:finanseapp/core/features/audit/domain/audit_repository.dart';
import 'package:finanseapp/core/features/transactions/data/asset_transaction_repository_impl.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/assets/data/subgroup_repository_impl.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/ui/assets_view_model.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup_repository.dart';
import 'package:finanseapp/core/features/cashflow/data/cashflow_repository_impl.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/categories/data/category_repository_impl.dart';
import 'package:finanseapp/core/features/goals/data/goal_repository_impl.dart';
import 'package:finanseapp/core/features/goals/domain/goal_repository.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:finanseapp/core/features/onboarding/domain/onboarding_repository.dart';
import 'package:finanseapp/core/features/categories/ui/categories_view_model.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_exchange_rate_client.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_repository_impl.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/settings/ui/key_rates_view_model.dart';
import 'package:finanseapp/core/features/currencies/data/currency_repository_impl.dart';
import 'package:finanseapp/core/features/currencies/data/exchange_rate_repository_impl.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/startup_data_preloader.dart';
import 'package:finanseapp/core/features/currencies/ui/base_currency_view_model.dart';
import 'package:finanseapp/core/features/currencies/ui/currencies_view_model.dart';
import 'package:finanseapp/core/features/currencies/ui/exchange_rate_history_view_model.dart';
import 'package:finanseapp/core/features/currencies/ui/currency_form_view_model.dart';
import 'package:finanseapp/core/features/references/ui/subgroups_view_model.dart';
import 'package:finanseapp/core/features/recurring/data/recurring_repository_impl.dart';
import 'package:finanseapp/core/features/recurring/domain/recurring_repository.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_catchup_service.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_generator.dart';
import 'package:finanseapp/core/features/notifications/data/notification_repository_impl.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/features/notifications/logic/notification_sync_service.dart';
import 'package:finanseapp/core/features/recurring/ui/recurring_rules_view_model.dart';
import 'package:finanseapp/core/features/settings/data/settings_repository_impl.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';

/// Регистрирует БД, DAO и общие presentation-сервисы.
///
/// Feature-repositories регистрируются в своих задачах вместе с реализациями
/// (3.3 создаёт только контракты). [database] подменяется в тестах.
Future<ServiceLocator> registerCoreServices(
  ServiceLocator locator, {
  AppDatabase? database,
}) async {
  final db = database ?? openAppDatabase();

  locator.register<AppDatabase>(db, dispose: (value) => value.close());
  locator.register<AssetsDao>(db.assetsDao);
  locator.register<ValuationsDao>(db.valuationsDao);
  locator.register<TransactionsDao>(db.transactionsDao);
  locator.register<CashflowDao>(db.cashflowDao);
  locator.register<ReferencesDao>(db.referencesDao);
  locator.register<CurrenciesDao>(db.currenciesDao);
  locator.register<GoalsDao>(db.goalsDao);
  locator.register<SettingsDao>(db.settingsDao);
  locator.register<AuditDao>(db.auditDao);
  locator.register<RecurringDao>(db.recurringDao);
  locator.register<NotificationsDao>(db.notificationsDao);
  locator.register<CbrKeyRatesDao>(db.cbrKeyRatesDao);
  locator.register<NotificationRepository>(
    NotificationRepositoryImpl(db.notificationsDao),
  );

  locator.register<SubgroupRepository>(
    SubgroupRepositoryImpl(db.referencesDao),
  );
  locator.registerFactory<SubgroupsViewModel>(
    () => SubgroupsViewModel(repository: locator.get<SubgroupRepository>()),
  );

  locator.register<CbrExchangeRateClient>(CbrExchangeRateClient());
  locator.register<AssetRepository>(
    AssetRepositoryImpl(
      db.assetsDao,
      db.transactionsDao,
      db.valuationsDao,
      db.currenciesDao,
    ),
  );
  locator.register<AssetTransactionRepository>(
    AssetTransactionRepositoryImpl(db),
  );
  locator.register<AuditRepository>(
    AuditRepositoryImpl(db.auditDao, db.assetsDao),
  );
  locator.registerFactory<AssetsViewModel>(
    () => AssetsViewModel(
      repository: locator.get<AssetRepository>(),
      currencyRepository: locator.get<CurrencyRepository>(),
      settingsRepository: locator.get<SettingsRepository>(),
      rateRepository: locator.get<ExchangeRateRepository>(),
      subgroupRepository: locator.get<SubgroupRepository>(),
      today: LocalDate.fromDateTime(DateTime.now()),
    ),
  );

  locator.register<CurrencyRepository>(
    CurrencyRepositoryImpl(db.currenciesDao),
  );
  locator.register<ExchangeRateRepository>(
    ExchangeRateRepositoryImpl(
      db.currenciesDao,
      locator.get<CbrExchangeRateClient>(),
    ),
  );
  locator.register<RateRefreshService>(
    RateRefreshService(
      currencyRepository: locator.get<CurrencyRepository>(),
      rateRepository: locator.get<ExchangeRateRepository>(),
    ),
  );
  locator.register<CbrKeyRateClient>(CbrKeyRateClient());
  locator.register<CbrKeyRateRepository>(
    CbrKeyRateRepositoryImpl(
      locator.get<CbrKeyRatesDao>(),
      locator.get<CbrKeyRateClient>(),
    ),
  );
  locator.register<KeyRateRefreshService>(
    KeyRateRefreshService(repository: locator.get<CbrKeyRateRepository>()),
  );
  locator.register<StartupDataPreloader>(
    StartupDataPreloader(
      rateRefreshService: locator.get<RateRefreshService>(),
      keyRateRefreshService: locator.get<KeyRateRefreshService>(),
    ),
  );
  locator.registerFactory<KeyRatesViewModel>(
    () => KeyRatesViewModel(
      repository: locator.get<CbrKeyRateRepository>(),
      refreshService: locator.get<KeyRateRefreshService>(),
    ),
  );
  locator.register<OnboardingRepository>(
    OnboardingRepositoryImpl(db.settingsDao),
  );
  final settingsRepository = SettingsRepositoryImpl(db.settingsDao);
  locator.register<SettingsRepository>(settingsRepository);
  locator.register<DisplaySettingsRepository>(settingsRepository);
  locator.register<AnalyticsQueries>(
    AnalyticsQueriesImpl(
      db,
      locator.get<ExchangeRateRepository>(),
      locator.get<SettingsRepository>(),
      locator.get<CurrencyRepository>(),
    ),
  );
  locator.register<RecurringRepository>(
    RecurringRepositoryImpl(db.recurringDao),
  );
  locator.register<RecurringGenerator>(
    RecurringGenerator(
      db: db,
      rateRepository: locator.get<ExchangeRateRepository>(),
      currencyRepository: locator.get<CurrencyRepository>(),
    ),
  );
  locator.register<NotificationSyncService>(
    NotificationSyncService(
      db: db,
      repository: locator.get<NotificationRepository>(),
    ),
  );
  locator.register<RecurringCatchupService>(
    RecurringCatchupService(
      generator: locator.get<RecurringGenerator>(),
      notificationSync: locator.get<NotificationSyncService>(),
    ),
  );
  locator.registerFactory<RecurringRulesViewModel>(
    () => RecurringRulesViewModel(
      repository: locator.get<RecurringRepository>(),
      categoryRepository: locator.get<CategoryRepository>(),
      currencyRepository: locator.get<CurrencyRepository>(),
      assetRepository: locator.get<AssetRepository>(),
      rateRepository: locator.get<ExchangeRateRepository>(),
      today: LocalDate.fromDateTime(DateTime.now()),
    ),
  );
  locator.registerFactory<CurrenciesViewModel>(
    () => CurrenciesViewModel(
      repository: locator.get<CurrencyRepository>(),
      settingsRepository: locator.get<SettingsRepository>(),
      rateRefreshService: locator.get<RateRefreshService>(),
    ),
  );
  locator.registerFactory<ExchangeRateHistoryViewModel>(
    () => ExchangeRateHistoryViewModel(
      repository: locator.get<ExchangeRateRepository>(),
    ),
  );
  locator.registerFactory<CurrencyFormViewModel>(
    () => CurrencyFormViewModel(repository: locator.get<CurrencyRepository>()),
  );
  locator.register<CategoryRepository>(
    CategoryRepositoryImpl(db.referencesDao),
  );
  locator.register<CashflowRepository>(
    CashflowRepositoryImpl(db.cashflowDao, db.currenciesDao, db),
  );
  locator.register<GoalRepository>(GoalRepositoryImpl(db.goalsDao));
  locator.registerFactory<CategoriesViewModel>(
    () => CategoriesViewModel(repository: locator.get<CategoryRepository>()),
  );
  locator.registerFactory<BaseCurrencyViewModel>(
    () => BaseCurrencyViewModel(
      currencyRepository: locator.get<CurrencyRepository>(),
      settingsRepository: locator.get<SettingsRepository>(),
    ),
  );

  locator.register<MoneyFormatter>(const MoneyFormatter());
  locator.register<DateFormatter>(const DateFormatter());

  return locator;
}
