import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/settings/ui/key_rates_screen.dart';
import 'package:finanseapp/core/features/settings/ui/key_rates_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

final class _FakeKeyRates implements CbrKeyRateRepository {
  final StreamController<List<CbrKeyRate>> _controller =
      StreamController.broadcast(sync: true);
  final List<CbrKeyRate> rates = [];
  int _nextId = 1;
  int refreshCalls = 0;

  void seed(LocalDate date, int percent, {ExchangeRateSource? source}) {
    rates.add(
      CbrKeyRate(
        id: _nextId++,
        date: LocalDate(date.year, date.month, 1),
        ratePercent: Decimal.fromInt(percent),
        source: source ?? ExchangeRateSource.cbr,
        fetchedAt: DateTime.utc(2026, 1, 1),
      ),
    );
    _sort();
    _controller.add(List.of(rates));
  }

  void _sort() => rates.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  });

  @override
  Stream<List<CbrKeyRate>> watchAll() async* {
    yield List.of(rates);
    yield* _controller.stream;
  }

  @override
  Future<List<CbrKeyRate>> getAll() async => List.of(rates);

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async {
    final filtered = rates.where((rate) {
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
  }) async {
    refreshCalls++;
    return List.of(rates);
  }

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async {
    final monthStart = LocalDate(date.year, date.month, 1);
    final existing = rates.where((r) => r.date == monthStart).firstOrNull;
    final saved = CbrKeyRate(
      id: existing?.id ?? _nextId++,
      date: monthStart,
      ratePercent: ratePercent,
      source: ExchangeRateSource.manual,
      fetchedAt: DateTime.utc(2026, 1, 2),
    );
    rates
      ..removeWhere((r) => r.date == monthStart)
      ..add(saved);
    _sort();
    _controller.add(List.of(rates));
    return saved;
  }
}

KeyRatesViewModel _vm(_FakeKeyRates repository) => KeyRatesViewModel(
  repository: repository,
  refreshService: KeyRateRefreshService(repository: repository),
);

Future<void> _pump(WidgetTester tester, KeyRatesViewModel vm) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: KeyRatesScreen(viewModel: vm),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

String _monthRaw(int year, int month) =>
    DateFormat('LLLL yyyy', 'ru').format(DateTime.utc(year, month, 1));

String _month(int year, int month) {
  final formatted = _monthRaw(year, month);
  return formatted[0].toUpperCase() + formatted.substring(1);
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() => initializeDateFormatting('ru'));

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('показывает месячные ставки и источники', (tester) async {
    final repository = _FakeKeyRates()
      ..seed(LocalDate(2026, 1, 1), 16)
      ..seed(LocalDate(2026, 2, 15), 15, source: ExchangeRateSource.manual);
    final vm = _vm(repository);
    await _pump(tester, vm);

    expect(find.text(_month(2026, 1)), findsOneWidget);
    expect(find.text(_month(2026, 2)), findsOneWidget);
    expect(find.text('16%'), findsOneWidget);
    expect(find.text('15%'), findsOneWidget);
    expect(find.text(l10n.keyRatesSourceManual), findsOneWidget);
    expect(find.text(l10n.ratesHistorySourceCbr), findsOneWidget);
    // 29.7: крошки ведут через «Валюты», а не через Настройки.
    expect(find.text(l10n.currenciesTitle), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('пустой список показывает подсказку и кнопку добавления', (
    tester,
  ) async {
    final repository = _FakeKeyRates();
    final vm = _vm(repository);
    await _pump(tester, vm);

    expect(find.text(l10n.keyRatesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.keyRatesAdd), findsOneWidget);
    expect(repository.refreshCalls, 1);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('пагинация: по 10 строк и догрузка «Загрузить ещё»', (
    tester,
  ) async {
    final repository = _FakeKeyRates();
    // 15 месяцев: 2026-12 .. 2025-01.
    for (var i = 0; i < 15; i++) {
      final total = 2026 * 12 + 11 - i;
      repository.seed(LocalDate(total ~/ 12, total % 12 + 1, 1), 10 + i);
    }
    final vm = _vm(repository);
    await _pump(tester, vm);

    // Первая страница — 10 элементов (2026-12 .. 2026-03).
    expect(find.text(_month(2026, 12)), findsOneWidget);
    expect(find.text(_month(2026, 3)), findsOneWidget);
    expect(find.text(_month(2026, 2)), findsNothing);
    expect(find.text(l10n.keyRatesLoadMore), findsOneWidget);

    await tester.tap(find.text(l10n.keyRatesLoadMore));
    await tester.pumpAndSettle();
    expect(find.text(l10n.keyRatesLoadMore), findsNothing);
    expect(find.text(_month(2026, 2)), findsOneWidget);
    await tester.scrollUntilVisible(find.text(_month(2025, 10)), 300);
    expect(find.text(_month(2025, 10)), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('при наличии ставки за текущий месяц сеть не дёргается', (
    tester,
  ) async {
    final now = LocalDate.fromDateTime(DateTime.now());
    final repository = _FakeKeyRates()
      ..seed(LocalDate(now.year, 1, 1), 16)
      ..seed(LocalDate(now.year, now.month, 1), 16);
    final vm = _vm(repository);
    await _pump(tester, vm);

    expect(repository.refreshCalls, 0);
    expect(find.text(_month(now.year, 1)), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('29.9: фоновое изменение ставок обновляет открытый список', (
    tester,
  ) async {
    final repository = _FakeKeyRates()..seed(LocalDate(2026, 1, 1), 16);
    final vm = _vm(repository);
    await _pump(tester, vm);
    expect(find.text(_month(2026, 1)), findsOneWidget);
    expect(find.text(_month(2026, 2)), findsNothing);

    // Новая строка приходит из БД (например, после фоновой предзагрузки).
    repository.seed(LocalDate(2026, 2, 1), 15);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(_month(2026, 2)), findsOneWidget);
    expect(find.text(_month(2026, 1)), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('ручное редактирование ставки сохраняет и обновляет список', (
    tester,
  ) async {
    final repository = _FakeKeyRates()..seed(LocalDate(2026, 1, 1), 16);
    final vm = _vm(repository);
    await _pump(tester, vm);

    await tester.tap(find.text(_month(2026, 1)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text(l10n.keyRatesEditTitle(_monthRaw(2026, 1))),
      findsOneWidget,
    );
    expect(find.text('16'), findsOneWidget);

    await tester.enterText(find.byType(shadcn.TextField).last, '15,5');
    await tester.pump();
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump(const Duration(milliseconds: 300));

    final saved = repository.rates.single;
    expect(saved.ratePercent, Decimal.parse('15.5'));
    expect(saved.source, ExchangeRateSource.manual);
    expect(find.text('15,5%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('добавление ставки: валидация и сохранение на месяц', (
    tester,
  ) async {
    final repository = _FakeKeyRates();
    final vm = _vm(repository);
    await _pump(tester, vm);

    await tester.tap(find.text(l10n.keyRatesAdd));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.keyRatesAddTitle), findsOneWidget);

    await tester.enterText(find.byType(shadcn.TextField).last, 'abc');
    await tester.pump();
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump();
    expect(find.text(l10n.keyRatesRateInvalid), findsOneWidget);
    expect(repository.rates, isEmpty);

    await tester.enterText(find.byType(shadcn.TextField).last, '16');
    await tester.pump();
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.rates, hasLength(1));
    expect(repository.rates.single.ratePercent, Decimal.fromInt(16));
    final today = LocalDate.fromDateTime(DateTime.now());
    expect(repository.rates.single.date, LocalDate(today.year, today.month, 1));
    expect(find.text(_month(today.year, today.month)), findsOneWidget);
    expect(find.text('16%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
