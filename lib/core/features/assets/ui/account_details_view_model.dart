import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/analytics/logic/net_worth_calculator.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup_repository.dart';
import 'package:finanseapp/core/features/assets/logic/account_forecast_calculator.dart';
import 'package:finanseapp/core/features/assets/logic/asset_history_series.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/exchange_rate_resolver.dart';
import 'package:finanseapp/core/features/recurring/domain/recurring_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:signals/signals.dart';

/// Детали счёта: баланс, прогноз и действия.
class AccountDetailsViewModel {
  AccountDetailsViewModel({
    required this.repository,
    required this.assetId,
    required this.today,
    required this.settingsRepository,
    required this.currencyRepository,
    required this.rateRepository,
    this.cashflowRepository,
    this.recurringRepository,
    this.categoryRepository,
    this.transactionRepository,
    this.subgroupRepository,
  });

  final AssetRepository repository;
  final int assetId;
  final LocalDate today;
  final SettingsRepository settingsRepository;
  final CurrencyRepository currencyRepository;
  final ExchangeRateRepository rateRepository;
  final CashflowRepository? cashflowRepository;
  final RecurringRepository? recurringRepository;
  final CategoryRepository? categoryRepository;

  /// Операции счёта для графика динамики (22.21); без репозитория у
  /// счёта графика нет.
  final AssetTransactionRepository? transactionRepository;

  /// Банки/брокеры: цвет и имя подгруппы актива.
  final SubgroupRepository? subgroupRepository;

  final Signal<AccountAsset?> account = signal(null);
  final Signal<Asset?> asset = signal(null);
  final Signal<Currency?> currency = signal(null);
  final Signal<Map<String, Currency>> currencies = signal(const {});
  final Signal<List<AssetValuation>> valuationHistory = signal(const []);

  /// Серия графика динамики (22.21): оценки — для инвестиций/недвижимости,
  /// накопленный баланс по операциям — для счёта.
  final Signal<List<AssetHistoryPoint>> historySeries = signal(const []);
  final Signal<Money?> balance = signal(null);
  final Signal<List<Money>> breakdown = signal(const []);
  final Signal<List<Money>> locked = signal(const []);
  final Signal<Money?> forecast = signal(null);
  final Signal<bool> busy = signal(false);
  final Signal<String?> error = signal(null);
  final Signal<Money?> baseEquivalent = signal(null);
  final Signal<Currency?> baseCurrency = signal(null);
  final Signal<bool> baseRateUnavailable = signal(false);
  final Signal<AssetReferenceCounts?> referenceCounts = signal(null);
  final Signal<String?> subgroupName = signal(null);
  final Signal<String?> subgroupColorKey = signal(null);

  StreamSubscription<AssetSnapshot?>? _subscription;
  bool _reloading = false;
  bool _reloadQueued = false;
  bool _disposed = false;
  bool _firstEvent = true;

  /// Подписывается на снимок актива и загружает детали.
  Future<void> load() async {
    _subscribe();
    if (_reloading) {
      _reloadQueued = true;
      return;
    }
    await _reload();
  }

  void _subscribe() {
    if (_disposed || _subscription != null) return;
    _subscription = repository.watchById(assetId).listen((_) {
      if (_firstEvent) {
        _firstEvent = false;
        return;
      }
      _scheduleReload();
    }, onError: (Object _) => _onStreamError());
  }

  void _onStreamError() {
    if (_disposed) return;
    error.value = 'storageFailure';
  }

  void _scheduleReload() {
    if (_disposed) return;
    if (_reloading) {
      _reloadQueued = true;
      return;
    }
    unawaited(_reload());
  }

  Future<void> _loadSubgroup(Asset asset) async {
    final repo = subgroupRepository;
    if (repo == null) return;
    try {
      final Subgroup? subgroup = switch (asset) {
        AccountAsset(:final bankId) => (await repo.getByKind(
          SubgroupKind.bank,
        )).where((item) => item.id == bankId).firstOrNull,
        InvestmentAsset(:final brokerId) => (await repo.getByKind(
          SubgroupKind.broker,
        )).where((item) => item.id == brokerId).firstOrNull,
        _ => null,
      };
      if (_disposed) return;
      subgroupName.value = subgroup?.name;
      subgroupColorKey.value = subgroup?.colorKey;
    } on Exception {
      // Подгруппа не загрузилась — карточка актива остаётся без баннера.
    }
  }

  Future<void> _reload() async {
    if (_disposed) return;
    _reloading = true;
    try {
      final snapshot = await repository.getById(assetId);
      if (_disposed) return;
      final loaded = snapshot.asset;
      final allCurrencies = await currencyRepository.watchAll().first;
      if (_disposed) return;
      currencies.value = {for (final item in allCurrencies) item.code: item};
      final loadedCurrency = await _currencyOf(loaded.currencyCode);
      if (_disposed) return;
      asset.value = loaded;
      currency.value = loadedCurrency;
      balance.value = snapshot.currentValue;
      breakdown.value = snapshot.breakdown;
      locked.value = snapshot.locked;
      if (loaded is AccountAsset) {
        account.value = loaded;
        forecast.value = AccountForecastCalculator.call(
          account: loaded,
          currentBalance: snapshot.currentValue,
          asOf: today,
          currency: loadedCurrency,
        );
      } else {
        account.value = null;
        forecast.value = null;
        valuationHistory.value = await repository.valuations(assetId);
        historySeries.value = valuationHistorySeries(valuationHistory.value);
      }
      if (loaded is AccountAsset) {
        historySeries.value = await _accountHistorySeries(loaded);
      }
      await _loadSubgroup(loaded);
      if (_disposed) return;
      final counts = await repository.referenceCounts(assetId);
      if (_disposed) return;
      referenceCounts.value = counts;
      await _loadBaseEquivalent(snapshot);
    } on DomainException catch (exception) {
      error.value = exception.code.name;
    } on Exception {
      error.value = 'storageFailure';
    } finally {
      _reloading = false;
      if (_reloadQueued) {
        _reloadQueued = false;
        _scheduleReload();
      }
    }
  }

  /// График счёта строится из его операций; ошибка хранилища график
  /// просто прячет (страница ценнее необязательной диаграммы).
  Future<List<AssetHistoryPoint>> _accountHistorySeries(
    AccountAsset accountAsset,
  ) async {
    final transactionsRepository = transactionRepository;
    if (transactionsRepository == null) return const [];
    try {
      final transactions = await transactionsRepository
          .watch(TransactionFilter(assetIds: [assetId]))
          .first;
      if (_disposed) return const [];
      return accountHistorySeries(
        openingValue: accountAsset.openingValue,
        startDate: accountAsset.startDate,
        transactions: transactions,
      );
    } on Exception {
      // Ошибка хранилища скрывает только график, страница остаётся.
      return const [];
    }
  }

  Future<void> _loadBaseEquivalent(AssetSnapshot snapshot) async {
    if (_disposed) return;
    try {
      final base = await settingsRepository.getBaseCurrency();
      if (_disposed) return;
      baseCurrency.value = base;
      final breakdown = snapshot.breakdown;
      final needsConversion = breakdown.any(
        (money) => money.currencyCode != base.code,
      );
      final rates = <String, Decimal>{};
      if (needsConversion) {
        final codes = <String>{
          for (final money in breakdown)
            if (money.currencyCode != base.code && money.currencyCode != 'RUB')
              money.currencyCode,
          if (base.code != 'RUB') base.code,
        };
        for (final code in codes) {
          final resolved = await ExchangeRateResolver.resolve(
            rateRepository,
            code,
            today,
          );
          if (resolved == null) {
            baseRateUnavailable.value = true;
            return;
          }
          rates[code] = resolved.rateToRub;
        }
      }
      final values = <NetWorthAssetValue>[];
      for (final money in breakdown) {
        values.add(
          NetWorthAssetValue(
            kind: snapshot.asset.kind,
            value: money,
            currency: await _currencyOf(money.currencyCode),
          ),
        );
        if (_disposed) return;
      }
      baseEquivalent.value = NetWorthCalculator.calculate(
        assets: values,
        ratesToRub: rates,
        baseCurrency: base,
      ).total;
      baseRateUnavailable.value = false;
    } on DomainException {
      baseRateUnavailable.value = true;
    } on Exception {
      baseRateUnavailable.value = true;
    }
  }

  Future<Currency> _currencyOf(String code) async {
    final cached = currencies.value[code];
    if (cached != null) return cached;
    final all = await currencyRepository.watchAll().first;
    return all.firstWhere(
      (currency) => currency.code == code,
      orElse: () => Currency(
        code: code,
        name: code,
        fractionDigits: 2,
        isPreset: true,
        isEnabled: true,
      ),
    );
  }

  /// Сохраняет/снимает отметку блокировки по валюте (L2).
  ///
  /// Ноль удаляет отметку. После записи снимок и сигнал [locked]
  /// обновляются через существующий стрим `watchById` и явный reload.
  Future<Result<void>> setLockedAmount(
    String currencyCode,
    Money amount,
  ) async {
    busy.value = true;
    try {
      await repository.setLockedAmount(assetId, currencyCode, amount);
      await load();
      return const Success(null);
    } on DomainException catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(DomainException(DomainErrorCode.storageFailure));
    } finally {
      busy.value = false;
    }
  }

  Future<Result<void>> archive() async {
    busy.value = true;
    try {
      await repository.archive(assetId);
      await load();
      return const Success(null);
    } on DomainException catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(DomainException(DomainErrorCode.storageFailure));
    } finally {
      busy.value = false;
    }
  }

  Future<Result<void>> delete() async {
    busy.value = true;
    try {
      await repository.deleteIfUnused(assetId);
      return const Success(null);
    } on DomainException catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(DomainException(DomainErrorCode.storageFailure));
    } finally {
      busy.value = false;
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }
}
