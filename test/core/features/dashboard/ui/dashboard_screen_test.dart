import 'package:flutter/widgets.dart';

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';

import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/analytics/domain/analytics_queries.dart';
import 'package:finanseapp/core/features/analytics/domain/cashflow_period_point.dart';
import 'package:finanseapp/core/features/analytics/domain/net_worth_summary.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_draft.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_filter.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/exchange_rate_events.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow_difference.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_goals.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_info_grid.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_recent_operations.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_safety_cushion.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_screen.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_tax_estimate.dart';
import 'package:finanseapp/uikit/app_refresh_indicator.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_locked_assets.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_net_worth.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_view_model.dart';
import 'package:finanseapp/core/features/goals/domain/financial_goal.dart';
import 'package:finanseapp/core/features/goals/domain/goal_repository.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/settings/ui/settings_view_model.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_cashflow_chart.dart';
import 'package:finanseapp/uikit/app_cashflow_summary.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_goal_card.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_ink_well.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_warning_banner.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

const _usd = Currency(
  code: 'USD',
  name: 'Доллар США',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

const _eur = Currency(
  code: 'EUR',
  name: 'Евро',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

final _today = LocalDate(2026, 11, 19);

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

final class _Queries implements AnalyticsQueries {
  _Queries(
    this.total, {
    this.error,
    this.byKind,
    this.cashflowResult = const CashflowSummary(
      income: Money(minorUnits: 0, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 0, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    ),
    this.cashflowDifferenceResult = const CashflowSummary(
      income: Money(minorUnits: 0, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 0, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    ),
    this.cashflowPoints = const [],
    this.cashflowError,
    this.safetyResult,
    this.safetyError,
    this.taxBase,
    this.taxError,
    this.taxStaleRateDate,
    this.staleRateDate,
  });

  Money total;
  Object? error;
  Map<AssetKind, Money>? byKind;
  CashflowSummary cashflowResult;
  CashflowSummary cashflowDifferenceResult;
  Object? cashflowDifferenceError;
  CashflowFilter? lastCashflowFilter;
  CashflowFilter? lastSeriesFilter;
  CashflowFilter? lastDifferenceFilter;
  int differenceQueries = 0;
  CashflowFilter? lastSafetyFilter;
  CashflowFilter? lastTaxFilter;
  final List<CashflowPeriodPoint> cashflowPoints;
  Object? cashflowError;
  CashflowSummary? safetyResult;
  Object? safetyError;
  int safetyQueries = 0;
  Money? taxBase;
  Object? taxError;
  LocalDate? taxStaleRateDate;
  int taxQueries = 0;
  LocalDate? staleRateDate;

  @override
  Future<NetWorthSummary> netWorth(LocalDate onDate) async {
    final failure = error;
    if (failure != null) throw failure;
    return NetWorthSummary(
      total: total,
      byAssetKind: byKind ?? {for (final kind in AssetKind.values) kind: total},
      staleRateDate: staleRateDate,
    );
  }

  @override
  Future<LocalDate?> earliestActivityDate({AssetKind? assetKind}) async => null;

  @override
  Future<bool> hasAnyCashflow() async => false;

  @override
  Future<List<NetWorthPoint>> netWorthSeries({
    required DateRange period,
    AssetKind? assetKind,
    int? assetId,
  }) => throw UnimplementedError();

  @override
  Future<CashflowSummary> cashflow(CashflowFilter filter) async {
    if (filter.categoryId != null) {
      taxQueries++;
      lastTaxFilter = filter;
      final failure = taxError;
      if (failure != null) throw failure;
      final base = taxBase ?? const Money(minorUnits: 0, currencyCode: 'RUB');
      return CashflowSummary(
        income: base,
        expense: const Money(minorUnits: 0, currencyCode: 'RUB'),
        net: base,
        currencyCode: base.currencyCode,
        staleRateDate: taxStaleRateDate,
      );
    }
    final period = filter.period;
    if (period != null &&
        period.start == LocalDate(2026, 9, 1) &&
        period.end == _today) {
      differenceQueries++;
      lastDifferenceFilter = filter;
      final failure = cashflowDifferenceError;
      if (failure != null) throw failure;
      return cashflowDifferenceResult;
    }
    if (period != null &&
        period.start == LocalDate(2026, 1, 1) &&
        period.end == _today) {
      lastCashflowFilter = filter;
      final failure = cashflowError;
      if (failure != null) throw failure;
      return cashflowResult;
    }
    if (filter.period?.start != LocalDate(2026, 11, 1)) {
      safetyQueries++;
      lastSafetyFilter = filter;
      final failure = safetyError;
      if (failure != null) throw failure;
      return safetyResult ??
          const CashflowSummary(
            income: Money(minorUnits: 0, currencyCode: 'RUB'),
            expense: Money(minorUnits: 0, currencyCode: 'RUB'),
            net: Money(minorUnits: 0, currencyCode: 'RUB'),
            currencyCode: 'RUB',
          );
    }
    lastCashflowFilter = filter;
    final failure = cashflowError;
    if (failure != null) throw failure;
    return cashflowResult;
  }

  @override
  Future<List<CategoryTotal>> cashflowByCategory(CashflowFilter filter) =>
      throw UnimplementedError();

  @override
  Future<List<CashflowPeriodPoint>> cashflowSeries(
    CashflowFilter filter,
  ) async {
    lastSeriesFilter = filter;
    return cashflowPoints;
  }
}

final class _Goals implements GoalRepository {
  _Goals(this.goals);

  final List<FinancialGoal> goals;

  @override
  Stream<List<FinancialGoal>> watchAll() => Stream.value(goals);

  @override
  Future<FinancialGoal> getById(int id) async =>
      goals.firstWhere((goal) => goal.id == id);

  @override
  Future<int> create(GoalDraft draft) => throw UnimplementedError();

  @override
  Future<void> update(int id, GoalDraft draft) => throw UnimplementedError();

  @override
  Future<void> setStatus(int id, GoalStatus status) =>
      throw UnimplementedError();

  @override
  Future<void> softDelete(int id) => throw UnimplementedError();
}

final class _Assets implements AssetRepository {
  _Assets(this.snapshots, {this.controller});

  final List<AssetSnapshot> snapshots;
  final StreamController<List<AssetSnapshot>>? controller;

  @override
  Stream<List<AssetSnapshot>> watchAll({bool includeArchived = false}) =>
      controller?.stream ?? Stream.value(snapshots);

  @override
  Stream<AssetSnapshot?> watchById(int id) => throw UnimplementedError();

  @override
  Future<AssetSnapshot> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(AssetDraft draft) => throw UnimplementedError();

  @override
  Future<void> update(int id, AssetDraft draft) => throw UnimplementedError();

  @override
  Future<void> deleteIfUnused(int id) => throw UnimplementedError();

  @override
  Future<void> archive(int id) => throw UnimplementedError();

  @override
  Future<void> recordValuation(AssetValuationDraft draft) =>
      throw UnimplementedError();

  @override
  Future<AssetReferenceCounts> referenceCounts(int id) =>
      throw UnimplementedError();

  @override
  Future<List<AssetValuation>> valuations(int id) => throw UnimplementedError();

  @override
  Future<void> setLockedAmount(
    int assetId,
    String currencyCode,
    Money amount,
  ) async {}

  @override
  Future<List<Money>> lockedAmounts(int assetId) async => const [];
}

final class _Transactions implements AssetTransactionRepository {
  @override
  Stream<List<AssetTransaction>> watchDeleted() => const Stream.empty();

  _Transactions(this.operations, {this.controller});

  final List<AssetTransaction> operations;
  final StreamController<List<AssetTransaction>>? controller;

  @override
  Stream<List<AssetTransaction>> watch(TransactionFilter filter) =>
      controller?.stream ?? Stream.value(operations);

  @override
  Future<AssetTransaction> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(AssetTransactionDraft draft) => throw UnimplementedError();

  @override
  Future<void> revise(int id, AssetTransactionDraft draft) =>
      throw UnimplementedError();

  @override
  Future<void> softDelete(int id) => throw UnimplementedError();

  @override
  Future<void> restore(int id) => throw UnimplementedError();

  @override
  Future<int> transfer(TransferDraft draft) => throw UnimplementedError();

  @override
  Future<void> reviseTransfer(int transferId, TransferDraft draft) =>
      throw UnimplementedError();

  @override
  Future<void> softDeleteTransfer(int transferId) => throw UnimplementedError();

  @override
  Future<void> restoreTransfer(int transferId) => throw UnimplementedError();
}

final class _Cashflows implements CashflowRepository {
  @override
  Stream<List<CashflowEntry>> watchDeleted() => const Stream.empty();

  _Cashflows({this.controller});

  final StreamController<List<CashflowEntry>>? controller;
  CashflowFilter? lastWatchFilter;

  @override
  Stream<List<CashflowEntry>> watch(CashflowFilter filter) {
    lastWatchFilter = filter;
    return controller?.stream ?? Stream.value(const []);
  }

  @override
  Future<CashflowEntry> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(CashflowEntryDraft draft) => throw UnimplementedError();

  @override
  Future<int> createLinked(
    CashflowEntryDraft draft, {
    required int assetTransactionId,
  }) => throw UnimplementedError();

  @override
  Future<void> revise(int id, CashflowEntryDraft draft) =>
      throw UnimplementedError();

  @override
  Future<void> softDelete(int id) => throw UnimplementedError();

  @override
  Future<void> restore(int id) => throw UnimplementedError();
}

final class _Settings implements SettingsRepository {
  _Settings({
    this.controller,
    this.taxController,
    this.base = _rub,
    this.taxRatePercent = defaultTaxRatePercent,
  });

  final StreamController<Currency>? controller;
  final StreamController<int>? taxController;
  final Currency base;
  int taxRatePercent;

  @override
  Stream<Currency> watchBaseCurrency() =>
      controller?.stream ?? Stream.value(base);

  @override
  Future<Currency> getBaseCurrency() async => base;

  @override
  Future<void> setBaseCurrency(String code) async {}

  @override
  Future<int> getTaxRatePercent() async => taxRatePercent;

  @override
  Stream<int> watchTaxRatePercent() =>
      taxController?.stream ?? Stream.value(taxRatePercent);

  @override
  Future<void> setTaxRatePercent(int percent) async {
    taxRatePercent = percent;
    taxController?.add(percent);
  }
}

final class _DisplaySettings implements DisplaySettingsRepository {
  _DisplaySettings({this.hidden = false, this.controller});

  bool hidden;
  final StreamController<bool>? controller;

  @override
  Stream<bool> watchAmountsHidden() =>
      controller?.stream ?? Stream.value(hidden);

  @override
  Future<bool> getAmountsHidden() async => hidden;

  @override
  Future<void> setAmountsHidden(bool value) async {
    hidden = value;
    controller?.add(value);
  }

  AppThemePreference theme = AppThemePreference.system;

  @override
  Stream<AppThemePreference> watchThemePreference() => Stream.value(theme);

  @override
  Future<AppThemePreference> getThemePreference() async => theme;

  @override
  Future<void> setThemePreference(AppThemePreference preference) async =>
      theme = preference;
}

final class _Currencies implements CurrencyRepository {
  _Currencies([this.controller]);

  final StreamController<List<Currency>>? controller;

  @override
  Stream<List<Currency>> watchAll() =>
      controller?.stream ?? Stream.value(const [_rub, _usd, _eur]);

  @override
  Future<List<Currency>> getEnabled() async => const [_rub, _usd, _eur];

  @override
  Future<int> countReferences(String code) async => 0;

  @override
  Future<void> createCustom(
    String code,
    String name,
    int fractionDigits,
  ) async {}

  @override
  Future<void> rename(String code, String name) async {}

  @override
  Future<void> setEnabled(String code, bool value) async {}

  @override
  Future<void> deleteIfUnused(String code) async {}
}

final class _KeyRates implements CbrKeyRateRepository {
  _KeyRates([List<CbrKeyRate>? rates])
    : rates =
          rates ??
          [
            CbrKeyRate(
              id: 1,
              date: LocalDate(2026, 1, 1),
              ratePercent: Decimal.fromInt(16),
              source: ExchangeRateSource.cbr,
              fetchedAt: DateTime.utc(2026, 1, 1),
            ),
          ];

  final List<CbrKeyRate> rates;

  @override
  Stream<List<CbrKeyRate>> watchAll() => Stream.value(rates);

  @override
  Future<List<CbrKeyRate>> getAll() async => rates;

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async {
    final sorted = [...rates]
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    final filtered = sorted.where((rate) {
      if (beforeDate == null || beforeId == null) return true;
      final cmp = rate.date.compareTo(beforeDate);
      return cmp < 0 || (cmp == 0 && rate.id < beforeId);
    });
    return filtered.take(limit).toList();
  }

  @override
  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date) async {
    CbrKeyRate? latest;
    for (final rate in rates) {
      if (rate.date.compareTo(date) <= 0 &&
          (latest == null || rate.date.compareTo(latest.date) > 0)) {
        latest = rate;
      }
    }
    return latest;
  }

  @override
  Future<bool> hasRateInMonth(LocalDate date) async =>
      rates.any((r) => r.date.year == date.year && r.date.month == date.month);

  @override
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async => rates;

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async =>
      throw UnimplementedError();
}

final class _MutableKeyRates implements CbrKeyRateRepository {
  final StreamController<List<CbrKeyRate>> controller =
      StreamController<List<CbrKeyRate>>.broadcast();
  List<CbrKeyRate> rates = const [];

  void emit(List<CbrKeyRate> next) {
    rates = next;
    controller.add(next);
  }

  @override
  Stream<List<CbrKeyRate>> watchAll() => controller.stream;

  @override
  Future<List<CbrKeyRate>> getAll() async => rates;

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => rates.take(limit).toList();

  @override
  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date) async => null;

  @override
  Future<bool> hasRateInMonth(LocalDate date) async => false;

  @override
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async => rates;

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async {
    final rate = CbrKeyRate(
      id: 1,
      date: date,
      ratePercent: ratePercent,
      source: ExchangeRateSource.manual,
      fetchedAt: DateTime.now(),
    );
    emit([...rates, rate]);
    return rate;
  }
}

final class _Categories implements CategoryRepository {
  _Categories({this.depositInterestId = 1});

  /// id категории «Проценты по вкладу»; null — категории нет.
  final int? depositInterestId;

  @override
  Future<int?> findActiveIdByName(String name, CashflowKind kind) async =>
      kind == CashflowKind.income ? depositInterestId : null;

  @override
  Future<int?> findActiveDepositInterestCategoryId() async => depositInterestId;

  @override
  Stream<List<CashflowCategory>> watchByKind(
    CashflowKind kind, {
    bool includeArchived = false,
  }) => const Stream.empty();

  @override
  Future<int> create(CashflowCategoryDraft draft) => throw UnimplementedError();

  @override
  Future<void> update(CashflowCategory category) => throw UnimplementedError();

  @override
  Future<int> countEntries(int id) => throw UnimplementedError();

  @override
  Future<void> archive(int id) => throw UnimplementedError();

  @override
  Future<void> restore(int id) => throw UnimplementedError();

  @override
  Future<void> moveEntriesAndDelete(int id, int targetId) =>
      throw UnimplementedError();

  @override
  Future<void> deleteIfUnused(int id) => throw UnimplementedError();
}

final class _Rates implements ExchangeRateRepository {
  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

  _Rates([this.rates = const {}, this.latest = const {}]);

  Map<String, Decimal> rates;
  Map<String, Decimal> latest;

  /// Ручное обновление курсов с плашки (22.26): журнал загрузок, флаг
  /// ошибки сети, гейт для pending-проверки и колбэк успеха (сброс
  /// stale-даты запросов в тестах).
  final List<String> fetched = [];
  bool failFetch = false;
  Completer<void>? fetchGate;
  void Function()? onFetched;

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async {
    final rate = rates[currencyCode];
    if (rate == null) return null;
    return ExchangeRate(
      id: 1,
      currencyCode: currencyCode,
      date: date,
      rateToRub: rate,
      source: ExchangeRateSource.manual,
      fetchedAt: DateTime.utc(2026, 1, 1),
    );
  }

  @override
  Future<ExchangeRate?> findLatestOnOrBefore(
    String currencyCode,
    LocalDate date,
  ) async {
    final rate = latest[currencyCode];
    if (rate == null) return null;
    return ExchangeRate(
      id: 2,
      currencyCode: currencyCode,
      date: date,
      rateToRub: rate,
      source: ExchangeRateSource.manual,
      fetchedAt: DateTime.utc(2026, 1, 1),
    );
  }

  @override
  Future<ExchangeRate> fetchFromCbr(String currencyCode, LocalDate date) async {
    fetched.add(currencyCode);
    final gate = fetchGate;
    if (gate != null) await gate.future;
    if (failFetch) {
      throw const DomainException(DomainErrorCode.rateUnavailable);
    }
    onFetched?.call();
    // Как настоящий репозиторий: успешная запись инвалидирует пересчёты.
    markExchangeRateChanged();
    return ExchangeRate(
      id: 3,
      currencyCode: currencyCode,
      date: date,
      rateToRub: Decimal.parse('90'),
      source: ExchangeRateSource.cbr,
      fetchedAt: DateTime.utc(2026, 1, 1),
    );
  }

  @override
  Future<ExchangeRate> saveManual(
    String currencyCode,
    LocalDate date,
    Decimal rateToRub,
  ) => throw UnimplementedError();
}

AssetSnapshot _snapshot(
  int id,
  Money value, {
  LocalDate? endDate,
  DateTime? archivedAt,
  String? name,
  String currencyCode = 'RUB',
}) => AssetSnapshot(
  asset: AccountAsset(
    id: id,
    name: name ?? 'Счёт $id',
    currencyCode: currencyCode,
    openingValue: Money(minorUnits: 0, currencyCode: currencyCode),
    createdAt: DateTime.utc(2024, 1, 1),
    bankId: 1,
    annualRate: Decimal.zero,
    startDate: LocalDate(2024, 1, 1),
    endDate: endDate,
    archivedAt: archivedAt,
  ),
  currentValue: value,
);

AssetSnapshot _investmentSnapshot(
  int id,
  List<Money> balances, {
  List<Money> locked = const [],
  DateTime? archivedAt,
}) => AssetSnapshot(
  asset: InvestmentAsset(
    id: id,
    name: 'Инвестиция $id',
    currencyCode: balances.first.currencyCode,
    openingValue: Money(
      minorUnits: 0,
      currencyCode: balances.first.currencyCode,
    ),
    createdAt: DateTime.utc(2024, 1, 1),
    brokerId: 1,
    archivedAt: archivedAt,
  ),
  currentValue: balances.first,
  currencyBalances: balances,
  lockedBalances: locked.isEmpty ? null : locked,
);

AssetTransaction _operation(
  int id,
  int assetId,
  int major, {
  AssetTransactionKind kind = AssetTransactionKind.deposit,
}) => AssetTransaction(
  id: id,
  assetId: assetId,
  kind: kind,
  amount: _rubles(major),
  occurredOn: _today,
  rateToRub: Decimal.one,
  amountRub: _rubles(major),
  revisionNo: 1,
  createdAt: DateTime.utc(2026, 11, 19),
  updatedAt: DateTime.utc(2026, 11, 19),
);

FinancialGoal _goal(int assetId, {int target = 1000}) => FinancialGoal(
  id: 1,
  name: 'Отпуск',
  category: GoalCategory.accounts,
  targetAmount: _rubles(target),
  status: GoalStatus.active,
  assetIds: {assetId},
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

FinancialGoal _namedGoal(int id, String name) => FinancialGoal(
  id: id,
  name: name,
  category: GoalCategory.accounts,
  targetAmount: _rubles(1000),
  status: GoalStatus.active,
  assetIds: {1},
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  DashboardViewModel viewModel({
    Money? total,
    Object? error,
    List<FinancialGoal> goals = const [],
    List<AssetSnapshot> snapshots = const [],
    List<AssetTransaction> operations = const [],
    StreamController<List<AssetSnapshot>>? assetController,
    StreamController<List<AssetTransaction>>? transactionController,
    CashflowSummary? cashflowResult,
    List<CashflowPeriodPoint> cashflowPoints = const [],
    Object? cashflowError,
    Currency base = _rub,
    _Queries? queries,
    StreamController<Currency>? settingsController,
    StreamController<List<Currency>>? currencyController,
    Map<String, Decimal> rates = const {},
    Map<String, Decimal> latestRates = const {},
    bool amountsHidden = false,
    StreamController<bool>? amountsController,
    int? depositInterestId = 1,
    int taxRatePercent = defaultTaxRatePercent,
    _Settings? settings,
    RateRefreshService? rateRefreshService,
    KeyRateRefreshService? keyRateRefreshService,
    CbrKeyRateRepository? keyRateRepository,
  }) => DashboardViewModel(
    queries:
        queries ??
        _Queries(
          total ?? _rubles(0),
          error: error,
          cashflowResult:
              cashflowResult ??
              const CashflowSummary(
                income: Money(minorUnits: 0, currencyCode: 'RUB'),
                expense: Money(minorUnits: 0, currencyCode: 'RUB'),
                net: Money(minorUnits: 0, currencyCode: 'RUB'),
                currencyCode: 'RUB',
              ),
          cashflowPoints: cashflowPoints,
          cashflowError: cashflowError,
        ),
    goalRepository: _Goals(goals),
    assetRepository: _Assets(snapshots, controller: assetController),
    transactionRepository: _Transactions(
      operations,
      controller: transactionController,
    ),
    cashflowRepository: _Cashflows(),
    settingsRepository:
        settings ??
        _Settings(
          controller: settingsController,
          base: base,
          taxRatePercent: taxRatePercent,
        ),
    displaySettings: _DisplaySettings(
      hidden: amountsHidden,
      controller: amountsController,
    ),
    currencyRepository: _Currencies(currencyController),
    rateRepository: _Rates(rates, latestRates),
    categoryRepository: _Categories(depositInterestId: depositInterestId),
    now: () => _today,
    rateRefreshService: rateRefreshService,
    keyRateRefreshService: keyRateRefreshService,
    keyRateRepository: keyRateRepository ?? _KeyRates(),
  );

  Future<DashboardViewModel> pump(
    WidgetTester tester, {
    Money? total,
    Object? error,
    List<FinancialGoal> goals = const [],
    List<AssetSnapshot> snapshots = const [],
    List<AssetTransaction> operations = const [],
    Object? cashflowError,
    Currency base = _rub,
    _Queries? queries,
    StreamController<Currency>? settingsController,
    StreamController<List<Currency>>? currencyController,
    Map<String, Decimal> rates = const {},
    Map<String, Decimal> latestRates = const {},
    double width = 1000,
    bool dark = false,
    bool largeText = false,
    bool amountsHidden = false,
    StreamController<bool>? amountsController,
    int? depositInterestId = 1,
    int taxRatePercent = defaultTaxRatePercent,
    _Settings? settings,
    RateRefreshService? rateRefreshService,
    KeyRateRefreshService? keyRateRefreshService,
    CbrKeyRateRepository? keyRateRepository,
  }) async {
    final vm = viewModel(
      total: total,
      error: error,
      goals: goals,
      snapshots: snapshots,
      operations: operations,
      cashflowError: cashflowError,
      base: base,
      queries: queries,
      settingsController: settingsController,
      currencyController: currencyController,
      rates: rates,
      latestRates: latestRates,
      amountsHidden: amountsHidden,
      amountsController: amountsController,
      depositInterestId: depositInterestId,
      taxRatePercent: taxRatePercent,
      settings: settings,
      rateRefreshService: rateRefreshService,
      keyRateRefreshService: keyRateRefreshService,
      keyRateRepository: keyRateRepository,
    );
    tester.view.physicalSize = Size(width, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        builder: largeText
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              )
            : null,
        home: DashboardScreen(viewModel: vm),
      ),
    );
    await tester.pumpAndSettle();
    return vm;
  }

  testWidgets('пустая БД — нулевой net worth и FAB быстрых действий', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
    // 24.13: быстрые действия — FAB с меню, а не кнопки в потоке.
    expect(find.byType(AppFloatingActionButton), findsOneWidget);
    expect(find.byTooltip(l10n.dashboardQuickActions), findsOneWidget);
    expect(find.text(l10n.cashflowIncome), findsNothing);
    expect(find.text(l10n.cashflowExpense), findsNothing);
    expect(find.text(l10n.transferAction), findsNothing);
    expect(find.text(l10n.dashboardGoalsEmpty), findsOneWidget);
    expect(find.text(l10n.dashboardRecentEmpty), findsOneWidget);
    expect(find.text(l10n.dashboardCashflowEmpty), findsOneWidget);
    expect(find.text(l10n.dashboardAddExpense), findsOneWidget);
    expect(find.text(l10n.dashboardEmptyTitle), findsNothing);
    expect(find.text(l10n.dashboardSafetyTitle), findsNothing);
  });

  testWidgets('иконка скрывает суммы, затем возвращает их', (tester) async {
    await pump(tester, total: _rubles(1234));

    // 22.10: иконка = действие. Суммы видны → действие «скрыть» (eyeOff).
    expect(find.byIcon(shadcn.LucideIcons.eyeOff), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);

    await tester.tap(find.byIcon(shadcn.LucideIcons.eyeOff));
    await tester.pumpAndSettle();

    // Суммы скрыты → действие «показать» (eye).
    expect(find.byIcon(shadcn.LucideIcons.eye), findsOneWidget);
    expect(
      tester.widget<AppMoneyVisibility>(find.byType(AppMoneyVisibility)).hidden,
      isTrue,
    );
    // 22.25: скрытые суммы — крупные точки, не размытие.
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('••••••'), findsWidgets);

    await tester.tap(find.byIcon(shadcn.LucideIcons.eye));
    await tester.pumpAndSettle();

    expect(find.byIcon(shadcn.LucideIcons.eyeOff), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('начальное состояние блюра берётся из настройки', (tester) async {
    await pump(tester, total: _rubles(100), amountsHidden: true);

    expect(find.byIcon(shadcn.LucideIcons.eye), findsOneWidget);
    expect(
      tester.widget<AppMoneyVisibility>(find.byType(AppMoneyVisibility)).hidden,
      isTrue,
    );
    expect(find.text('••••••'), findsWidgets);
  });

  testWidgets('суммы скрыты: значение помечено hidden в семантике', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, total: _rubles(1234), amountsHidden: true);

    final blur = find
        .descendant(
          of: find.byType(DashboardNetWorth),
          matching: find.byType(AppAmountBlur),
        )
        .first;
    expect(tester.getSemantics(blur).flagsCollection.isHidden, isTrue);
    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
    handle.dispose();
  });

  testWidgets('на 320dp при скрытых суммах нет overflow', (tester) async {
    await pump(tester, width: 320, total: _rubles(1234), amountsHidden: true);

    expect(find.byType(DashboardNetWorth), findsOneWidget);
  });

  testWidgets('скрытые суммы: заголовок графика не блюрится, канвас — да', (
    tester,
  ) async {
    const summary = CashflowSummary(
      income: Money(minorUnits: 100000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 25000, currencyCode: 'RUB'),
      net: Money(minorUnits: 75000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    final queries = _Queries(
      _rubles(0),
      cashflowResult: summary,
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 5),
          summary: summary,
        ),
      ],
    );
    await pump(tester, width: 427, queries: queries, amountsHidden: true);

    expect(find.text(l10n.dashboardCashflowDynamics), findsOneWidget);
    // Заголовок «Динамика» не размывается (D21.4/H3)…
    expect(
      find.ancestor(
        of: find.text(l10n.dashboardCashflowDynamics),
        matching: find.byType(ImageFiltered),
      ),
      findsNothing,
    );
    // …а сам график — да.
    expect(
      find.ancestor(
        of: find.byType(AppCashflowChart),
        matching: find.byType(ImageFiltered),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'скрытые суммы: подписи подушки и налога не блюрятся (D21.4/H3)',
    (tester) async {
      final queries = _Queries(
        _rubles(3000),
        safetyResult: CashflowSummary(
          income: _rubles(3600),
          expense: _rubles(3000),
          net: _rubles(600),
          currencyCode: 'RUB',
        ),
        taxBase: _rubles(10000),
      );
      final vm = await pump(
        tester,
        width: 427,
        queries: queries,
        snapshots: [_snapshot(1, _rubles(3000))],
        amountsHidden: true,
      );

      for (final label in [
        l10n.dashboardSafetyAvgExpensesLabel,
        l10n.dashboardSafetyShortfallPrefix,
        l10n.dashboardTaxBaseLabel,
      ]) {
        expect(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(ImageFiltered),
          ),
          findsNothing,
          reason: label,
        );
      }
      // Суммы при этом скрыты точками (22.25): значений в дереве нет.
      expect(find.text('(${vm.formatMoney(_rubles(6000))})'), findsNothing);
      expect(find.text(vm.formatMoney(_rubles(10000))), findsNothing);
      expect(find.text('••••••'), findsWidgets);
    },
  );

  testWidgets('на 427dp контент Главной имеет отступ 16dp, как на Операциях', (
    tester,
  ) async {
    await pump(
      tester,
      width: 427,
      total: _rubles(100),
      snapshots: [_snapshot(1, _rubles(100))],
    );

    expect(tester.getTopLeft(find.byType(DashboardNetWorth)).dx, 16);
    for (final title in [
      l10n.dashboardOverview,
      l10n.dashboardCashflowTitle,
      l10n.dashboardInfoTitle,
      l10n.dashboardGoalsTitle,
      l10n.dashboardRecentTitle,
    ]) {
      expect(tester.getTopLeft(find.text(title).first).dx, 16, reason: title);
    }
  });

  testWidgets('на 640dp отступ Главной 24dp, как в дизайн-системе', (
    tester,
  ) async {
    await pump(
      tester,
      width: 640,
      total: _rubles(100),
      snapshots: [_snapshot(1, _rubles(100))],
    );

    expect(tester.getTopLeft(find.byType(DashboardNetWorth)).dx, 24);
  });

  testWidgets(
    '24.13: на широком экране линейная компоновка и все блоки на 100% ширины',
    (tester) async {
      final queries = _Queries(
        _rubles(3000),
        safetyResult: CashflowSummary(
          income: _rubles(3600),
          expense: _rubles(3000),
          net: _rubles(600),
          currencyCode: 'RUB',
        ),
        taxBase: _rubles(10000),
      );
      await pump(
        tester,
        width: 1000,
        total: _rubles(3000),
        queries: queries,
        snapshots: [
          _snapshot(1, _rubles(3000)),
          _investmentSnapshot(
            2,
            const [Money(minorUnits: 500000, currencyCode: 'RUB')],
            locked: const [Money(minorUnits: 100000, currencyCode: 'RUB')],
          ),
        ],
        goals: [_goal(1)],
      );

      final overview = tester.getTopLeft(
        find.text(l10n.dashboardOverview).first,
      );
      final cashflow = tester.getTopLeft(
        find.text(l10n.dashboardCashflowTitle).first,
      );
      final info = tester.getTopLeft(find.text(l10n.dashboardInfoTitle));
      final goals = tester.getTopLeft(
        find.text(l10n.dashboardGoalsTitle).first,
      );
      final recent = tester.getTopLeft(
        find.text(l10n.dashboardRecentTitle).first,
      );
      for (final point in [overview, cashflow, info, goals, recent]) {
        expect(point.dx, 24);
      }
      expect(overview.dy, lessThan(cashflow.dy));
      expect(cashflow.dy, lessThan(info.dy));
      expect(info.dy, lessThan(goals.dy));
      expect(goals.dy, lessThan(recent.dy));

      const contentWidth = 1000.0 - AppSpacing.lg * 2;
      expect(
        tester.getSize(find.byType(DashboardNetWorth)).width,
        contentWidth,
      );
      expect(
        tester.getSize(find.byType(DashboardCashflow)).width,
        contentWidth,
      );
      expect(
        tester.getSize(find.byType(DashboardInfoGrid)).width,
        contentWidth,
      );
      expect(tester.getSize(find.byType(DashboardGoals)).width, contentWidth);
      expect(
        tester.getSize(find.byType(DashboardRecentOperations)).width,
        contentWidth,
      );
      expect(find.byType(AppFloatingActionButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '24.13: «Информация» — одна карточка 2×2, равные высоты в строке, '
    'при скрытых суммах тоже',
    (tester) async {
      final queries = _Queries(
        _rubles(3000),
        safetyResult: CashflowSummary(
          income: _rubles(3600),
          expense: _rubles(3000),
          net: _rubles(600),
          currencyCode: 'RUB',
        ),
        taxBase: _rubles(10000),
      );
      await pump(
        tester,
        width: 1000,
        total: _rubles(3000),
        queries: queries,
        snapshots: [
          _snapshot(1, _rubles(3000)),
          _investmentSnapshot(
            2,
            const [Money(minorUnits: 500000, currencyCode: 'RUB')],
            locked: const [Money(minorUnits: 100000, currencyCode: 'RUB')],
          ),
        ],
      );

      expect(find.text(l10n.dashboardInfoTitle), findsOneWidget);
      expect(find.byType(DashboardCashflowDifference), findsOneWidget);
      expect(find.byType(DashboardLockedAssets), findsOneWidget);
      expect(find.byType(DashboardTaxEstimate), findsOneWidget);
      expect(find.byType(DashboardSafetyCushion), findsOneWidget);
      expect(find.byType(DashboardInfoGrid), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DashboardInfoGrid),
          matching: find.byType(AppCard),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DashboardInfoGrid),
          matching: find.byType(AppSection),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(DashboardInfoGrid),
          matching: find.byType(AppDivider),
        ),
        findsOneWidget,
      );

      void expectRows() {
        final diff = tester.getRect(find.byType(DashboardCashflowDifference));
        final locked = tester.getRect(find.byType(DashboardLockedAssets));
        final tax = tester.getRect(find.byType(DashboardTaxEstimate));
        final safety = tester.getRect(find.byType(DashboardSafetyCushion));
        expect(diff.top, closeTo(locked.top, 0.5));
        expect(diff.height, closeTo(locked.height, 0.5));
        expect(diff.width, closeTo(locked.width, 0.5));
        expect(diff.left, lessThan(locked.left));
        expect(tax.top, closeTo(safety.top, 0.5));
        expect(tax.height, closeTo(safety.height, 0.5));
        expect(tax.width, closeTo(safety.width, 0.5));
        expect(tax.left, closeTo(diff.left, 0.5));
        expect(safety.left, closeTo(locked.left, 0.5));
        expect(tax.top, greaterThan(diff.bottom));
      }

      void expectInfoIconsCentered() {
        for (final type in [
          DashboardLockedAssets,
          DashboardTaxEstimate,
          DashboardSafetyCushion,
        ]) {
          final cellRect = tester.getRect(find.byType(type));
          final iconRect = tester.getRect(
            find.descendant(
              of: find.byType(type),
              matching: find.byType(AppIconButton),
            ),
          );
          expect(
            iconRect.center.dy,
            closeTo(cellRect.center.dy, 1),
            reason: '$type',
          );
        }
      }

      expectRows();
      expectInfoIconsCentered();
      final lockedRect = tester.getRect(find.byType(DashboardLockedAssets));
      final ink = find.descendant(
        of: find.byType(DashboardLockedAssets),
        matching: find.byType(AppInkWell),
      );
      expect(ink, findsOneWidget);
      // 26.8: область ссылки — только контент без info-кнопки/тултипа.
      final inkRect = tester.getRect(ink);
      final infoRect = tester.getRect(
        find.descendant(
          of: find.byType(DashboardLockedAssets),
          matching: find.byType(AppIconButton),
        ),
      );
      expect(inkRect.contains(infoRect.center), isFalse);
      expect(inkRect.left, greaterThanOrEqualTo(lockedRect.left));
      expect(inkRect.right, lessThanOrEqualTo(lockedRect.right));
      expect(
        find.ancestor(
          of: ink,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ClipRRect && widget.borderRadius == AppRadii.card,
          ),
        ),
        findsWidgets,
      );
      await tester.tap(find.byIcon(shadcn.LucideIcons.eyeOff));
      await tester.pumpAndSettle();
      expectRows();
      expectInfoIconsCentered();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '24.13: «Информация» на узком экране — одна колонка без пустых ячеек',
    (tester) async {
      final queries = _Queries(
        _rubles(3000),
        safetyResult: CashflowSummary(
          income: _rubles(3600),
          expense: _rubles(3000),
          net: _rubles(600),
          currencyCode: 'RUB',
        ),
        taxBase: _rubles(10000),
      );
      await pump(
        tester,
        width: 360,
        total: _rubles(3000),
        queries: queries,
        snapshots: [
          _snapshot(1, _rubles(3000)),
          _investmentSnapshot(
            2,
            const [Money(minorUnits: 500000, currencyCode: 'RUB')],
            locked: const [Money(minorUnits: 100000, currencyCode: 'RUB')],
          ),
        ],
        largeText: true,
      );

      final diff = tester.getRect(find.byType(DashboardCashflowDifference));
      final locked = tester.getRect(find.byType(DashboardLockedAssets));
      final tax = tester.getRect(find.byType(DashboardTaxEstimate));
      final safety = tester.getRect(find.byType(DashboardSafetyCushion));
      for (final rect in [locked, tax, safety]) {
        expect(rect.left, closeTo(diff.left, 0.5));
        expect(rect.width, closeTo(diff.width, 0.5));
      }
      expect(diff.top, lessThan(locked.top));
      expect(locked.top, lessThan(tax.top));
      expect(tax.top, lessThan(safety.top));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '24.13: цели — две колонки на широком, одна на узком, равные высоты',
    (tester) async {
      final goals = [
        _namedGoal(1, 'Отпуск'),
        _namedGoal(
          2,
          'Очень длинное название финансовой цели для проверки переноса',
        ),
        _namedGoal(3, 'Дом'),
      ];
      await pump(
        tester,
        width: 1000,
        goals: goals,
        snapshots: [_snapshot(1, _rubles(500))],
      );
      final cards = find.byType(AppGoalCard);
      expect(cards, findsNWidgets(3));
      final first = tester.getRect(cards.at(0));
      final second = tester.getRect(cards.at(1));
      final third = tester.getRect(cards.at(2));
      expect(first.top, closeTo(second.top, 0.5));
      expect(first.height, closeTo(second.height, 0.5));
      expect(first.width, closeTo(second.width, 0.5));
      expect(first.left, lessThan(second.left));
      expect(third.top, greaterThan(first.bottom));
      expect(third.left, closeTo(first.left, 0.5));
      expect(third.width, closeTo(first.width, 0.5));

      await pump(
        tester,
        width: 360,
        goals: goals,
        snapshots: [_snapshot(1, _rubles(500))],
      );
      final narrow = find.byType(AppGoalCard);
      final n1 = tester.getRect(narrow.at(0));
      final n2 = tester.getRect(narrow.at(1));
      final n3 = tester.getRect(narrow.at(2));
      for (final rect in [n2, n3]) {
        expect(rect.left, closeTo(n1.left, 0.5));
        expect(rect.width, closeTo(n1.width, 0.5));
      }
      expect(n1.top, lessThan(n2.top));
      expect(n2.top, lessThan(n3.top));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('просроченные счета: только неархивные с endDate < today', (
    tester,
  ) async {
    await pump(
      tester,
      width: 427,
      total: _rubles(100),
      snapshots: [
        _snapshot(1, _rubles(100), endDate: LocalDate(2026, 11, 18)),
        _snapshot(2, _rubles(100), endDate: _today),
        _snapshot(3, _rubles(100), endDate: LocalDate(2026, 12, 1)),
        _snapshot(
          4,
          _rubles(100),
          endDate: LocalDate(2026, 11, 1),
          archivedAt: DateTime.utc(2026, 11, 2),
        ),
      ],
    );

    expect(find.text(l10n.dashboardOverdueTitle), findsOneWidget);
    expect(find.text('Счёт 1'), findsOneWidget);
    expect(find.text(l10n.dashboardOverdueEnded('18.11.2026')), findsOneWidget);
    expect(find.text('Счёт 2'), findsNothing);
    expect(find.text('Счёт 3'), findsNothing);
    expect(find.text('Счёт 4'), findsNothing);
  });

  testWidgets('просроченные счета: пусто — блока нет', (tester) async {
    await pump(tester, width: 427, total: _rubles(100));
    expect(find.text(l10n.dashboardOverdueTitle), findsNothing);
  });

  testWidgets('просроченные счета обновляются по стриму активов', (
    tester,
  ) async {
    final controller = StreamController<List<AssetSnapshot>>.broadcast();
    addTearDown(controller.close);
    final vm = viewModel(total: _rubles(100), assetController: controller);
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: DashboardScreen(viewModel: vm),
      ),
    );
    await tester.pump();

    controller.add(const []);
    await tester.pumpAndSettle();
    expect(find.text(l10n.dashboardOverdueTitle), findsNothing);

    controller.add([
      _snapshot(1, _rubles(100), endDate: LocalDate(2026, 11, 18)),
    ]);
    await tester.pumpAndSettle();
    expect(find.text(l10n.dashboardOverdueTitle), findsOneWidget);
    expect(find.text('Счёт 1'), findsOneWidget);

    controller.add(const []);
    await tester.pumpAndSettle();
    expect(find.text(l10n.dashboardOverdueTitle), findsNothing);
  });

  testWidgets('просроченные счета: 3 строки, Ещё разворачивает, tap в детали', (
    tester,
  ) async {
    final vm = viewModel(
      total: _rubles(100),
      snapshots: [
        for (var id = 1; id <= 4; id++)
          _snapshot(id, _rubles(100), endDate: LocalDate(2026, 11, id)),
      ],
    );
    addTearDown(vm.dispose);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => DashboardScreen(viewModel: vm),
        ),
        GoRoute(
          path: '/assets/:id',
          builder: (context, state) =>
              AppText('ASSET:${state.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Счёт 4'), findsNothing);
    await tester.ensureVisible(find.text('Счёт 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Счёт 1'));
    await tester.pumpAndSettle();
    expect(find.text('ASSET:1'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.dashboardOverdueMore(1)));
    await tester.tap(find.text(l10n.dashboardOverdueMore(1)));
    await tester.pump();
    expect(find.text('Счёт 4'), findsOneWidget);
    expect(find.text(l10n.dashboardOverdueMore(1)), findsNothing);
  });

  testWidgets(
    '320dp, font 1.3, тёмная тема: 4 просроченных счёта без overflow',
    (tester) async {
      await pump(
        tester,
        width: 320,
        dark: true,
        largeText: true,
        total: _rubles(100),
        snapshots: [
          for (var id = 1; id <= 4; id++)
            _snapshot(
              id,
              _rubles(100),
              endDate: LocalDate(2026, 11, id),
              name: 'Очень длинное название счёта с просроченным сроком $id',
            ),
        ],
      );

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.dashboardOverdueTitle), findsOneWidget);
    },
  );

  testWidgets('данные: net worth, достигнутая цель и последняя операция', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      total: _rubles(1500),
      goals: [_goal(1)],
      snapshots: [_snapshot(1, _rubles(1500))],
      operations: [_operation(1, 1, 500)],
    );

    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
    expect(find.text('Отпуск'), findsOneWidget);
    expect(find.text(l10n.goalStatusAchieved), findsOneWidget);
    expect(find.text('Счёт 1'), findsOneWidget);
    expect(find.text(l10n.dashboardGoalsEmpty), findsNothing);
    expect(find.text(l10n.dashboardRecentEmpty), findsNothing);
    expect(find.text(vm.formatMoney(_rubles(1500))), findsWidgets);
  });

  testWidgets('последние операции показывают знак по типу', (tester) async {
    final vm = await pump(
      tester,
      total: _rubles(1500),
      snapshots: [_snapshot(1, _rubles(1500))],
      operations: [
        _operation(1, 1, 500),
        _operation(2, 1, 300, kind: AssetTransactionKind.withdrawal),
      ],
    );

    expect(find.text('+${vm.formatMoney(_rubles(500))}'), findsOneWidget);
    expect(find.text('−${vm.formatMoney(_rubles(300))}'), findsOneWidget);
  });

  testWidgets('мультивалютная инвестиция в net worth и прогрессе цели', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      total: _rubles(111040),
      goals: [_goal(1, target: 110000)],
      snapshots: [
        _investmentSnapshot(1, const [
          Money(minorUnits: 10000000, currencyCode: 'RUB'),
          Money(minorUnits: 12000, currencyCode: 'USD'),
        ]),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(111040))), findsWidgets);
    // Без USD-позиции 100 000 RUB не закрывают цель на 110 000.
    expect(find.text(l10n.goalStatusAchieved), findsOneWidget);
  });

  testWidgets('чистый капитал: разбивка только по ненулевым категориям', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      width: 427,
      queries: _Queries(
        _rubles(1000),
        byKind: {
          AssetKind.account: _rubles(150),
          AssetKind.investment: _rubles(0),
          AssetKind.property: _rubles(800),
        },
      ),
    );

    expect(find.text(l10n.dashboardNetWorthAccounts), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(150))), findsOneWidget);
    expect(find.text(l10n.dashboardNetWorthInvestments), findsNothing);
    expect(find.text(l10n.dashboardNetWorthProperty), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(800))), findsOneWidget);
  });

  testWidgets('чистый капитал: отрицательный счёт виден в разбивке', (
    tester,
  ) async {
    const negative = Money(minorUnits: -5000, currencyCode: 'RUB');
    final vm = await pump(
      tester,
      width: 427,
      queries: _Queries(
        _rubles(100),
        byKind: {
          AssetKind.account: negative,
          AssetKind.investment: _rubles(0),
          AssetKind.property: _rubles(0),
        },
      ),
    );

    expect(find.text(l10n.dashboardNetWorthAccounts), findsOneWidget);
    expect(find.text(vm.formatMoney(negative)), findsOneWidget);
    expect(find.text(l10n.dashboardNetWorthProperty), findsNothing);
  });

  testWidgets('чистый капитал: при ошибке курса разбивки нет', (tester) async {
    await pump(
      tester,
      width: 427,
      error: const DomainException(DomainErrorCode.rateUnavailable),
    );

    expect(find.text(l10n.dashboardNetWorthAccounts), findsNothing);
    expect(find.text(l10n.dashboardNetWorthInvestments), findsNothing);
    expect(find.text(l10n.dashboardNetWorthProperty), findsNothing);
  });

  testWidgets('плашка резервного курса: показана с датой (BR-C-9)', (
    tester,
  ) async {
    final stale = LocalDate(2026, 11, 14);
    final vm = await pump(
      tester,
      width: 427,
      queries: _Queries(_rubles(1000), staleRateDate: stale),
    );

    expect(vm.staleRateDate.value, stale);
    expect(
      find.text(
        l10n.dashboardStaleRateBanner(const DateFormatter().format(stale)),
      ),
      findsOneWidget,
    );
    expect(find.byType(AppWarningBanner), findsOneWidget);
  });

  testWidgets('плашка резервного курса скрыта при точных курсах (BR-C-9)', (
    tester,
  ) async {
    final vm = await pump(tester, width: 427, queries: _Queries(_rubles(1000)));

    expect(vm.staleRateDate.value, isNull);
    expect(find.byType(AppWarningBanner), findsNothing);
  });

  testWidgets('налог: резервный курс в базе включает плашку (BR-C-9/C4)', (
    tester,
  ) async {
    final stale = LocalDate(2026, 10, 1);
    final queries = _Queries(
      _rubles(3000),
      taxBase: _rubles(10000),
      taxStaleRateDate: stale,
    );
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(vm.staleRateDate.value, stale);
    expect(find.byType(AppWarningBanner), findsOneWidget);
  });

  // 22.26: кнопка обновления курсов на плашке резервного курса.
  RateRefreshService refreshServiceFor(_Rates rates) => RateRefreshService(
    currencyRepository: _Currencies(),
    rateRepository: rates,
  );

  testWidgets('плашка: рефреш обновляет курсы, плашка уходит (22.26)', (
    tester,
  ) async {
    final stale = LocalDate(2026, 11, 14);
    final queries = _Queries(_rubles(1000), staleRateDate: stale);
    final rates = _Rates()..onFetched = () => queries.staleRateDate = null;
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      rateRefreshService: refreshServiceFor(rates),
    );

    expect(find.byType(AppWarningBanner), findsOneWidget);
    expect(find.byIcon(shadcn.LucideIcons.refreshCw), findsOneWidget);

    await tester.tap(find.byIcon(shadcn.LucideIcons.refreshCw));
    await tester.pumpAndSettle();

    expect(rates.fetched, ['USD', 'EUR']);
    expect(find.text(l10n.currenciesRefreshDone(2)), findsOneWidget);
    // Свежие курсы пересчитали staleRateDate — плашка исчезла.
    expect(vm.staleRateDate.value, isNull);
    expect(find.byType(AppWarningBanner), findsNothing);

    // Прожечь таймер тоста (4 c), иначе invariant pending-timer.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('плашка: ошибка рефреша оставляет плашку и тост (22.26)', (
    tester,
  ) async {
    final stale = LocalDate(2026, 11, 14);
    final rates = _Rates()..failFetch = true;
    final vm = await pump(
      tester,
      width: 427,
      queries: _Queries(_rubles(1000), staleRateDate: stale),
      rateRefreshService: refreshServiceFor(rates),
    );

    await tester.tap(find.byIcon(shadcn.LucideIcons.refreshCw));
    await tester.pumpAndSettle();

    expect(rates.fetched, ['USD', 'EUR']);
    expect(find.text(l10n.currenciesRefreshFailed(2)), findsOneWidget);
    expect(vm.staleRateDate.value, stale);
    expect(find.byType(AppWarningBanner), findsOneWidget);
    expect(vm.refreshingRates.value, isFalse);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('плашка: pending блокирует повторный рефреш (22.26)', (
    tester,
  ) async {
    final stale = LocalDate(2026, 11, 14);
    final queries = _Queries(_rubles(1000), staleRateDate: stale);
    final gate = Completer<void>();
    final rates = _Rates();
    rates
      ..onFetched = () {
        queries.staleRateDate = null;
      }
      ..fetchGate = gate;
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      rateRefreshService: refreshServiceFor(rates),
    );

    await tester.tap(find.byIcon(shadcn.LucideIcons.refreshCw));
    await tester.pump(const Duration(milliseconds: 300));

    expect(vm.refreshingRates.value, isTrue);
    // VM-гард: второй запуск в полёте отклоняется без сети.
    expect(await vm.refreshRates(), isNull);
    expect(rates.fetched, ['USD']);

    gate.complete();
    await tester.pumpAndSettle();

    expect(vm.refreshingRates.value, isFalse);
    expect(rates.fetched, ['USD', 'EUR']);
    expect(find.text(l10n.currenciesRefreshDone(2)), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('27.2: pull-to-refresh обновляет курсы на Главной', (
    tester,
  ) async {
    final rates = _Rates();
    final vm = await pump(
      tester,
      width: 427,
      queries: _Queries(_rubles(1000)),
      rateRefreshService: refreshServiceFor(rates),
    );
    expect(find.byType(AppRefreshIndicator), findsOneWidget);
    expect(rates.fetched, isEmpty);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();

    expect(rates.fetched, ['USD', 'EUR']);
    expect(vm.refreshingRates.value, isFalse);
    expect(find.text(l10n.currenciesRefreshDone(2)), findsNothing);
  });

  testWidgets(
    '27.2: ошибка pull-to-refresh показывает тост и не роняет экран',
    (tester) async {
      final rates = _Rates()..failFetch = true;
      await pump(
        tester,
        width: 427,
        queries: _Queries(_rubles(1000)),
        rateRefreshService: refreshServiceFor(rates),
      );

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 400),
      );
      await tester.pumpAndSettle();

      expect(rates.fetched, ['USD', 'EUR']);
      expect(find.text(l10n.currenciesRefreshFailed(2)), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('заблокированные: без отметок блок не выводится (22.13)', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      width: 427,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(vm.hasLockedAssets.value, isFalse);
    expect(find.byType(DashboardLockedAssets), findsNothing);
    expect(find.text(l10n.dashboardLockedTitle), findsNothing);
  });

  testWidgets('заблокированные: резервный курс даёт сумму и дату (BR-C-9)', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      width: 427,
      total: _rubles(100000),
      snapshots: [
        _investmentSnapshot(
          1,
          const [Money(minorUnits: 10000000, currencyCode: 'RUB')],
          locked: const [Money(minorUnits: 10000, currencyCode: 'USD')],
        ),
      ],
      latestRates: {'USD': Decimal.fromInt(90)},
    );

    expect(vm.lockedTotal.value, _rubles(9000));
    expect(vm.lockedError.value, isNull);
    expect(vm.staleRateDate.value, _today);
  });

  testWidgets('заблокированные: сумма двух отметок в базовой валюте', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [Money(minorUnits: 10000000, currencyCode: 'RUB')],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
        _investmentSnapshot(
          2,
          const [Money(minorUnits: 500, currencyCode: 'EUR')],
          locked: const [Money(minorUnits: 500, currencyCode: 'EUR')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(90), 'EUR': Decimal.fromInt(100)},
    );

    expect(vm.hasLockedAssets.value, isTrue);
    expect(vm.lockedTotal.value, _rubles(9410));
    expect(vm.lockedError.value, isNull);
  });

  testWidgets('заблокированные: доля от инвестиций, архив не учитывается', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
        _investmentSnapshot(
          2,
          const [Money(minorUnits: 100000, currencyCode: 'RUB')],
          locked: const [Money(minorUnits: 5000, currencyCode: 'USD')],
          archivedAt: DateTime.utc(2026, 11, 1),
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(vm.hasLockedAssets.value, isTrue);
    expect(vm.lockedTotal.value, _rubles(9108));
    expect(vm.lockedShare.value, Decimal.parse('0.0820'));
  });

  testWidgets('заблокированные: без стоимости инвестиций доля скрыта', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      total: _rubles(0),
      queries: _Queries(
        _rubles(0),
        byKind: {
          AssetKind.account: _rubles(0),
          AssetKind.investment: _rubles(0),
          AssetKind.property: _rubles(0),
        },
      ),
      snapshots: [
        _investmentSnapshot(
          1,
          const [Money(minorUnits: 10000000, currencyCode: 'RUB')],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(vm.hasLockedAssets.value, isTrue);
    expect(vm.lockedTotal.value, _rubles(9108));
    expect(vm.lockedShare.value, isNull);
  });

  testWidgets('заблокированные: нехватка курса, затем пересчёт', (
    tester,
  ) async {
    final rates = <String, Decimal>{};
    final vm = await pump(
      tester,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: rates,
    );

    expect(vm.hasLockedAssets.value, isTrue);
    expect(vm.lockedTotal.value, isNull);
    expect(vm.lockedError.value, DomainErrorCode.rateUnavailable);
    expect(vm.lockedShare.value, isNull);

    rates['USD'] = Decimal.fromInt(92);
    markExchangeRateChanged();
    await tester.pumpAndSettle();

    expect(vm.lockedTotal.value, _rubles(9108));
    expect(vm.lockedError.value, isNull);
    expect(vm.lockedShare.value, Decimal.parse('0.0820'));
  });

  testWidgets('заблокированные пересчитываются при смене базовой валюты', (
    tester,
  ) async {
    final settings = StreamController<Currency>.broadcast();
    addTearDown(settings.close);
    final queries = _Queries(
      _rubles(111040),
      byKind: {
        AssetKind.account: _rubles(0),
        AssetKind.investment: _rubles(111040),
        AssetKind.property: _rubles(0),
      },
    );
    final vm = await pump(
      tester,
      queries: queries,
      settingsController: settings,
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );
    settings.add(_rub);
    await tester.pumpAndSettle();
    expect(vm.lockedTotal.value, _rubles(9108));
    expect(vm.lockedShare.value, Decimal.parse('0.0820'));

    queries.total = const Money(minorUnits: 9900, currencyCode: 'USD');
    queries.byKind = {
      AssetKind.account: const Money(minorUnits: 0, currencyCode: 'USD'),
      AssetKind.investment: const Money(minorUnits: 9900, currencyCode: 'USD'),
      AssetKind.property: const Money(minorUnits: 0, currencyCode: 'USD'),
    };
    settings.add(_usd);
    await tester.pumpAndSettle();

    expect(
      vm.lockedTotal.value,
      const Money(minorUnits: 9900, currencyCode: 'USD'),
    );
    expect(vm.lockedShare.value, Decimal.one);
  });

  testWidgets('заблокированные: без отметок блок скрыт', (tester) async {
    await pump(
      tester,
      width: 427,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(1, const [
          Money(minorUnits: 12000, currencyCode: 'USD'),
        ]),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(find.text(l10n.dashboardLockedTitle), findsNothing);
  });

  testWidgets('заблокированные: сумма, доля, тултип и a11y-подпись', (
    tester,
  ) async {
    final vm = await pump(
      tester,
      width: 427,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(find.text(l10n.dashboardLockedTitle), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(9108))), findsOneWidget);
    expect(find.text(l10n.dashboardLockedShare('8,2')), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.dashboardLockedInfoLabel),
      findsOneWidget,
    );
    expect(find.byIcon(shadcn.LucideIcons.info), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.dashboardLockedInfoLabel));
    await tester.pumpAndSettle();
    expect(find.text(l10n.dashboardLockedTooltip), findsOneWidget);
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();
  });

  testWidgets('заблокированные: без курса — «Курс недоступен», блок виден', (
    tester,
  ) async {
    await pump(
      tester,
      width: 427,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
    );

    expect(find.text(l10n.dashboardLockedTitle), findsOneWidget);
    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.dashboardLockedInfoLabel),
      findsOneWidget,
    );
    expect(find.textContaining('от инвестиций'), findsNothing);
  });

  testWidgets('заблокированные: кастомная валюта появляется после эмита', (
    tester,
  ) async {
    const kzt = Currency(
      code: 'KZT',
      name: 'Тенге',
      fractionDigits: 2,
      isPreset: true,
      isEnabled: true,
    );
    final currencies = StreamController<List<Currency>>.broadcast();
    addTearDown(currencies.close);
    final vm = await pump(
      tester,
      width: 427,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 500000, currencyCode: 'KZT'),
          ],
          locked: const [Money(minorUnits: 10000, currencyCode: 'KZT')],
        ),
      ],
      rates: {'KZT': Decimal.parse('0.2')},
      currencyController: currencies,
    );

    expect(find.text(l10n.dashboardLockedTitle), findsNothing);

    currencies.add(const [_rub, _usd, _eur, kzt]);
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardLockedTitle), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(20))), findsOneWidget);
  });

  testWidgets('заблокированные: тап открывает экран активов', (tester) async {
    final vm = viewModel(
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );
    addTearDown(vm.dispose);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => DashboardScreen(viewModel: vm),
        ),
        GoRoute(
          path: '/assets',
          builder: (context, state) => const AppText('ASSETS'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(vm.formatMoney(_rubles(9108))));
    await tester.pumpAndSettle();

    expect(find.text('ASSETS'), findsOneWidget);
  });

  testWidgets('заблокированные: 320dp, 1.3, тёмная тема — без overflow', (
    tester,
  ) async {
    await pump(
      tester,
      width: 320,
      dark: true,
      largeText: true,
      total: _rubles(111040),
      snapshots: [
        _investmentSnapshot(
          1,
          const [
            Money(minorUnits: 10000000, currencyCode: 'RUB'),
            Money(minorUnits: 12000, currencyCode: 'USD'),
          ],
          locked: const [Money(minorUnits: 9900, currencyCode: 'USD')],
        ),
      ],
      rates: {'USD': Decimal.fromInt(92)},
    );

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardLockedTitle), findsOneWidget);
    expect(find.text(l10n.dashboardLockedShare('8,2')), findsOneWidget);
  });

  testWidgets('подушка: runway, средний расход и недостача (22.20)', (
    tester,
  ) async {
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyMonths(3)), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyAvgExpensesLabel), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(1000))), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyShortfallPrefix), findsOneWidget);
    // Недостача: цель 6000 − наличные 3000.
    expect(find.text(vm.formatMoney(_rubles(3000))), findsWidgets);
    expect(queries.lastSafetyFilter?.period?.start, LocalDate(2026, 8, 1));
    expect(queries.lastSafetyFilter?.period?.end, LocalDate(2026, 10, 31));
  });

  testWidgets('подушка: без расходов карточки нет', (tester) async {
    await pump(tester, width: 427, total: _rubles(3000));
    expect(find.text(l10n.dashboardSafetyTitle), findsNothing);
  });

  testWidgets('подушка: без счетов не показывается', (tester) async {
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    await pump(tester, width: 427, queries: queries);
    expect(find.text(l10n.dashboardSafetyTitle), findsNothing);
  });

  testWidgets('подушка перезагружается при смене базовой валюты', (
    tester,
  ) async {
    final settings = StreamController<Currency>.broadcast();
    addTearDown(settings.close);
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      settingsController: settings,
    );
    final before = queries.safetyQueries;
    settings.add(_usd);
    await tester.pumpAndSettle();
    expect(queries.safetyQueries, greaterThan(before));
  });

  testWidgets('подушка остаётся при ошибке курса net worth (S1)', (
    tester,
  ) async {
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyMonths(3)), findsOneWidget);

    // Мультивалютная инвестиция в чистом капитале даёт rateUnavailable, но
    // подушке нужны только счета и денежный поток (D21.5/S1).
    queries.error = const DomainException(DomainErrorCode.rateUnavailable);
    markExchangeRateChanged();
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyMonths(3)), findsOneWidget);
  });

  testWidgets('подушка: ошибка курса в safety-запросе — inline (S2/S5)', (
    tester,
  ) async {
    final queries = _Queries(
      _rubles(3000),
      safetyError: const DomainException(DomainErrorCode.rateUnavailable),
    );
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(vm.safetyCushionError.value, DomainErrorCode.rateUnavailable);
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
  });

  testWidgets('подушка: нет курса для счёта — inline (S5)', (tester) async {
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [
        _snapshot(
          1,
          const Money(minorUnits: 100000, currencyCode: 'USD'),
          currencyCode: 'USD',
        ),
      ],
    );

    expect(vm.safetyCushionError.value, DomainErrorCode.rateUnavailable);
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
  });

  testWidgets('подушка: счёт в валюте с резервным курсом (S4)', (tester) async {
    final queries = _Queries(
      _rubles(0),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [
        _snapshot(
          1,
          const Money(minorUnits: 100000, currencyCode: 'USD'),
          currencyCode: 'USD',
        ),
      ],
      latestRates: {'USD': Decimal.fromInt(90)},
    );

    expect(vm.safetyCushionError.value, isNull);
    expect(vm.safetyCushion.value!.cash, _rubles(90000));
    expect(vm.staleRateDate.value, _today);
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
  });

  testWidgets('подушка скрывается при ошибке safety-запроса', (tester) async {
    final queries = _Queries(
      _rubles(3000),
      safetyError: const DomainException(DomainErrorCode.storageFailure),
    );
    await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(find.text(l10n.dashboardSafetyTitle), findsNothing);
    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
  });

  testWidgets('ошибка курса net worth не скрывает цели и операции', (
    tester,
  ) async {
    await pump(
      tester,
      error: const DomainException(DomainErrorCode.rateUnavailable),
    );

    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    expect(find.text(l10n.dashboardGoalsEmpty), findsOneWidget);
    expect(find.text(l10n.dashboardRecentEmpty), findsOneWidget);
    expect(find.text(l10n.errorStateTitle), findsNothing);
  });

  testWidgets('ошибка курса: устаревший RUB-снимок не протекает в подпись', (
    tester,
  ) async {
    final queries = _Queries(_rubles(1500));
    final settings = StreamController<Currency>.broadcast();
    addTearDown(settings.close);
    final vm = await pump(
      tester,
      queries: queries,
      settingsController: settings,
    );
    expect(vm.netWorth.value, isNotNull);
    expect(find.textContaining('· RUB'), findsOneWidget);

    queries.error = const DomainException(DomainErrorCode.rateUnavailable);
    settings.add(_usd);
    await tester.pumpAndSettle();

    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    expect(find.textContaining('· USD'), findsOneWidget);
    expect(find.textContaining('· RUB'), findsNothing);
  });

  testWidgets('событие изменения курса пересчитывает Главную', (tester) async {
    final queries = _Queries(_rubles(1500));
    final vm = await pump(tester, queries: queries);
    expect(find.text(vm.formatMoney(_rubles(1500))), findsWidgets);

    queries.total = _rubles(2000);
    markExchangeRateChanged();
    await tester.pumpAndSettle();

    expect(find.text(vm.formatMoney(_rubles(2000))), findsWidgets);
  });

  testWidgets('ошибка курса скрывает stale cashflow-суммы', (tester) async {
    final queries = _Queries(
      _rubles(1500),
      cashflowResult: const CashflowSummary(
        income: Money(minorUnits: 100000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 0, currencyCode: 'RUB'),
        net: Money(minorUnits: 100000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      ),
    );
    final vm = await pump(tester, queries: queries);
    expect(find.text(vm.formatMoney(_rubles(1000))), findsWidgets);

    queries.cashflowError = const DomainException(
      DomainErrorCode.rateUnavailable,
    );
    markExchangeRateChanged();
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardCashflowRateUnavailable), findsOneWidget);
    expect(find.text(l10n.analyticsEnterRate), findsOneWidget);
    expect(find.text(l10n.dashboardCashflowTitle), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(1000))), findsNothing);
  });

  testWidgets('ошибка курса в обоих блоках не дублирует сообщение', (
    tester,
  ) async {
    await pump(
      tester,
      error: const DomainException(DomainErrorCode.rateUnavailable),
      cashflowError: const DomainException(DomainErrorCode.rateUnavailable),
    );

    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    expect(find.text(l10n.dashboardCashflowRateUnavailable), findsOneWidget);
    expect(find.text(l10n.analyticsEnterRate), findsOneWidget);
  });

  testWidgets('ошибка курса: 320dp, 1.3, тёмная тема — без overflow', (
    tester,
  ) async {
    await pump(
      tester,
      error: const DomainException(DomainErrorCode.rateUnavailable),
      cashflowError: const DomainException(DomainErrorCode.rateUnavailable),
      width: 320,
      dark: true,
      largeText: true,
    );

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardCashflowRateUnavailable), findsOneWidget);
  });

  testWidgets('320dp, font 1.3, тёмная тема — без overflow', (tester) async {
    await pump(tester, width: 320, dark: true, largeText: true);

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardNetWorthTitle), findsOneWidget);
    expect(find.byType(AppFloatingActionButton), findsOneWidget);
  });

  testWidgets('320dp, font 1.3, тёмная тема: подушка без overflow', (
    tester,
  ) async {
    final queries = _Queries(
      _rubles(3000),
      safetyResult: CashflowSummary(
        income: _rubles(3600),
        expense: _rubles(3000),
        net: _rubles(600),
        currencyCode: 'RUB',
      ),
    );
    await pump(
      tester,
      width: 320,
      dark: true,
      largeText: true,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
  });

  testWidgets('повторная эмиссия обновляет данные, dispose отменяет подписки', (
    tester,
  ) async {
    final assets = StreamController<List<AssetSnapshot>>.broadcast();
    final operations = StreamController<List<AssetTransaction>>.broadcast();
    addTearDown(assets.close);
    addTearDown(operations.close);
    final queries = _Queries(_rubles(0));
    final vm = DashboardViewModel(
      queries: queries,
      goalRepository: _Goals(const []),
      assetRepository: _Assets(const [], controller: assets),
      transactionRepository: _Transactions(const [], controller: operations),
      cashflowRepository: _Cashflows(),
      settingsRepository: _Settings(),
      displaySettings: _DisplaySettings(),
      currencyRepository: _Currencies(),
      rateRepository: _Rates(),
      categoryRepository: _Categories(),
      now: () => _today,
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: DashboardScreen(viewModel: vm),
      ),
    );
    queries.total = _rubles(1000);
    assets.add([_snapshot(1, _rubles(1000))]);
    operations.add([_operation(1, 1, 500)]);
    await tester.pumpAndSettle();

    expect(find.text(vm.formatMoney(_rubles(1000))), findsWidgets);
    expect(find.text('Счёт 1'), findsOneWidget);

    queries.total = _rubles(2000);
    assets.add([_snapshot(1, _rubles(2000)), _snapshot(2, _rubles(0))]);
    operations.add([_operation(1, 1, 500), _operation(2, 2, 700)]);
    await tester.pumpAndSettle();

    expect(find.text(vm.formatMoney(_rubles(2000))), findsWidgets);
    expect(find.text('Счёт 2'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(assets.hasListener, isFalse);
    expect(operations.hasListener, isFalse);
  });

  testWidgets('24.13: FAB открывает меню быстрых действий и ведёт на формы', (
    tester,
  ) async {
    final vm = viewModel();
    addTearDown(vm.dispose);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => DashboardScreen(viewModel: vm),
        ),
        GoRoute(
          path: '/cashflow/new',
          builder: (context, state) =>
              AppText('KIND:${state.uri.queryParameters['kind']}'),
        ),
        GoRoute(
          path: '/transactions/transfer/new',
          builder: (context, state) => const AppText('TRANSFER'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    Future<void> openMenu() async {
      await tester.tap(find.byType(AppFloatingActionButton));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    await openMenu();
    expect(find.text(l10n.cashflowIncome), findsOneWidget);
    expect(find.text(l10n.cashflowExpense), findsOneWidget);
    expect(find.text(l10n.transferAction), findsOneWidget);
    await tester.tap(find.text(l10n.cashflowIncome));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('KIND:income'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await openMenu();
    await tester.tap(find.text(l10n.cashflowExpense));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('KIND:expense'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await openMenu();
    await tester.tap(find.text(l10n.transferAction));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('TRANSFER'), findsOneWidget);
  });

  testWidgets('cashflow года и переход в аналитику с периодом year (24.12)', (
    tester,
  ) async {
    const summary = CashflowSummary(
      income: Money(minorUnits: 100000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 25000, currencyCode: 'RUB'),
      net: Money(minorUnits: 75000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    final queries = _Queries(
      _rubles(0),
      cashflowResult: summary,
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 5),
          summary: summary,
        ),
      ],
    );
    final vm = viewModel(queries: queries);
    addTearDown(vm.dispose);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => DashboardScreen(viewModel: vm),
        ),
        GoRoute(
          path: '/more/analytics',
          builder: (context, state) =>
              AppText('PERIOD:${state.uri.queryParameters['period']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardCashflowTitle), findsWidgets);
    expect(find.text(vm.formatMoney(summary.income)), findsWidgets);
    expect(
      vm.cashflowRange,
      DateRange(start: LocalDate(2026, 1, 1), end: LocalDate(2026, 11, 19)),
    );
    expect(vm.cashflowSummary.value, summary);
    expect(vm.cashflowPoints.value, hasLength(1));
    final yearRange = DateRange(
      start: LocalDate(2026, 1, 1),
      end: LocalDate(2026, 11, 19),
    );
    expect(queries.lastCashflowFilter?.period, yearRange);
    expect(queries.lastSeriesFilter?.period, yearRange);

    await tester.tap(find.byType(AppCashflowSummary));
    await tester.pumpAndSettle();

    expect(find.text('PERIOD:year'), findsOneWidget);
  });

  testWidgets('пустой год: CTA ведёт на добавление расхода', (tester) async {
    final vm = viewModel();
    addTearDown(vm.dispose);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => DashboardScreen(viewModel: vm),
        ),
        GoRoute(
          path: '/cashflow/new',
          builder: (context, state) =>
              AppText('KIND:${state.uri.queryParameters['kind']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.dashboardAddExpense));
    await tester.pumpAndSettle();

    expect(find.text('KIND:expense'), findsOneWidget);
  });

  testWidgets('ошибка курса cashflow не скрывает секцию молча', (tester) async {
    await pump(
      tester,
      cashflowError: const DomainException(DomainErrorCode.rateUnavailable),
    );

    expect(find.text(l10n.dashboardCashflowTitle), findsOneWidget);
    expect(find.text(l10n.dashboardCashflowRateUnavailable), findsOneWidget);
    expect(find.text(l10n.analyticsEnterRate), findsOneWidget);
    expect(find.text(l10n.dashboardGoalsEmpty), findsOneWidget);
  });

  testWidgets('cashflow обновляется по стриму и при смене базовой валюты', (
    tester,
  ) async {
    final cashflows = StreamController<List<CashflowEntry>>.broadcast();
    final settings = StreamController<Currency>.broadcast();
    addTearDown(cashflows.close);
    addTearDown(settings.close);
    const first = CashflowSummary(
      income: Money(minorUnits: 100000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 100000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    final queries = _Queries(
      _rubles(0),
      cashflowResult: first,
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 5),
          summary: first,
        ),
      ],
    );
    final cashflowRepo = _Cashflows(controller: cashflows);
    final vm = DashboardViewModel(
      queries: queries,
      goalRepository: _Goals(const []),
      assetRepository: _Assets(const []),
      transactionRepository: _Transactions(const []),
      cashflowRepository: cashflowRepo,
      settingsRepository: _Settings(controller: settings),
      displaySettings: _DisplaySettings(),
      currencyRepository: _Currencies(),
      rateRepository: _Rates(),
      categoryRepository: _Categories(),
      now: () => _today,
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: DashboardScreen(viewModel: vm),
      ),
    );
    expect(
      cashflowRepo.lastWatchFilter?.period,
      DateRange(start: LocalDate(2026, 1, 1), end: LocalDate(2026, 11, 19)),
    );
    cashflows.add(const []);
    await tester.pumpAndSettle();
    expect(find.text(vm.formatMoney(first.income)), findsWidgets);

    const second = CashflowSummary(
      income: Money(minorUnits: 200000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 200000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    queries.cashflowResult = second;
    cashflows.add(const []);
    await tester.pumpAndSettle();
    expect(find.text(vm.formatMoney(second.income)), findsWidgets);

    const third = CashflowSummary(
      income: Money(minorUnits: 300000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 300000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    queries.cashflowResult = third;
    settings.add(_rub);
    await tester.pumpAndSettle();
    expect(find.text(vm.formatMoney(third.income)), findsWidgets);
  });

  testWidgets(
    '23.1: разница за 3 месяца — фильтр, валюта, обновление и ошибка',
    (tester) async {
      final cashflows = StreamController<List<CashflowEntry>>.broadcast();
      final settings = StreamController<Currency>.broadcast();
      addTearDown(cashflows.close);
      addTearDown(settings.close);
      const first = CashflowSummary(
        income: Money(minorUnits: 500000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 300000, currencyCode: 'RUB'),
        net: Money(minorUnits: 200000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      );
      final queries = _Queries(
        _rubles(0),
        taxBase: _rubles(0),
        cashflowDifferenceResult: first,
      );
      final vm = DashboardViewModel(
        queries: queries,
        goalRepository: _Goals(const []),
        assetRepository: _Assets(const []),
        transactionRepository: _Transactions(const []),
        cashflowRepository: _Cashflows(controller: cashflows),
        settingsRepository: _Settings(controller: settings),
        displaySettings: _DisplaySettings(),
        currencyRepository: _Currencies(),
        rateRepository: _Rates(),
        categoryRepository: _Categories(),
        now: () => _today,
      );
      addTearDown(vm.dispose);
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: DashboardScreen(viewModel: vm),
        ),
      );
      cashflows.add(const []);
      await tester.pumpAndSettle();

      expect(
        queries.lastDifferenceFilter?.period?.start,
        LocalDate(2026, 9, 1),
      );
      expect(queries.lastDifferenceFilter?.period?.end, _today);
      expect(queries.lastDifferenceFilter?.kind, isNull);
      expect(vm.cashflowDifference.value?.income, first.income);
      expect(vm.cashflowDifference.value?.expense, first.expense);
      expect(vm.cashflowDifference.value?.net, first.net);
      expect(
        find.text(l10n.dashboardCashflowDifferencePositivePrefix),
        findsOneWidget,
      );
      expect(find.text(vm.formatMoney(first.net)), findsOneWidget);

      const second = CashflowSummary(
        income: Money(minorUnits: 900000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 200000, currencyCode: 'RUB'),
        net: Money(minorUnits: 700000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      );
      queries.cashflowDifferenceResult = second;
      cashflows.add(const []);
      await tester.pumpAndSettle();
      expect(vm.cashflowDifference.value?.net, second.net);
      expect(find.text(vm.formatMoney(second.net)), findsOneWidget);

      const usd = CashflowSummary(
        income: Money(minorUnits: 100000, currencyCode: 'USD'),
        expense: Money(minorUnits: 40000, currencyCode: 'USD'),
        net: Money(minorUnits: 60000, currencyCode: 'USD'),
        currencyCode: 'USD',
      );
      queries.cashflowDifferenceResult = usd;
      settings.add(_usd);
      await tester.pumpAndSettle();
      expect(vm.cashflowDifference.value?.currencyCode, 'USD');
      expect(vm.cashflowDifference.value?.net, usd.net);

      queries.cashflowDifferenceError = const DomainException(
        DomainErrorCode.rateUnavailable,
      );
      cashflows.add(const []);
      await tester.pumpAndSettle();
      expect(vm.cashflowDifferenceError.value, DomainErrorCode.rateUnavailable);
      expect(
        find.text(l10n.dashboardCashflowDifferenceRateUnavailable),
        findsOneWidget,
      );
    },
  );

  testWidgets('налог: без счетов блок скрыт', (tester) async {
    final queries = _Queries(_rubles(0), taxBase: _rubles(10000));
    await pump(tester, width: 427, queries: queries);

    expect(find.text(l10n.dashboardTaxTitle), findsNothing);
  });

  testWidgets('налог: 13% от суммы сверх лимита по ставке ЦБ', (tester) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(350000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(vm.formatMoney(_rubles(24700))), findsOneWidget);
    expect(find.text(l10n.dashboardTaxBaseLabel), findsOneWidget);
    // База показана дважды: в строке процентов и в использовании лимита.
    expect(find.text(vm.formatMoney(_rubles(350000))), findsNWidgets(2));
    expect(
      find.text(
        l10n.dashboardTaxKeyRateValue('16', vm.formatMoney(_rubles(160000))),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.dashboardTaxLimitUsedLabel), findsOneWidget);
    expect(find.text(l10n.dashboardTaxLimitUsedPercent(219)), findsOneWidget);
    expect(queries.lastTaxFilter?.period?.start, LocalDate(2026, 1, 1));
    expect(queries.lastTaxFilter?.period?.end, _today);
    expect(queries.lastTaxFilter?.categoryId, 1);
    expect(queries.lastTaxFilter?.kind, CashflowKind.income);
  });

  testWidgets('налог: ставка 0 — нулевой налог', (tester) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(10000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      taxRatePercent: 0,
    );

    expect(vm.taxRatePercent.value, 0);
    expect(
      vm.taxEstimate.value?.tax,
      const Money(minorUnits: 0, currencyCode: 'RUB'),
    );
  });

  testWidgets('налог: нет категории — блок скрыт (нулевая база)', (
    tester,
  ) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(10000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      depositInterestId: null,
    );

    // 22.10: при нулевой базе блок не показывает «0 ₽», а скрывается.
    expect(vm.taxEstimate.value, isNull);
    expect(find.text(l10n.dashboardTaxTitle), findsNothing);
    expect(queries.taxQueries, 0);
  });

  testWidgets('налог: нулевая база при активных счетах — блок скрыт', (
    tester,
  ) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(0));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(vm.taxEstimate.value, isNull);
    expect(find.text(l10n.dashboardTaxTitle), findsNothing);
    expect(find.text(l10n.dashboardTaxBaseLabel), findsNothing);
  });

  testWidgets('налог: смена ставки в Настройках пересчитывает Главную', (
    tester,
  ) async {
    final settings = _Settings(
      taxController: StreamController<int>.broadcast(),
    );
    addTearDown(settings.taxController!.close);
    final queries = _Queries(_rubles(3000), taxBase: _rubles(350000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      settings: settings,
    );
    expect(vm.taxEstimate.value?.tax, _rubles(24700));
    // На Главной ставка только отображается — поля ввода нет (23.4).
    expect(find.byType(shadcn.TextField), findsNothing);
    expect(find.text(l10n.dashboardTaxRateValue(13)), findsOneWidget);

    // Единственный редактор — Настройки (SettingsViewModel).
    final settingsVm = SettingsViewModel(
      repository: settings,
      display: _DisplaySettings(),
    );
    addTearDown(settingsVm.dispose);
    settingsVm.init();
    await tester.pump();
    await settingsVm.setTaxRatePercentRaw('20');
    await tester.pump();

    expect(vm.taxRatePercent.value, 20);
    expect(vm.taxEstimate.value?.tax, _rubles(38000));
    expect(find.text(vm.formatMoney(_rubles(38000))), findsOneWidget);
    expect(find.text(l10n.dashboardTaxRateValue(20)), findsOneWidget);
  });

  testWidgets('налог: нет ставки ЦБ — inline-состояние «нет ставки ЦБ»', (
    tester,
  ) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(350000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      keyRateRepository: _KeyRates(const []),
    );

    expect(vm.taxEstimate.value, isNull);
    expect(vm.taxError.value, DomainErrorCode.keyRateUnavailable);
    expect(find.text(l10n.dashboardTaxKeyRateUnavailable), findsOneWidget);
    expect(find.text(l10n.dashboardTaxKeyRateAction), findsOneWidget);
  });

  testWidgets('27.3: ручной ввод ставки пересчитывает налог на Главной', (
    tester,
  ) async {
    final repository = _MutableKeyRates();
    addTearDown(repository.controller.close);
    final queries = _Queries(_rubles(3000), taxBase: _rubles(350000));
    final vm = await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
      keyRateRepository: repository,
    );

    expect(vm.taxError.value, DomainErrorCode.keyRateUnavailable);
    expect(find.text(l10n.dashboardTaxKeyRateUnavailable), findsOneWidget);

    await repository.saveManual(_today, Decimal.fromInt(16));
    await tester.pump();
    await tester.pump();

    expect(vm.taxError.value, isNull);
    final estimate = vm.taxEstimate.value;
    expect(estimate, isNotNull);
    // Лимит 1 000 000 × 16% = 160 000 ₽; (350 000 − 160 000) × 13% = 24 700 ₽.
    expect(estimate!.tax, _rubles(24700));
    expect(find.text(l10n.dashboardTaxKeyRateUnavailable), findsNothing);
    expect(find.text(vm.formatMoney(estimate.tax)), findsOneWidget);
  });

  testWidgets('налог: ошибка курса — inline, блок не исчезает', (tester) async {
    final queries = _Queries(
      _rubles(3000),
      taxBase: _rubles(10000),
      taxError: const DomainException(DomainErrorCode.rateUnavailable),
    );
    await pump(
      tester,
      width: 427,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(l10n.dashboardTaxRateUnavailable), findsOneWidget);
  });

  testWidgets('налог: 320dp, 1.3, тёмная тема — без overflow', (tester) async {
    final queries = _Queries(_rubles(3000), taxBase: _rubles(12345678));
    await pump(
      tester,
      width: 320,
      dark: true,
      largeText: true,
      queries: queries,
      snapshots: [_snapshot(1, _rubles(3000))],
    );

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
  });
  testWidgets('24.15: подписи блоков Главной крупнее — роль titleLarge', (
    tester,
  ) async {
    await pump(
      tester,
      width: 1000,
      total: _rubles(100),
      snapshots: [_snapshot(1, _rubles(100), endDate: LocalDate(2026, 11, 18))],
    );

    for (final label in [
      l10n.dashboardOverview,
      l10n.dashboardCashflowTitle,
      l10n.dashboardInfoTitle,
      l10n.dashboardOverdueTitle,
      l10n.dashboardGoalsTitle,
      l10n.dashboardRecentTitle,
    ]) {
      final text = find.text(label).first;
      final widget = tester.widget<Text>(text);
      final expected = AppTheme.of(tester.element(text)).textTheme.titleLarge;
      expect(widget.style?.fontSize, expected.fontSize, reason: label);
    }
    final pageTitle = find.text(l10n.navDashboard).first;
    expect(
      tester.widget<Text>(pageTitle).style?.fontSize,
      AppTheme.of(tester.element(pageTitle)).textTheme.headlineMedium.fontSize,
    );
  });
}
