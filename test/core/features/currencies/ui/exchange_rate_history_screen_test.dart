import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/ui/exchange_rate_history_screen.dart';
import 'package:finanseapp/core/features/currencies/ui/exchange_rate_history_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

final class _FakeHistoryRepository implements ExchangeRateRepository {
  _FakeHistoryRepository(this.rates);

  final List<ExchangeRate> rates;

  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async {
    final filtered = rates.where((rate) {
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

  DomainException? saveError;

  @override
  Future<ExchangeRate> saveManual(
    String currencyCode,
    LocalDate date,
    Decimal rateToRub,
  ) async {
    final error = saveError;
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

/// 25 курсов: даты и id убывают вместе (25.11 → 01.11), первая запись —
/// ручная, остальные — ЦБ.
List<ExchangeRate> _rates(int count) => [
  for (var i = 0; i < count; i++)
    ExchangeRate(
      id: count - i,
      currencyCode: 'USD',
      date: LocalDate(2026, 11, 25 - i),
      rateToRub: Decimal.parse('${90 + i}'),
      source: i == 0 ? ExchangeRateSource.manual : ExchangeRateSource.cbr,
      fetchedAt: DateTime.utc(2026, 1, 1),
    ),
];

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: child,
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('страница истории: объяснение, источники, догрузка (22.27)', (
    tester,
  ) async {
    final vm = ExchangeRateHistoryViewModel(
      repository: _FakeHistoryRepository(_rates(25)),
    );
    await _pump(tester, ExchangeRateHistoryScreen(viewModel: vm));

    expect(find.text(l10n.ratesHistoryTitle), findsWidgets);
    expect(find.text(l10n.ratesHistoryExplanation), findsOneWidget);
    expect(find.text('USD · 90 ₽'), findsOneWidget);
    // Первая запись — ручная, остальные — ЦБ.
    expect(find.textContaining(l10n.ratesHistorySourceManual), findsWidgets);
    expect(find.textContaining(l10n.ratesHistorySourceCbr), findsWidgets);
    expect(find.text(l10n.ratesHistoryLoadMore), findsOneWidget);

    await tester.tap(find.text(l10n.ratesHistoryLoadMore));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ratesHistoryLoadMore), findsNothing);
    await tester.scrollUntilVisible(find.text('USD · 114 ₽'), 250);
    expect(find.text('USD · 114 ₽'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('дробный курс: разделитель локали, семантика совпадает (22.34)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final rates = [
      ExchangeRate(
        id: 1,
        currencyCode: 'USD',
        date: LocalDate(2026, 11, 25),
        rateToRub: Decimal.parse('90.1234'),
        source: ExchangeRateSource.cbr,
        fetchedAt: DateTime.utc(2026, 1, 1),
      ),
    ];
    final vm = ExchangeRateHistoryViewModel(
      repository: _FakeHistoryRepository(rates),
    );
    await _pump(tester, ExchangeRateHistoryScreen(viewModel: vm));

    expect(find.text('USD · 90,1234 ₽'), findsOneWidget);
    // Метка строки включает тултип кнопки редактирования (22.53).
    expect(
      find.bySemanticsLabel(
        'USD · 90,1234 ₽, 25.11.2026 · ${l10n.ratesHistorySourceCbr}\n'
        '${l10n.ratesHistoryEdit}',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('пустая история: empty-state без кнопки догрузки (22.27)', (
    tester,
  ) async {
    final vm = ExchangeRateHistoryViewModel(
      repository: _FakeHistoryRepository(const []),
    );
    await _pump(tester, ExchangeRateHistoryScreen(viewModel: vm));

    expect(find.text(l10n.ratesHistoryEmptyTitle), findsOneWidget);
    expect(find.text(l10n.ratesHistoryEmptyMessage), findsOneWidget);
    expect(find.text(l10n.ratesHistoryLoadMore), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'редактирование курса: диалог предзаполнен, строка обновляется (22.53)',
    (tester) async {
      final rates = _rates(2).toList();
      final vm = ExchangeRateHistoryViewModel(
        repository: _FakeHistoryRepository(rates),
      );
      await _pump(tester, ExchangeRateHistoryScreen(viewModel: vm));

      await tester.tap(find.byIcon(shadcn.LucideIcons.pencil).first);
      await tester.pump(const Duration(milliseconds: 300));

      // Поле предзаполнено текущим курсом первой строки (90).
      final field = tester.widget<shadcn.TextField>(
        find.byType(shadcn.TextField),
      );
      expect(field.controller?.text, '90');

      await tester.enterText(find.byType(shadcn.TextField), '91,5');
      await tester.pump();
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('USD · 91,5 ₽'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'редактирование курса: используемый операциями — ошибка, не молча (22.53)',
    (tester) async {
      final rates = _rates(1).toList();
      final repo = _FakeHistoryRepository(rates)
        ..saveError = const DomainException(
          DomainErrorCode.conflict,
          fieldErrors: {'rate': 'validationRateImmutable'},
        );
      final vm = ExchangeRateHistoryViewModel(repository: repo);
      await _pump(tester, ExchangeRateHistoryScreen(viewModel: vm));

      await tester.tap(find.byIcon(shadcn.LucideIcons.pencil).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(shadcn.TextField), '91,5');
      await tester.pump();
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(l10n.ratesHistoryEditImmutable), findsOneWidget);
      expect(find.text('USD · 90 ₽'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('24.16: кнопка «Загрузить ещё» выше плавающего бара', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = ExchangeRateHistoryViewModel(
      repository: _FakeHistoryRepository(_rates(25)),
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: AppScaffold(
          bottomNavigationBar: AppNavigationBar(
            destinations: const [
              AppNavigationDestination(
                label: 'Ещё',
                icon: shadcn.LucideIcons.ellipsis,
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
          body: ExchangeRateHistoryScreen(viewModel: vm),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final loadMore = tester.getRect(
      find.widgetWithText(AppButton, l10n.ratesHistoryLoadMore),
    );
    final bar = tester.getRect(find.byType(AppNavigationBar));
    expect(loadMore.bottom, lessThanOrEqualTo(bar.top));
    expect(tester.takeException(), isNull);
  });
}
