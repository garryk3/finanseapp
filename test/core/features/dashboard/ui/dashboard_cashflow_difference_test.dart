import 'package:flutter/widgets.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow_difference.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_section.dart';

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

String _formatMoney(Money value) => '${value.minorUnits} ₽';

CashflowSummary _summary({required int income, required int expense}) {
  final incomeMoney = _rubles(income);
  final expenseMoney = _rubles(expense);
  return CashflowSummary(
    income: incomeMoney,
    expense: expenseMoney,
    net: Money(
      minorUnits: incomeMoney.minorUnits - expenseMoney.minorUnits,
      currencyCode: 'RUB',
    ),
    currencyCode: 'RUB',
  );
}

Widget _app(
  AppLocalizations l10n, {
  CashflowSummary? summary,
  DomainErrorCode? error,
  bool hidden = false,
  double width = 320,
  double textScale = 1.3,
  VoidCallback? onEnterRate,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: shadcn.ThemeMode.light,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: AppMoneyVisibility(
      hidden: hidden,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: DashboardCashflowDifference(
            summary: summary,
            error: error,
            l10n: l10n,
            formatMoney: _formatMoney,
            onEnterRate: onEnterRate ?? () {},
          ),
        ),
      ),
    ),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('положительная разница: иконка успеха и превышение доходов', (
    tester,
  ) async {
    final summary = _summary(income: 5000, expense: 3000);
    await tester.pumpWidget(_app(l10n, summary: summary));
    await tester.pump();

    expect(find.text(l10n.dashboardCashflowDifferenceTitle), findsOneWidget);
    expect(
      find.text(l10n.dashboardCashflowDifferencePositivePrefix),
      findsOneWidget,
    );
    expect(find.text(_formatMoney(_rubles(2000))), findsOneWidget);
    expect(find.byIcon(shadcn.LucideIcons.circleCheck), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'отрицательная разница: предупреждение без совета увеличить доходы (24.11)',
    (tester) async {
      final summary = _summary(income: 1000, expense: 3500);
      await tester.pumpWidget(_app(l10n, summary: summary));
      await tester.pump();

      expect(
        find.text(l10n.dashboardCashflowDifferenceNegativePrefix),
        findsOneWidget,
      );
      expect(find.text(_formatMoney(_rubles(2500))), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.triangleAlert), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('нулевая разница: нейтральная подпись без суммы', (tester) async {
    final summary = _summary(income: 2000, expense: 2000);
    await tester.pumpWidget(_app(l10n, summary: summary));
    await tester.pump();

    expect(find.text(l10n.dashboardCashflowDifferenceZero), findsOneWidget);
    expect(find.byType(AppMoneyText), findsNothing);
    expect(
      find.text(l10n.dashboardCashflowDifferencePositivePrefix),
      findsNothing,
    );
    expect(
      find.text(l10n.dashboardCashflowDifferenceNegativePrefix),
      findsNothing,
    );
  });

  testWidgets('ошибка курса: inline-сообщение и кнопка ввода курса', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        l10n,
        error: DomainErrorCode.rateUnavailable,
        onEnterRate: () => taps++,
      ),
    );
    await tester.pump();

    expect(
      find.text(l10n.dashboardCashflowDifferenceRateUnavailable),
      findsOneWidget,
    );
    expect(find.text(l10n.analyticsEnterRate), findsOneWidget);
    await tester.tap(find.text(l10n.analyticsEnterRate));
    expect(taps, 1);
  });

  testWidgets('ошибка хранилища: inline-сообщение без кнопки курса', (
    tester,
  ) async {
    await tester.pumpWidget(_app(l10n, error: DomainErrorCode.storageFailure));
    await tester.pump();

    expect(
      find.text(l10n.dashboardCashflowDifferenceUnavailable),
      findsOneWidget,
    );
    expect(find.text(l10n.analyticsEnterRate), findsNothing);
  });

  testWidgets(
    '23.1: скрытые суммы не меняют высоту и не попадают в семантику',
    (tester) async {
      final handle = tester.ensureSemantics();
      final summary = _summary(income: 5000, expense: 3000);
      await tester.pumpWidget(_app(l10n, summary: summary, width: 360));
      await tester.pump();
      final visible = tester.getSize(find.byType(DashboardCashflowDifference));
      expect(
        find.bySemanticsLabel(_formatMoney(_rubles(2000))),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _app(l10n, summary: summary, hidden: true, width: 360),
      );
      await tester.pump();
      final hidden = tester.getSize(find.byType(DashboardCashflowDifference));
      expect(hidden.width, closeTo(visible.width, 0.5));
      expect(hidden.height, closeTo(visible.height, 0.5));
      expect(find.text(_formatMoney(_rubles(2000))), findsNothing);
      expect(find.text(AppAmountBlur.hiddenDots), findsOneWidget);
      expect(find.bySemanticsLabel(_formatMoney(_rubles(2000))), findsNothing);
      expect(
        find.text(l10n.dashboardCashflowDifferencePositivePrefix),
        findsOneWidget,
      );
      handle.dispose();
    },
  );

  testWidgets('23.1: 360x640/1.3 с длинной суммой — без overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final summary = _summary(income: 123456789, expense: 1000000);
    await tester.pumpWidget(_app(l10n, summary: summary, width: 360));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.text(l10n.dashboardCashflowDifferencePositivePrefix),
      findsOneWidget,
    );
  });

  testWidgets('24.13: embedded — без AppSection/AppCard, заголовок и контент', (
    tester,
  ) async {
    final summary = _summary(income: 5000, expense: 3000);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 320,
          child: DashboardCashflowDifference(
            summary: summary,
            error: null,
            l10n: l10n,
            formatMoney: _formatMoney,
            onEnterRate: () {},
            embedded: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.dashboardCashflowDifferenceTitle), findsOneWidget);
    expect(
      find.text(l10n.dashboardCashflowDifferencePositivePrefix),
      findsOneWidget,
    );
    expect(find.byType(AppSection), findsNothing);
    expect(find.byType(AppCard), findsNothing);
  });
}
