import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/ui/exchange_rate_history_view_model.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeHistoryRepository implements ExchangeRateRepository {
  _FakeHistoryRepository(this.rates);

  final List<ExchangeRate> rates;
  final List<({LocalDate? date, int? id})> calls = [];
  DomainException? error;

  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async {
    calls.add((date: beforeDate, id: beforeId));
    final failure = error;
    if (failure != null) throw failure;
    final sorted = [...rates]
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    final filtered = sorted.where((rate) {
      if (beforeDate == null || beforeId == null) return true;
      final cmp = rate.date.compareTo(beforeDate);
      return cmp < 0 || (cmp == 0 && rate.id < beforeId);
    }).toList();
    return filtered.take(limit).toList();
  }

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async => null;

  @override
  Future<ExchangeRate?> findLatestOnOrBefore(
    String currencyCode,
    LocalDate date,
  ) async => null;

  @override
  Future<ExchangeRate> fetchFromCbr(String currencyCode, LocalDate date) =>
      throw UnimplementedError();

  @override
  Future<ExchangeRate> saveManual(
    String currencyCode,
    LocalDate date,
    Decimal rateToRub,
  ) async {
    final error = this.error;
    if (error != null) throw error;
    final index = rates.indexWhere(
      (rate) => rate.currencyCode == currencyCode && rate.date == date,
    );
    final updated = ExchangeRate(
      id: rates[index].id,
      currencyCode: currencyCode,
      date: date,
      rateToRub: rateToRub,
      source: ExchangeRateSource.manual,
      fetchedAt: rates[index].fetchedAt,
    );
    rates[index] = updated;
    return updated;
  }
}

ExchangeRate _rate(int id, LocalDate date) => ExchangeRate(
  id: id,
  currencyCode: id.isEven ? 'EUR' : 'USD',
  date: date,
  rateToRub: Decimal.parse('90'),
  source: ExchangeRateSource.cbr,
  fetchedAt: DateTime.utc(2026, 1, 1),
);

List<ExchangeRate> _rates(int count) => [
  for (var i = 0; i < count; i++) _rate(count - i, LocalDate(2026, 11, 25 - i)),
];

void main() {
  test('init грузит первую страницу по 20 и ставит hasMore', () async {
    final repository = _FakeHistoryRepository(_rates(25));
    final vm = ExchangeRateHistoryViewModel(repository: repository);

    await vm.init();

    final state = vm.state.value as ViewData<List<ExchangeRate>>;
    expect(state.value, hasLength(20));
    expect(state.value.first.id, 25);
    expect(vm.hasMore.value, isTrue);
    expect(repository.calls, [(date: null, id: null)]);
  });

  test('loadMore догружает остаток и снимает hasMore', () async {
    final repository = _FakeHistoryRepository(_rates(25));
    final vm = ExchangeRateHistoryViewModel(repository: repository);
    await vm.init();

    await vm.loadMore();

    final state = vm.state.value as ViewData<List<ExchangeRate>>;
    expect(state.value, hasLength(25));
    expect(state.value.last.id, 1);
    expect(vm.hasMore.value, isFalse);
    expect(repository.calls.last.date, LocalDate(2026, 11, 6));
    expect(repository.calls.last.id, 6);

    // Дальше страниц нет — вызовы игнорируются без сети.
    await vm.loadMore();
    expect(repository.calls, hasLength(2));
    expect(vm.loadingMore.value, isFalse);
  });

  test('пустая история: ViewData пуст, hasMore ложен', () async {
    final vm = ExchangeRateHistoryViewModel(
      repository: _FakeHistoryRepository(const []),
    );

    await vm.init();

    final state = vm.state.value as ViewData<List<ExchangeRate>>;
    expect(state.value, isEmpty);
    expect(vm.hasMore.value, isFalse);
  });

  test('ошибка загрузки превращается в ViewError', () async {
    final repository = _FakeHistoryRepository(_rates(3))
      ..error = const DomainException(DomainErrorCode.storageFailure);
    final vm = ExchangeRateHistoryViewModel(repository: repository);

    await vm.init();

    expect(
      vm.state.value,
      isA<ViewError<List<ExchangeRate>>>().having(
        (error) => error.errorCode,
        'errorCode',
        DomainErrorCode.storageFailure,
      ),
    );
  });

  test('ошибка догрузки пробрасывается, выборка цела', () async {
    final repository = _FakeHistoryRepository(_rates(25));
    final vm = ExchangeRateHistoryViewModel(repository: repository);
    await vm.init();
    repository.error = const DomainException(DomainErrorCode.rateUnavailable);

    await expectLater(vm.loadMore(), throwsA(isA<DomainException>()));

    final state = vm.state.value as ViewData<List<ExchangeRate>>;
    expect(state.value, hasLength(20));
    expect(vm.hasMore.value, isTrue);
    expect(vm.loadingMore.value, isFalse);
  });

  test('editRate заменяет строку выборки на месте (22.53)', () async {
    final repository = _FakeHistoryRepository(_rates(3));
    final vm = ExchangeRateHistoryViewModel(repository: repository);
    await vm.init();
    final target = (vm.state.value as ViewData<List<ExchangeRate>>).value.first;

    await vm.editRate(target, Decimal.parse('91.5'));

    final state = vm.state.value as ViewData<List<ExchangeRate>>;
    expect(state.value, hasLength(3));
    expect(state.value.first.id, target.id);
    expect(state.value.first.rateToRub, Decimal.parse('91.5'));
    expect(state.value.first.source, ExchangeRateSource.manual);
  });

  test('dispose блокирует поздние ответы', () async {
    final repository = _FakeHistoryRepository(_rates(3));
    final vm = ExchangeRateHistoryViewModel(repository: repository);

    vm.dispose();
    await vm.init();

    expect(vm.state.value, isA<ViewLoading<List<ExchangeRate>>>());
    expect(repository.calls, isEmpty);
  });
}
