import 'dart:async';

import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup.dart';
import 'package:finanseapp/core/features/assets/domain/subgroup_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:signals/signals.dart';

/// Журнал операций по активам: фильтры и реактивный поток (6.3).
class TransactionsViewModel {
  TransactionsViewModel({
    required this.repository,
    required this.assetRepository,
    required this.today,
    this.subgroupRepository,
  });

  final AssetTransactionRepository repository;
  final AssetRepository assetRepository;
  final LocalDate today;

  /// Цвета банков/брокеров для иконок операций; null — без окрашивания.
  final SubgroupRepository? subgroupRepository;

  static const pageSize = 200;

  final Signal<ViewState<List<AssetTransaction>>> state = signal(
    const ViewLoading(),
  );
  final Signal<String> query = signal('');
  final Signal<AssetTransactionKind?> kind = signal(null);

  /// Фильтр по активам (22.21/22.22): пустой набор — все активы; один
  /// актив ставится ссылкой со страницы актива, несколько — мультиселектом.
  final Signal<Set<int>> assetIds = signal(const {});

  /// Все активы для мультиселекта (22.22), включая архивные.
  final Signal<List<Asset>> assets = signal(const []);

  /// Период из поля выбора дат (22.43); null — всё время.
  final Signal<DateRange?> periodRange = signal(null);

  /// Первая операция в БД — начало пресета «Всё время» (22.43).
  final Signal<LocalDate?> earliestDate = signal(null);

  /// Эффективный отображаемый интервал поля периода (22.43).
  DateRange get effectiveRange {
    final range = periodRange.value;
    if (range != null) return range;
    final start = earliestDate.value ?? today;
    return DateRange(
      start: start.compareTo(today) > 0 ? today : start,
      end: today,
    );
  }

  final Signal<bool> hasMore = signal(false);
  final Signal<bool> loadingMore = signal(false);

  StreamSubscription<List<AssetTransaction>>? _subscription;
  StreamSubscription<List<AssetSnapshot>>? _assetSubscription;
  StreamSubscription<List<Subgroup>>? _bankSubscription;
  StreamSubscription<List<Subgroup>>? _brokerSubscription;
  final Map<int, String?> _bankColors = {};
  final Map<int, String?> _brokerColors = {};
  bool _disposed = false;
  int _limit = pageSize;

  void init() {
    _limit = pageSize;
    hasMore.value = false;
    loadingMore.value = false;
    state.value = const ViewLoading();
    _assetSubscription?.cancel();
    _assetSubscription = assetRepository.watchAll(includeArchived: true).listen(
      (snapshots) {
        assets.value = [for (final snapshot in snapshots) snapshot.asset];
      },
      onError: (Object _) {},
    );
    _subscribeSubgroups();
    _subscribe();
    _loadEarliest();
  }

  void _subscribeSubgroups() {
    _bankSubscription?.cancel();
    _brokerSubscription?.cancel();
    final repository = subgroupRepository;
    if (repository == null) return;
    void apply(Map<int, String?> target, List<Subgroup> list) {
      target
        ..clear()
        ..addEntries(list.map((s) => MapEntry(s.id, s.colorKey)));
      _emitTransactions();
    }

    _bankSubscription = repository
        .watchByKind(SubgroupKind.bank)
        .listen((list) => apply(_bankColors, list), onError: (Object _) {});
    _brokerSubscription = repository
        .watchByKind(SubgroupKind.broker)
        .listen((list) => apply(_brokerColors, list), onError: (Object _) {});
  }

  void _emitTransactions() {
    if (_disposed) return;
    final current = state.value;
    if (current is ViewData<List<AssetTransaction>>) {
      state.value = ViewData(List.of(current.value));
    }
  }

  Future<void> _loadEarliest() async {
    try {
      final Object source = repository;
      LocalDate? earliest;
      if (source is AssetTransactionEarliestSource) {
        // Один запрос ORDER BY occurred_on ASC LIMIT 1 (22.80), без скана
        // всего журнала на каждом открытии экрана.
        earliest = await source.earliestOccurredOn();
      } else {
        final transactions = await repository
            .watch(const TransactionFilter())
            .first;
        if (transactions.isEmpty) return;
        earliest = transactions.first.occurredOn;
        for (final transaction in transactions) {
          if (transaction.occurredOn.compareTo(earliest!) < 0) {
            earliest = transaction.occurredOn;
          }
        }
      }
      if (_disposed || earliest == null) return;
      earliestDate.value = earliest;
    } on Exception {
      // Нет ранней даты — пресет «Всё время» начинается с сегодня.
    }
  }

  /// Обновление после возврата: без мигания skeleton и без новых asset-watch.
  void reload() => _subscribe();

  void _subscribe() {
    _subscription?.cancel();
    _subscription = repository
        .watch(
          TransactionFilter(
            period: periodRange.value,
            kind: kind.value,
            assetIds: assetIds.value.isEmpty ? null : assetIds.value.toList(),
            query: query.value,
            limit: _limit + 1,
          ),
        )
        .listen(
          (transactions) {
            if (_disposed) return;
            hasMore.value = transactions.length > _limit;
            loadingMore.value = false;
            state.value = ViewData(transactions.take(_limit).toList());
          },
          onError: (Object _) {
            if (_disposed) return;
            loadingMore.value = false;
            state.value = const ViewError(DomainErrorCode.storageFailure);
          },
        );
  }

  void setQuery(String value) {
    query.value = value;
    _limit = pageSize;
    hasMore.value = false;
    _subscribe();
  }

  void setKind(AssetTransactionKind? value) {
    kind.value = value;
    _limit = pageSize;
    hasMore.value = false;
    _subscribe();
  }

  /// Фильтр по активам; пустой набор — все активы. Ставится роутером до
  /// init() (без подписки) и с экрана журнала (с переподпиской).
  void setAssetIds(Set<int> value) {
    assetIds.value = Set<int>.unmodifiable(value);
    _limit = pageSize;
    hasMore.value = false;
    if (_subscription != null) _subscribe();
  }

  /// Диапазон из поля периода (22.43); «всё время» — как отсутствие
  /// фильтра, чтобы сброс и счётчик активных фильтров были честными.
  void setRange(DateRange range) {
    periodRange.value = earliestDate.value != null && range == _allRange
        ? null
        : range;
    _limit = pageSize;
    hasMore.value = false;
    _subscribe();
  }

  /// Пресет «Всё время» независимо от загрузки earliest (22.80).
  void setAllTime() {
    periodRange.value = null;
    _limit = pageSize;
    hasMore.value = false;
    _subscribe();
  }

  DateRange get _allRange {
    final start = earliestDate.value ?? today;
    return DateRange(
      start: start.compareTo(today) > 0 ? today : start,
      end: today,
    );
  }

  void loadMore() {
    if (!hasMore.value || loadingMore.value) return;
    loadingMore.value = true;
    _limit += pageSize;
    _subscribe();
  }

  /// Число активных фильтров (включая вид операций — с 24.6 он селект в
  /// блоке фильтров) — для счётчика на кнопке «Показать все фильтры».
  int get additionalFiltersCount =>
      (kind.value != null ? 1 : 0) +
      (query.value.trim().isNotEmpty ? 1 : 0) +
      (periodRange.value != null ? 1 : 0) +
      (assetIds.value.isNotEmpty ? 1 : 0);

  bool get filtersActive => additionalFiltersCount > 0;

  void resetFilters() {
    query.value = '';
    kind.value = null;
    periodRange.value = null;
    assetIds.value = const {};
    _limit = pageSize;
    hasMore.value = false;
    _subscribe();
  }

  /// Актив читается из сигнала [assets] (22.23): приватная карта не
  /// уведомляла UI — журнал операций успевал отрисоваться до прихода
  /// активов, и строки навсегда оставались с «—». Сигнал перестраивает
  /// экран, когда активы пришли.
  Asset? assetOf(AssetTransaction transaction) {
    for (final asset in assets.value) {
      if (asset.id == transaction.assetId) return asset;
    }
    return null;
  }

  /// colorKey банка/брокера актива операции; null — цвет не задан.
  String? assetColorKey(AssetTransaction transaction) =>
      assetColorKeyFor(assetOf(transaction));

  /// colorKey банка/брокера актива; null — цвет не задан.
  String? assetColorKeyFor(Asset? asset) => switch (asset) {
    AccountAsset(:final bankId) => _bankColors[bankId],
    InvestmentAsset(:final brokerId) => _brokerColors[brokerId],
    _ => null,
  };

  String assetName(AssetTransaction transaction) =>
      assetOf(transaction)?.name ?? '—';

  String formatAmount(AssetTransaction transaction) {
    return const MoneyFormatter().format(
      transaction.amount,
      Currency(
        code: transaction.amount.currencyCode,
        name: transaction.amount.currencyCode,
        fractionDigits: 2,
        isPreset: true,
        isEnabled: true,
      ),
    );
  }

  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _assetSubscription?.cancel();
    _bankSubscription?.cancel();
    _brokerSubscription?.cancel();
  }
}
