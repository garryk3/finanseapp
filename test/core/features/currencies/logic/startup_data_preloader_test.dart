import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/startup_data_preloader.dart';
import 'package:flutter_test/flutter_test.dart';

const _usd = Currency(
  code: 'USD',
  name: 'Доллар США',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

final class _FakeCurrencies implements CurrencyRepository {
  @override
  Future<List<Currency>> getEnabled() async => const [_usd];

  @override
  Stream<List<Currency>> watchAll() => const Stream.empty();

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

final class _FakeRates implements ExchangeRateRepository {
  _FakeRates({this.gate, this.error});

  final Completer<void>? gate;
  final Object? error;
  final List<String> calls = [];

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async => null;

  @override
  Future<ExchangeRate?> findLatestOnOrBefore(
    String currencyCode,
    LocalDate date,
  ) async => null;

  @override
  Future<ExchangeRate> fetchFromCbr(String currencyCode, LocalDate date) async {
    calls.add('rates:$currencyCode');
    final g = gate;
    if (g != null) await g.future;
    final failure = error;
    if (failure != null) throw failure;
    return ExchangeRate(
      id: 1,
      currencyCode: currencyCode,
      date: date,
      rateToRub: Decimal.fromInt(90),
      source: ExchangeRateSource.cbr,
      fetchedAt: DateTime.utc(2026, 11, 19),
    );
  }

  @override
  Future<ExchangeRate> saveManual(
    String currencyCode,
    LocalDate date,
    Decimal rateToRub,
  ) => throw UnimplementedError();

  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];
}

final class _FakeKeyRates implements CbrKeyRateRepository {
  _FakeKeyRates({this.gate, this.error});

  final Completer<void>? gate;
  final Object? error;
  final List<String> calls = [];

  @override
  Stream<List<CbrKeyRate>> watchAll() => const Stream.empty();

  @override
  Future<List<CbrKeyRate>> getAll() async => const [];

  @override
  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date) async => null;

  @override
  Future<bool> hasRateInMonth(LocalDate date) async => false;

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

  @override
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async {
    calls.add('key');
    final g = gate;
    if (g != null) await g.future;
    final failure = error;
    if (failure != null) throw failure;
    return [
      CbrKeyRate(
        id: 1,
        date: LocalDate(2026, 11, 1),
        ratePercent: Decimal.fromInt(16),
        source: ExchangeRateSource.cbr,
        fetchedAt: DateTime.utc(2026, 11, 19),
      ),
    ];
  }

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) =>
      throw UnimplementedError();
}

StartupDataPreloader _preloader({
  required _FakeCurrencies currencies,
  required _FakeRates rates,
  required _FakeKeyRates keyRates,
}) {
  final today = LocalDate(2026, 11, 19);
  return StartupDataPreloader(
    rateRefreshService: RateRefreshService(
      currencyRepository: currencies,
      rateRepository: rates,
      today: () => today,
    ),
    keyRateRefreshService: KeyRateRefreshService(
      repository: keyRates,
      today: () => today,
    ),
  );
}

void main() {
  test('запускает курсы и ключевую ставку параллельно', () async {
    final ratesGate = Completer<void>();
    final keyGate = Completer<void>();
    final rates = _FakeRates(gate: ratesGate);
    final keyRates = _FakeKeyRates(gate: keyGate);
    final preloader = _preloader(
      currencies: _FakeCurrencies(),
      rates: rates,
      keyRates: keyRates,
    );

    final future = preloader.start();
    await Future<void>.delayed(Duration.zero);

    // Оба сервиса дошли до сети, пока ни один запрос ещё не завершён.
    expect(rates.calls, ['rates:USD']);
    expect(keyRates.calls, ['key']);

    ratesGate.complete();
    keyGate.complete();
    await future;
  });

  test('одновременные вызовы start делят один in-flight запуск', () async {
    final ratesGate = Completer<void>();
    final keyGate = Completer<void>();
    final rates = _FakeRates(gate: ratesGate);
    final keyRates = _FakeKeyRates(gate: keyGate);
    final preloader = _preloader(
      currencies: _FakeCurrencies(),
      rates: rates,
      keyRates: keyRates,
    );

    final first = preloader.start();
    final second = preloader.start();
    expect(identical(first, second), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(rates.calls, hasLength(1));
    expect(keyRates.calls, hasLength(1));

    ratesGate.complete();
    keyGate.complete();
    await Future.wait([first, second]);
  });

  test('повторный start в тот же день не дублирует сеть', () async {
    final rates = _FakeRates();
    final keyRates = _FakeKeyRates();
    final preloader = _preloader(
      currencies: _FakeCurrencies(),
      rates: rates,
      keyRates: keyRates,
    );

    await preloader.start();
    await preloader.start();

    expect(rates.calls, ['rates:USD']);
    expect(keyRates.calls, ['key']);
  });

  test('ошибки сети/источника не роняют предзагрузку', () async {
    final rates = _FakeRates(error: Exception('offline'));
    final keyRates = _FakeKeyRates(
      error: const DomainException(DomainErrorCode.networkUnavailable),
    );
    final preloader = _preloader(
      currencies: _FakeCurrencies(),
      rates: rates,
      keyRates: keyRates,
    );

    await expectLater(preloader.start(), completes);
    expect(rates.calls, ['rates:USD']);
    expect(keyRates.calls, ['key']);
  });
}
