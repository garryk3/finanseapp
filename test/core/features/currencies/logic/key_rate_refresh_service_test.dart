import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyRateRepository implements CbrKeyRateRepository {
  _FakeKeyRateRepository({
    this.hasCurrentMonth = false,
    List<CbrKeyRate>? rates,
  }) : rates =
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

  bool hasCurrentMonth;
  List<CbrKeyRate> rates;
  final List<LocalDate> requestsFrom = [];
  final List<LocalDate> requestsTo = [];
  Object? error;

  @override
  Stream<List<CbrKeyRate>> watchAll() => const Stream.empty();

  @override
  Future<List<CbrKeyRate>> getAll() async => rates;

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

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
  Future<bool> hasRateInMonth(LocalDate date) async => hasCurrentMonth;

  @override
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async {
    requestsFrom.add(from);
    requestsTo.add(to);
    final failure = error;
    if (failure != null) throw failure;
    return [
      CbrKeyRate(
        id: 1,
        date: LocalDate(2026, 1, 1),
        ratePercent: Decimal.fromInt(16),
        source: ExchangeRateSource.cbr,
        fetchedAt: DateTime.utc(2026, 1, 1),
      ),
    ];
  }

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async =>
      throw UnimplementedError();
}

void main() {
  final today = LocalDate(2026, 11, 19);

  test('при наличии ставки за текущий месяц в сеть не ходит', () async {
    final repository = _FakeKeyRateRepository(hasCurrentMonth: true);
    final service = KeyRateRefreshService(
      repository: repository,
      today: () => today,
    );

    final report = await service.refreshIfNeeded();

    expect(report.skipped, isTrue);
    expect(report.refreshed, 0);
    expect(repository.requestsFrom, isEmpty);
  });

  test(
    'без ставки за текущий месяц загружает с декабря прошлого года',
    () async {
      final repository = _FakeKeyRateRepository(hasCurrentMonth: false);
      final service = KeyRateRefreshService(
        repository: repository,
        today: () => today,
      );

      final report = await service.refreshIfNeeded();

      expect(report.skipped, isFalse);
      expect(report.refreshed, 1);
      expect(repository.requestsFrom, [LocalDate(2025, 1, 1)]);
      expect(repository.requestsTo, [today]);
    },
  );

  test('ставка текущего месяца без покрытия года — всё равно грузит', () async {
    final repository = _FakeKeyRateRepository(
      hasCurrentMonth: true,
      rates: const [],
    );
    final service = KeyRateRefreshService(
      repository: repository,
      today: () => today,
    );

    final report = await service.refreshIfNeeded();

    expect(report.skipped, isFalse);
    expect(repository.requestsFrom, [LocalDate(2025, 1, 1)]);
  });

  test(
    'ручная ставка текущего года — данных достаточно, сеть не нужна',
    () async {
      final repository = _FakeKeyRateRepository(
        hasCurrentMonth: true,
        rates: [
          CbrKeyRate(
            id: 1,
            date: today,
            ratePercent: Decimal.fromInt(14),
            source: ExchangeRateSource.manual,
            fetchedAt: DateTime.utc(2026, 11, 19),
          ),
        ],
      );
      final service = KeyRateRefreshService(
        repository: repository,
        today: () => today,
      );

      final report = await service.refreshIfNeeded();

      expect(report.skipped, isTrue);
      expect(repository.requestsFrom, isEmpty);
    },
  );

  test('повторный вызов в тот же день не ходит в сеть без force', () async {
    final repository = _FakeKeyRateRepository(hasCurrentMonth: false);
    final service = KeyRateRefreshService(
      repository: repository,
      today: () => today,
    );
    await service.refreshIfNeeded();
    repository.hasCurrentMonth = true;
    final second = await service.refreshIfNeeded();
    expect(second.skipped, isTrue);
    final forced = await service.refreshIfNeeded(force: true);
    expect(forced.skipped, isFalse);
    expect(repository.requestsFrom, hasLength(2));
  });

  test('ошибка загрузки возвращается в отчёте, не бросается', () async {
    final repository = _FakeKeyRateRepository(hasCurrentMonth: false)
      ..error = const DomainException(DomainErrorCode.networkUnavailable);
    final service = KeyRateRefreshService(
      repository: repository,
      today: () => today,
    );

    final report = await service.refreshIfNeeded();

    expect(report.hasError, isTrue);
    expect(report.error?.code, DomainErrorCode.networkUnavailable);
  });

  test(
    'после сетевой ошибки повтор в тот же день снова пробует сеть',
    () async {
      final repository = _FakeKeyRateRepository(hasCurrentMonth: false)
        ..error = const DomainException(DomainErrorCode.networkUnavailable);
      final service = KeyRateRefreshService(
        repository: repository,
        today: () => today,
      );

      final first = await service.refreshIfNeeded();
      expect(first.hasError, isTrue);

      repository.error = null;
      final second = await service.refreshIfNeeded();
      expect(second.hasError, isFalse);
      expect(second.refreshed, 1);
      expect(repository.requestsFrom, hasLength(2));
    },
  );
}
