import 'package:flutter/widgets.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/analytics/domain/cashflow_period_point.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_cashflow_chart.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/uikit/app_chart_frame.dart';
import 'package:finanseapp/uikit/app_chart_legend.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

String _format(Money money) => '${money.minorUnits ~/ 100} ₽';

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  CashflowSummary summaryFor(int income, int expense) => CashflowSummary(
    income: _rubles(income),
    expense: _rubles(expense),
    net: _rubles(income - expense),
    currencyCode: 'RUB',
  );

  CashflowPeriodPoint point(int month, int income, int expense) =>
      CashflowPeriodPoint(
        periodStart: LocalDate(2026, month, 1),
        summary: summaryFor(income, expense),
      );

  Future<void> pumpWidget(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: AppScaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('24.12: год свёрнут в помесячные бары января–текущего месяца, '
      'пустые месяцы — нулевые, подписи — месяцы, график на 100% ширины', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final points = [
      for (var month = 1; month <= 11; month++)
        month == 2 ? point(month, 0, 0) : point(month, month * 100, month * 50),
    ];

    await pumpWidget(
      tester,
      DashboardCashflow(
        summary: summaryFor(6600, 3300),
        points: points,
        baseCurrency: _rub,
        periodLabel: '01.01.2026 – 19.11.2026',
        l10n: l10n,
        formatMoney: _format,
        onOpenAnalytics: () {},
        onOpenDetails: () {},
        onAddExpense: () {},
        padded: false,
      ),
    );

    final chart = tester.widget<AppCashflowChart>(
      find.byType(AppCashflowChart),
    );
    expect(chart.groups, hasLength(11));
    expect(chart.groups.first.label, l10n.monthShortJanuary);
    expect(chart.groups[1].label, l10n.monthShortFebruary);
    expect(chart.groups[2].label, l10n.monthShortMarch);
    expect(chart.groups.last.label, l10n.monthShortNovember);
    expect(chart.groups.first.income, 100);
    expect(chart.groups.first.expense, 50);
    expect(chart.groups.first.incomeText, '100 ₽');
    expect(chart.groups.first.expenseText, '50 ₽');
    expect(chart.groups[1].income, 0);
    expect(chart.groups[1].expense, 0);
    expect(chart.groups[1].incomeText, '0 ₽');
    expect(chart.groups[2].income, 300);
    expect(find.text(l10n.dashboardCashflowDynamics), findsOneWidget);
    expect(find.text('01.01.2026 – 19.11.2026'), findsOneWidget);

    final contentWidth = tester.getSize(find.byType(DashboardCashflow)).width;
    final frame = find.byType(AppChartFrame);
    expect(tester.getSize(frame).width, closeTo(contentWidth, 0.1));
    expect(
      tester.getSize(find.byType(AppCashflowChart)).width,
      closeTo(contentWidth - AppSpacing.sm * 2 - 2, 0.1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('24.12: пропущенный месяц заполняется нулевой группой', (
    tester,
  ) async {
    await pumpWidget(
      tester,
      DashboardCashflow(
        summary: summaryFor(400, 0),
        points: [point(1, 100, 50), point(3, 300, 0)],
        baseCurrency: _rub,
        periodLabel: '01.01.2026 – 31.03.2026',
        l10n: l10n,
        formatMoney: _format,
        onOpenAnalytics: () {},
        onOpenDetails: () {},
        onAddExpense: () {},
      ),
    );

    final chart = tester.widget<AppCashflowChart>(
      find.byType(AppCashflowChart),
    );
    expect(chart.groups.map((group) => group.label), [
      l10n.monthShortJanuary,
      l10n.monthShortFebruary,
      l10n.monthShortMarch,
    ]);
    expect(chart.groups[1].income, 0);
    expect(chart.groups[2].income, 300);
  });

  testWidgets('24.12: пустой год — сообщение и CTA без графика', (
    tester,
  ) async {
    var added = false;
    await pumpWidget(
      tester,
      DashboardCashflow(
        summary: summaryFor(0, 0),
        points: const [],
        baseCurrency: _rub,
        periodLabel: '01.01.2026 – 23.12.2026',
        l10n: l10n,
        formatMoney: _format,
        onOpenAnalytics: () {},
        onOpenDetails: () {},
        onAddExpense: () => added = true,
      ),
    );

    expect(find.text(l10n.dashboardCashflowEmpty), findsOneWidget);
    expect(find.byType(AppCashflowChart), findsNothing);
    await tester.tap(find.text(l10n.dashboardAddExpense));
    expect(added, isTrue);
  });
  testWidgets('24.17: у графика есть легенда и ссылка «Детализация»', (
    tester,
  ) async {
    var details = 0;
    await pumpWidget(
      tester,
      DashboardCashflow(
        summary: summaryFor(200, 100),
        points: [point(1, 200, 100)],
        baseCurrency: _rub,
        periodLabel: '01.01.2026 – 31.01.2026',
        l10n: l10n,
        formatMoney: _format,
        onOpenAnalytics: () {},
        onOpenDetails: () => details++,
        onAddExpense: () {},
      ),
    );

    expect(find.byType(AppChartLegend), findsOneWidget);
    expect(find.text(l10n.cashflowIncome), findsWidgets);
    expect(find.text(l10n.cashflowExpense), findsWidgets);
    await tester.tap(find.text(l10n.analyticsDetailsTitle));
    expect(details, 1);
  });
}
