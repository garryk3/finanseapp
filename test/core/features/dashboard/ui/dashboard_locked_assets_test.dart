import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_locked_assets.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_section.dart';

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

String _formatMoney(Money value) => '${value.minorUnits} ₽';

Widget _app(
  AppLocalizations l10n, {
  Money? total,
  Decimal? share,
  double textScale = 1.3,
  double width = 320,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: shadcn.ThemeMode.light,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(
      width: width,
      child: DashboardLockedAssets(
        total: total,
        share: share,
        error: null,
        l10n: l10n,
        formatMoney: _formatMoney,
      ),
    ),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('длинная сумма: две строки и полная сумма в семантике (22.33)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final total = _rubles(123456789);
    await tester.pumpWidget(
      _app(l10n, total: total, share: Decimal.parse('0.25')),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final moneyText = tester.widget<AppMoneyText>(find.byType(AppMoneyText));
    expect(moneyText.maxLines, 2);
    expect(
      find.bySemanticsLabel(
        '${l10n.dashboardLockedTitle}: ${_formatMoney(total)}',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('24.13: embedded — без AppSection/AppCard, заголовок и контент', (
    tester,
  ) async {
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 320,
          child: DashboardLockedAssets(
            total: _rubles(1000),
            share: Decimal.parse('0.25'),
            error: null,
            l10n: l10n,
            formatMoney: _formatMoney,
            embedded: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.dashboardLockedTitle), findsOneWidget);
    expect(find.text(_formatMoney(_rubles(1000))), findsOneWidget);
    expect(find.byType(AppSection), findsNothing);
    expect(find.byType(AppCard), findsNothing);
  });
  test('24.14: тултип объясняет, что такое заблокированные активы', () {
    expect(
      l10n.dashboardLockedTooltip,
      contains('недоступная по внешним причинам'),
    );
    expect(
      l10n.dashboardLockedTooltip,
      contains('не уменьшают стоимость инвестиций и чистый капитал'),
    );
  });
}
