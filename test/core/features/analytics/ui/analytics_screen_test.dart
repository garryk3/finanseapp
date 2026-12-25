import 'package:flutter/widgets.dart';

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/analytics/domain/analytics_queries.dart';
import 'package:finanseapp/core/features/analytics/domain/cashflow_period_point.dart';
import 'package:finanseapp/core/features/analytics/domain/net_worth_summary.dart';
import 'package:finanseapp/core/features/analytics/logic/analytics_periods.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_screen.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_view_model.dart';
import 'package:finanseapp/core/features/analytics/ui/cashflow_chart_section.dart';
import 'package:finanseapp/core/features/analytics/ui/category_totals_section.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_filter.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:go_router/go_router.dart';

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

final class _Queries implements AnalyticsQueries {
  _Queries({
    LocalDate? earliest,
    this.hasEarliest = true,
    this.earliestForKind,
    this.error,
    this.earliestGate,
    this.netWorthPoints = const [],
    this.cashflowResult = const CashflowSummary(
      income: Money(minorUnits: 0, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 0, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    ),
    this.filteredCashflowResult,
    this.hasCashflow = false,
    this.cashflowPoints = const [],
    this.categoryTotals = const [],
  }) : earliest = earliest ?? LocalDate(2024, 3, 5);

  final LocalDate earliest;
  final bool hasEarliest;
  final LocalDate? earliestForKind;
  final Object? error;
  final Completer<LocalDate?>? earliestGate;
  final List<NetWorthPoint> netWorthPoints;
  final CashflowSummary cashflowResult;
  final CashflowSummary? filteredCashflowResult;
  final bool hasCashflow;
  final List<CashflowPeriodPoint> cashflowPoints;
  final List<CategoryTotal> categoryTotals;
  CashflowFilter? lastCashflowFilter;
  CashflowFilter? lastDetailFilter;
  int summaryCalls = 0;
  AssetKind? lastKind;

  /// Удерживает следующую cashflow-загрузку в полёте (22.57).
  Completer<void>? cashflowGate;

  @override
  Future<LocalDate?> earliestActivityDate({AssetKind? assetKind}) async {
    final gate = earliestGate;
    if (gate != null) return gate.future;
    if (assetKind == null) return hasEarliest ? earliest : null;
    return earliestForKind;
  }

  @override
  Future<bool> hasAnyCashflow() async => hasCashflow;

  @override
  Future<List<NetWorthPoint>> netWorthSeries({
    required DateRange period,
    AssetKind? assetKind,
    int? assetId,
  }) async {
    lastKind = assetKind;
    final failure = error;
    if (failure != null) throw failure;
    return netWorthPoints;
  }

  @override
  Future<NetWorthSummary> netWorth(LocalDate onDate) =>
      throw UnimplementedError();

  @override
  Future<CashflowSummary> cashflow(CashflowFilter filter) async {
    await cashflowGate?.future;
    lastCashflowFilter = filter;
    summaryCalls++;
    final isSummary = filter.kind == null && filter.categoryId == null;
    return isSummary
        ? cashflowResult
        : filteredCashflowResult ?? cashflowResult;
  }

  @override
  Future<List<CategoryTotal>> cashflowByCategory(CashflowFilter filter) async {
    lastDetailFilter = filter;
    return categoryTotals;
  }

  @override
  Future<List<CashflowPeriodPoint>> cashflowSeries(
    CashflowFilter filter,
  ) async {
    lastDetailFilter = filter;
    return cashflowPoints;
  }
}

final class _Categories implements CategoryRepository {
  _Categories([this.items = const []]);

  final List<CashflowCategory> items;

  @override
  Stream<List<CashflowCategory>> watchByKind(
    CashflowKind kind, {
    bool includeArchived = false,
  }) => Stream.value([
    for (final item in items)
      if (item.kind == kind && (includeArchived || item.archivedAt == null))
        item,
  ]);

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
  @override
  Future<int?> findActiveIdByName(String name, CashflowKind kind) async => null;

  @override
  Future<int?> findActiveDepositInterestCategoryId() async => null;
}

final class _Settings implements SettingsRepository {
  @override
  Stream<Currency> watchBaseCurrency() => Stream.value(_rub);

  @override
  Future<Currency> getBaseCurrency() async => _rub;

  @override
  Future<void> setBaseCurrency(String code) async {}
  @override
  Future<int> getTaxRatePercent() async => defaultTaxRatePercent;

  @override
  Stream<int> watchTaxRatePercent() => Stream.value(defaultTaxRatePercent);

  @override
  Future<void> setTaxRatePercent(int percent) async {}
}

final class _Currencies implements CurrencyRepository {
  @override
  Stream<List<Currency>> watchAll() => Stream.value(const [_rub]);

  @override
  Future<List<Currency>> getEnabled() async => const [_rub];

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

final class _Rates implements ExchangeRateRepository {
  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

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
  ) async => ExchangeRate(
    id: 1,
    currencyCode: currencyCode,
    date: date,
    rateToRub: rateToRub,
    source: ExchangeRateSource.manual,
    fetchedAt: DateTime.utc(2026, 11, 19),
  );
}

AnalyticsViewModel _viewModel(
  _Queries queries, {
  List<CashflowCategory> categories = const [],
}) => AnalyticsViewModel(
  queries: queries,
  settingsRepository: _Settings(),
  currencyRepository: _Currencies(),
  rateRepository: _Rates(),
  categoryRepository: _Categories(categories),
  now: () => LocalDate(2026, 11, 19),
);

Future<void> _pump(
  WidgetTester tester,
  AnalyticsViewModel viewModel, {
  double width = 1000,
  double height = 1800,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: AnalyticsScreen(viewModel: viewModel),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpRouter(WidgetTester tester, GoRouter router) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Finder _totalsText(String label) => find.descendant(
  of: find.byType(CategoryTotalsSection),
  matching: find.text(label),
);

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('фильтры видны во время загрузки, skeleton только в контенте', (
    tester,
  ) async {
    final gate = Completer<LocalDate?>();
    final vm = _viewModel(_Queries(earliestGate: gate));
    await _pump(tester, vm);

    // Поле периода видимо уже во время загрузки (22.37).
    expect(find.text('01.11.2026–19.11.2026'), findsOneWidget);
    expect(find.text(l10n.analyticsKindAll), findsOneWidget);

    gate.complete(null);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(l10n.analyticsNoAssetsTitle), findsOneWidget);
  });

  testWidgets('23.9: табы видов активов выше поля периода', (tester) async {
    await _pump(tester, _viewModel(_Queries()), width: 360);

    final tabs = find.byType(AppSegmentedControl<AssetKind?>);
    final period = find.byType(AppPeriodField);
    expect(tabs, findsOneWidget);
    expect(period, findsOneWidget);
    expect(tester.getTopLeft(tabs).dy, lessThan(tester.getTopLeft(period).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'переключение таба на полёте reload не показывает скелетон и не прыгает (22.57)',
    (tester) async {
      final incomeCategory = CashflowCategory(
        id: 1,
        kind: CashflowKind.income,
        name: 'Зарплата',
        isPreset: false,
      );
      final queries = _Queries(
        netWorthPoints: [
          NetWorthPoint(
            date: LocalDate(2026, 11, 1),
            value: const Money(minorUnits: 100000, currencyCode: 'RUB'),
          ),
        ],
        cashflowResult: const CashflowSummary(
          income: Money(minorUnits: 100000, currencyCode: 'RUB'),
          expense: Money(minorUnits: 0, currencyCode: 'RUB'),
          net: Money(minorUnits: 100000, currencyCode: 'RUB'),
          currencyCode: 'RUB',
        ),
        cashflowPoints: [
          CashflowPeriodPoint(
            periodStart: LocalDate(2026, 11, 1),
            summary: const CashflowSummary(
              income: Money(minorUnits: 100000, currencyCode: 'RUB'),
              expense: Money(minorUnits: 0, currencyCode: 'RUB'),
              net: Money(minorUnits: 100000, currencyCode: 'RUB'),
              currencyCode: 'RUB',
            ),
          ),
        ],
        categoryTotals: const [
          CategoryTotal(
            categoryId: 1,
            total: Money(minorUnits: 100000, currencyCode: 'RUB'),
          ),
        ],
      );
      await _pump(tester, _viewModel(queries, categories: [incomeCategory]));

      final incomeSegment = find.descendant(
        of: find.byType(AppSegmentedControl<CashflowKind?>),
        matching: find.text(l10n.analyticsCashflowIncome),
      );
      expect(incomeSegment, findsOneWidget);

      // Пользователь подскроллил к табам.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(incomeSegment);

      // Переключение запускает reload — удерживаем его в полёте.
      final gate = Completer<void>();
      queries.cashflowGate = gate;
      await tester.tap(incomeSegment);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Прежний контент на месте: скелетона нет, табы не прыгнули.
      expect(find.byType(AppSkeleton), findsNothing);
      expect(tester.getTopLeft(incomeSegment).dy, closeTo(before.dy, 1));

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(l10n.analyticsCategoryFilterLabel), findsOneWidget);
    },
  );

  testWidgets('фильтры Аналитики компактной высоты 40dp (23.5)', (
    tester,
  ) async {
    final queries = _Queries();
    await _pump(tester, _viewModel(queries), width: 360);

    final periodField = find.descendant(
      of: find.byType(AppPeriodField),
      matching: find.byType(shadcn.Clickable),
    );
    expect(
      tester.getRect(periodField).height,
      closeTo(AppSpacing.controlHeight, 0.5),
    );
    final kindControl = find.byType(AppSegmentedControl<AssetKind?>);
    expect(
      tester.getRect(kindControl).height,
      closeTo(AppSpacing.controlHeight, 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ошибка курса: фильтры и ручной ввод доступны', (tester) async {
    final queries = _Queries(
      error: const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'currencyCode': 'USD', 'date': '2026-11-01'},
      ),
    );
    await _pump(tester, _viewModel(queries));

    expect(find.text(l10n.analyticsRateErrorTitle), findsOneWidget);
    expect(find.text(l10n.analyticsEnterRate), findsOneWidget);

    // Фильтр периода доступен и в состоянии ошибки: поле → пресет «Год».
    await tester.tap(find.text('01.11.2026–19.11.2026'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text(l10n.analyticsPeriodYear));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(l10n.analyticsRateErrorTitle), findsOneWidget);
  });

  testWidgets('без активов — CTA в активы', (tester) async {
    await _pump(tester, _viewModel(_Queries(hasEarliest: false)));

    expect(find.text(l10n.analyticsNoAssetsTitle), findsOneWidget);
    expect(find.text(l10n.navAssets), findsOneWidget);
  });

  testWidgets('пустой kind даёт reset, сброс возвращает все активы', (
    tester,
  ) async {
    final queries = _Queries(earliestForKind: null);
    await _pump(tester, _viewModel(queries));

    await tester.tap(find.text(l10n.assetKindProperty));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(l10n.analyticsEmptyTitle), findsOneWidget);
    // В шапке фильтров кнопки сброса нет (22.49): единственная —
    // действие пустого состояния.
    expect(find.text(l10n.assetsResetFilters), findsOneWidget);
    expect(queries.lastKind, AssetKind.property);

    await tester.tap(find.text(l10n.assetsResetFilters));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(queries.lastKind, isNull);
  });

  testWidgets('итоги следуют фильтру денежного потока и идут под графиком', (
    tester,
  ) async {
    final incomeCategory = CashflowCategory(
      id: 1,
      kind: CashflowKind.income,
      name: 'Зарплата',
      isPreset: false,
    );
    final expenseCategory = CashflowCategory(
      id: 2,
      kind: CashflowKind.expense,
      name: 'Продукты',
      isPreset: false,
    );
    final queries = _Queries(
      netWorthPoints: [
        NetWorthPoint(
          date: LocalDate(2026, 11, 1),
          value: const Money(minorUnits: 100000, currencyCode: 'RUB'),
        ),
        NetWorthPoint(
          date: LocalDate(2026, 11, 5),
          value: const Money(minorUnits: 150000, currencyCode: 'RUB'),
        ),
      ],
      cashflowResult: const CashflowSummary(
        income: Money(minorUnits: 100000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 40000, currencyCode: 'RUB'),
        net: Money(minorUnits: 60000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      ),
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 1),
          summary: const CashflowSummary(
            income: Money(minorUnits: 100000, currencyCode: 'RUB'),
            expense: Money(minorUnits: 40000, currencyCode: 'RUB'),
            net: Money(minorUnits: 60000, currencyCode: 'RUB'),
            currencyCode: 'RUB',
          ),
        ),
      ],
      categoryTotals: const [
        CategoryTotal(
          categoryId: 1,
          total: Money(minorUnits: 100000, currencyCode: 'RUB'),
        ),
        CategoryTotal(
          categoryId: 2,
          total: Money(minorUnits: 40000, currencyCode: 'RUB'),
        ),
      ],
    );

    final vm = _viewModel(
      queries,
      categories: [incomeCategory, expenseCategory],
    );
    await _pump(tester, vm, height: 2600);

    // Вид денежного потока — сегмент-селект (22.36).
    Finder cashflowKindSegment(String label) => find.descendant(
      of: find.byType(AppSegmentedControl<CashflowKind?>),
      matching: find.text(label),
    );
    final filterIncome = cashflowKindSegment(l10n.analyticsCashflowIncome);
    final filterExpense = cashflowKindSegment(l10n.analyticsCashflowExpense);
    final filterAll = cashflowKindSegment(l10n.analyticsCashflowKindAll);

    // У итогов нет собственного переключателя (26.4).
    expect(find.byType(AppSegmentedControl<CashflowKind>), findsNothing);
    expect(find.text(l10n.analyticsCategoriesTitle), findsOneWidget);
    // «Все операции» — обе группы с подписями.
    expect(_totalsText('Зарплата (100%)'), findsOneWidget);
    expect(_totalsText('Продукты (100%)'), findsOneWidget);
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text('Продукты (100%)'), findsOneWidget);
    // В центре кольцевых диаграмм — тип группы (29.5).
    expect(_totalsText(l10n.analyticsCashflowIncome), findsOneWidget);
    expect(_totalsText(l10n.analyticsCashflowExpense), findsOneWidget);
    // Порядок: график денежного потока → итоги → «Детализация» внизу.
    final chart = tester.getRect(find.byType(CashflowChartSection));
    final totals = tester.getRect(find.byType(CategoryTotalsSection));
    final details = tester.getRect(find.text(l10n.analyticsDetailsTitle));
    expect(totals.top, greaterThanOrEqualTo(chart.bottom));
    expect(details.top, greaterThanOrEqualTo(totals.bottom));

    await tester.tap(filterIncome);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(queries.lastDetailFilter?.kind, CashflowKind.income);
    expect(queries.lastCashflowFilter?.kind, isNull);
    expect(vm.cashflowSummary.value?.income.minorUnits, 100000);
    expect(vm.cashflowSummary.value?.expense.minorUnits, 40000);
    expect(find.text(l10n.analyticsCategoryFilterLabel), findsOneWidget);
    // Сегмент вида денежного потока выше селекта категории (23.9).
    expect(
      tester.getTopLeft(find.byType(AppSegmentedControl<CashflowKind?>)).dy,
      lessThan(
        tester.getTopLeft(find.text(l10n.analyticsCategoryFilterLabel)).dy,
      ),
    );
    expect(_totalsText('Зарплата (100%)'), findsOneWidget);
    expect(_totalsText('Продукты (100%)'), findsNothing);
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text('Продукты (100%)'), findsNothing);
    expect(_totalsText(l10n.analyticsCashflowIncome), findsOneWidget);
    expect(_totalsText(l10n.analyticsCashflowExpense), findsNothing);

    await tester.tap(filterExpense);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(queries.lastDetailFilter?.kind, CashflowKind.expense);
    expect(queries.lastCashflowFilter?.categoryId, isNull);
    expect(vm.cashflowSummary.value?.income.minorUnits, 100000);
    expect(vm.cashflowSummary.value?.expense.minorUnits, 40000);
    expect(_totalsText('Продукты (100%)'), findsOneWidget);
    expect(_totalsText('Зарплата (100%)'), findsNothing);
    expect(find.text('Продукты (100%)'), findsOneWidget);
    expect(find.text('Зарплата (100%)'), findsNothing);

    await tester.tap(filterAll);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(queries.lastDetailFilter?.kind, isNull);
    expect(find.text(l10n.analyticsCategoryFilterLabel), findsNothing);
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text('Продукты (100%)'), findsOneWidget);
  });

  testWidgets('перед тайлом «Детализация» есть отступ от легенды (22.75)', (
    tester,
  ) async {
    final queries = _Queries(
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 1),
          summary: const CashflowSummary(
            income: Money(minorUnits: 100000, currencyCode: 'RUB'),
            expense: Money(minorUnits: 0, currencyCode: 'RUB'),
            net: Money(minorUnits: 100000, currencyCode: 'RUB'),
            currencyCode: 'RUB',
          ),
        ),
      ],
      cashflowResult: const CashflowSummary(
        income: Money(minorUnits: 100000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 0, currencyCode: 'RUB'),
        net: Money(minorUnits: 100000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      ),
    );
    await _pump(tester, _viewModel(queries));

    // Легенда графика не должна прилипать к hover-фону тайла.
    final section = tester.getRect(find.byType(CashflowChartSection));
    final title = tester.getRect(find.text(l10n.analyticsDetailsTitle));
    expect(title.top - section.bottom, greaterThanOrEqualTo(AppSpacing.lg));
  });

  testWidgets('нет активов, но есть cashflow — показывается cashflow', (
    tester,
  ) async {
    final incomeCategory = CashflowCategory(
      id: 1,
      kind: CashflowKind.income,
      name: 'Зарплата',
      isPreset: false,
    );
    final queries = _Queries(
      hasEarliest: false,
      hasCashflow: true,
      cashflowResult: const CashflowSummary(
        income: Money(minorUnits: 100000, currencyCode: 'RUB'),
        expense: Money(minorUnits: 0, currencyCode: 'RUB'),
        net: Money(minorUnits: 100000, currencyCode: 'RUB'),
        currencyCode: 'RUB',
      ),
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 1),
          summary: const CashflowSummary(
            income: Money(minorUnits: 100000, currencyCode: 'RUB'),
            expense: Money(minorUnits: 0, currencyCode: 'RUB'),
            net: Money(minorUnits: 100000, currencyCode: 'RUB'),
            currencyCode: 'RUB',
          ),
        ),
      ],
    );

    await _pump(tester, _viewModel(queries, categories: [incomeCategory]));

    expect(find.text(l10n.analyticsCashflowTitle), findsOneWidget);
    expect(find.text(l10n.analyticsNoAssetsTitle), findsNothing);
  });

  testWidgets('нет активов + фильтр без совпадений: фильтры остаются', (
    tester,
  ) async {
    const income = CashflowSummary(
      income: Money(minorUnits: 100000, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 100000, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    const zero = CashflowSummary(
      income: Money(minorUnits: 0, currencyCode: 'RUB'),
      expense: Money(minorUnits: 0, currencyCode: 'RUB'),
      net: Money(minorUnits: 0, currencyCode: 'RUB'),
      currencyCode: 'RUB',
    );
    final queries = _Queries(
      hasEarliest: false,
      hasCashflow: true,
      cashflowResult: income,
      filteredCashflowResult: zero,
    );

    await _pump(tester, _viewModel(queries));

    expect(find.text(l10n.analyticsNoAssetsTitle), findsNothing);
    expect(find.text(l10n.analyticsCashflowIncome), findsOneWidget);

    await tester.tap(find.text(l10n.analyticsCashflowIncome));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(l10n.analyticsNoAssetsTitle), findsNothing);
    expect(find.text(l10n.analyticsCashflowIncome), findsOneWidget);
  });

  testWidgets('ссылка детализации пушит роут с текущими фильтрами', (
    tester,
  ) async {
    final queries = _Queries(
      hasEarliest: false,
      hasCashflow: true,
      cashflowPoints: [
        CashflowPeriodPoint(
          periodStart: LocalDate(2026, 11, 1),
          summary: const CashflowSummary(
            income: Money(minorUnits: 100000, currencyCode: 'RUB'),
            expense: Money(minorUnits: 0, currencyCode: 'RUB'),
            net: Money(minorUnits: 100000, currencyCode: 'RUB'),
            currencyCode: 'RUB',
          ),
        ),
      ],
    );
    final viewModel = _viewModel(queries)
      ..setInitialPeriod(AnalyticsPeriod.year);
    Uri? pushed;
    final router = GoRouter(
      initialLocation: AppRoutes.analytics,
      routes: [
        GoRoute(
          path: AppRoutes.analytics,
          builder: (context, state) => AnalyticsScreen(viewModel: viewModel),
        ),
        GoRoute(
          path: AppRoutes.analyticsDetails,
          builder: (context, state) {
            pushed = state.uri;
            return const SizedBox.shrink();
          },
        ),
      ],
    );

    await _pumpRouter(tester, router);
    await tester.tap(find.text(l10n.analyticsCashflowIncome));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text(l10n.analyticsDetailsTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(pushed?.path, AppRoutes.analyticsDetails);
    expect(pushed?.queryParameters['period'], 'year');
    expect(pushed?.queryParameters['kind'], 'income');
    expect(pushed?.queryParameters.containsKey('categoryId'), isFalse);
  });
}
