import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/features/dashboard/logic/tax_estimate.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_tax_estimate.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_section.dart';

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

String _formatMoney(Money value) => '${value.minorUnits} ₽';

Widget _app(
  AppLocalizations l10n, {
  TaxEstimate? estimate,
  DomainErrorCode? error,
  int ratePercent = 13,
  double textScale = 1.3,
  double width = 320,
  bool hidden = false,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: shadcn.ThemeMode.light,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: AppMoneyVisibility(
      hidden: hidden,
      child: SizedBox(
        width: width,
        child: DashboardTaxEstimate(
          estimate: estimate,
          ratePercent: ratePercent,
          error: error,
          l10n: l10n,
          formatMoney: _formatMoney,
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

  testWidgets('показывает налог и сумму процентов за год', (tester) async {
    final estimate = TaxEstimate.calculate(
      base: _rubles(400000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(_app(l10n, estimate: estimate));
    await tester.pump();

    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(_formatMoney(estimate.tax)), findsOneWidget);
    expect(find.text(l10n.dashboardTaxBaseLabel), findsOneWidget);
    // Сумма процентов видна и в базовой строке, и в строке использования лимита.
    expect(find.text(_formatMoney(estimate.base)), findsNWidgets(2));
    expect(find.text(l10n.dashboardTaxLimitUsedLabel), findsOneWidget);
    expect(find.text(l10n.dashboardTaxLimitUsedPercent(250)), findsOneWidget);
    // 400 000 ₽ > лимита 160 000 ₽ — строка использования выделена ошибкой.
    final scheme = AppTheme.of(
      tester.element(find.byType(DashboardTaxEstimate)),
    ).colorScheme;
    final usedLabel = tester.widget<Text>(
      find.text(l10n.dashboardTaxLimitUsedLabel),
    );
    expect(usedLabel.style?.color, scheme.error);
    // Ставка read-only на Главной (23.4): поля ввода нет, показана подпись.
    expect(find.byType(shadcn.TextField), findsNothing);
    expect(find.text(l10n.dashboardTaxRateValue(13)), findsOneWidget);
    expect(
      find.text(
        l10n.dashboardTaxKeyRateValue(
          '16',
          _formatMoney(estimate.nonTaxableLimit),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('до лимита: показывает процент использования без ошибки', (
    tester,
  ) async {
    final estimate = TaxEstimate.calculate(
      base: _rubles(100000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(_app(l10n, estimate: estimate));
    await tester.pump();

    expect(find.text(l10n.dashboardTaxLimitUsedLabel), findsOneWidget);
    expect(find.text(l10n.dashboardTaxLimitUsedPercent(63)), findsOneWidget);
    final scheme = AppTheme.of(
      tester.element(find.byType(DashboardTaxEstimate)),
    ).colorScheme;
    final usedLabel = tester.widget<Text>(
      find.text(l10n.dashboardTaxLimitUsedLabel),
    );
    expect(usedLabel.style?.color, isNot(scheme.error));
  });

  testWidgets('ставка только отображается и меняется при обновлении', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        l10n,
        estimate: TaxEstimate.calculate(
          base: _rubles(400000),
          ratePercent: 20,
          maxKeyRatePercent: Decimal.fromInt(16),
        ),
        ratePercent: 20,
      ),
    );
    await tester.pump();

    expect(find.byType(shadcn.TextField), findsNothing);
    expect(find.text(l10n.dashboardTaxRateValue(20)), findsOneWidget);
  });

  testWidgets('23.8: скрытие сумм не меняет высоту блока налога', (
    tester,
  ) async {
    final estimate = TaxEstimate.calculate(
      base: _rubles(400000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(_app(l10n, estimate: estimate));
    await tester.pump();
    final visible = tester.getSize(find.byType(DashboardTaxEstimate));

    await tester.pumpWidget(_app(l10n, estimate: estimate, hidden: true));
    await tester.pump();
    final hidden = tester.getSize(find.byType(DashboardTaxEstimate));
    expect(hidden.width, closeTo(visible.width, 0.5));
    expect(hidden.height, closeTo(visible.height, 0.5));
    expect(find.text(_formatMoney(estimate.tax)), findsNothing);
    expect(find.text(_formatMoney(estimate.base)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('инфо-диалог показывает формулу расчёта', (tester) async {
    await tester.pumpWidget(
      _app(
        l10n,
        estimate: TaxEstimate.calculate(
          base: _rubles(400000),
          ratePercent: 13,
          maxKeyRatePercent: Decimal.fromInt(16),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(shadcn.LucideIcons.info));
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardTaxInfoTitle), findsOneWidget);
    expect(find.text(l10n.dashboardTaxInfoBody), findsOneWidget);
  });

  testWidgets('29.9: скрытый доход не раскрывается в инфо-диалоге', (
    tester,
  ) async {
    final estimate = TaxEstimate.calculate(
      base: _rubles(400000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(_app(l10n, estimate: estimate, hidden: true));
    await tester.pump();
    expect(find.text(_formatMoney(estimate.base)), findsNothing);

    await tester.tap(find.byIcon(shadcn.LucideIcons.info));
    await tester.pumpAndSettle();

    expect(find.text(l10n.dashboardTaxInfoTitle), findsOneWidget);
    // Строка использования есть и в карточке под диалогом, и в самом диалоге;
    // сумма в обоих местах замаскирована.
    expect(find.text(l10n.dashboardTaxLimitUsedLabel), findsNWidgets(2));
    expect(find.text(l10n.dashboardTaxLimitUsedPercent(250)), findsNWidgets(2));
    expect(find.text(_formatMoney(estimate.base)), findsNothing);
  });

  testWidgets('неустранимая ошибка курса — inline-состояние', (tester) async {
    await tester.pumpWidget(_app(l10n, error: DomainErrorCode.rateUnavailable));
    await tester.pump();

    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(l10n.dashboardTaxRateUnavailable), findsOneWidget);
  });

  testWidgets('320dp / 2.0 — без overflow', (tester) async {
    await tester.pumpWidget(
      _app(
        l10n,
        estimate: TaxEstimate.calculate(
          base: _rubles(12345678),
          ratePercent: 13,
          maxKeyRatePercent: Decimal.fromInt(16),
        ),
        textScale: 2.0,
        width: 320,
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
  });

  testWidgets('длинная сумма: две строки и полная сумма в семантике (22.33)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final estimate = TaxEstimate.calculate(
      base: _rubles(123456789),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(
      _app(l10n, estimate: estimate, textScale: 1.3, width: 320),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final moneyText = tester.widget<AppMoneyText>(find.byType(AppMoneyText));
    expect(moneyText.maxLines, 2);
    expect(
      find.bySemanticsLabel(
        '${l10n.dashboardTaxTitle}: ${_formatMoney(estimate.tax)}',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('24.13: embedded — без AppSection/AppCard, заголовок и налог', (
    tester,
  ) async {
    final estimate = TaxEstimate.calculate(
      base: _rubles(400000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 320,
          child: DashboardTaxEstimate(
            estimate: estimate,
            ratePercent: 13,
            error: null,
            l10n: l10n,
            formatMoney: _formatMoney,
            embedded: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(_formatMoney(estimate.tax)), findsOneWidget);
    expect(find.byType(AppSection), findsNothing);
    expect(find.byType(AppCard), findsNothing);
  });

  testWidgets('нет ставки ЦБ — отдельное inline-состояние', (tester) async {
    await tester.pumpWidget(
      _app(l10n, error: DomainErrorCode.keyRateUnavailable),
    );
    await tester.pump();

    expect(find.text(l10n.dashboardTaxTitle), findsOneWidget);
    expect(find.text(l10n.dashboardTaxKeyRateUnavailable), findsOneWidget);
  });
}
