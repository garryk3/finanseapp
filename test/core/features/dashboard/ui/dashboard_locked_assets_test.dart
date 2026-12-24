import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_locked_assets.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

String _formatMoney(Money value) => '${value.minorUnits ~/ 100} ₽';

Widget _app(
  AppLocalizations l10n, {
  required VoidCallback onTap,
  bool embedded = true,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: shadcn.ThemeMode.light,
  localizationsDelegates: const [AppLocalizations.delegate],
  supportedLocales: const [Locale('ru')],
  home: SizedBox(
    width: 360,
    child: DashboardLockedAssets(
      total: const Money(minorUnits: 500000, currencyCode: 'RUB'),
      share: Decimal.parse('0.2'),
      error: null,
      l10n: l10n,
      formatMoney: _formatMoney,
      onTap: onTap,
      embedded: embedded,
    ),
  ),
);

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  for (final embedded in [true, false]) {
    testWidgets(
      '26.8: info-кнопка открывает диалог и не вызывает переход (embedded=$embedded)',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _app(l10n, onTap: () => taps++, embedded: embedded),
        );
        await tester.pump();

        await tester.tap(find.byIcon(shadcn.LucideIcons.info));
        await tester.pumpAndSettle();
        expect(find.text(l10n.dashboardLockedTitle), findsWidgets);
        expect(find.text(l10n.dashboardLockedTooltip), findsOneWidget);
        expect(taps, 0);

        await tester.tap(find.text(l10n.commonDone));
        await tester.pumpAndSettle();
        expect(find.text(l10n.dashboardLockedTooltip), findsNothing);

        await tester.tap(
          find.text(
            _formatMoney(const Money(minorUnits: 500000, currencyCode: 'RUB')),
          ),
        );
        await tester.pump();
        expect(taps, 1);
      },
    );
  }
}
