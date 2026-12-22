import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets(
    '320dp/1.3: на всю ширину, высота не меньше 40dp, без overflow (23.5)',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      String? selected;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: AppScaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: OperationsTabs(
                current: 'recurring',
                onChanged: (value) => selected = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.operationsCashflowTab), findsOneWidget);
      expect(find.text(l10n.operationsTransactionsTab), findsOneWidget);
      expect(find.text(l10n.operationsRecurringTab), findsOneWidget);

      // Весь контрол растянут по ширине экрана; в покое высота полей 40dp,
      // но при системном шрифте 1.3 контрол растёт, чтобы не обрезать подписи.
      final tabsRect = tester.getRect(find.byType(OperationsTabs));
      expect(tabsRect.width, closeTo(320, 1));
      expect(tabsRect.height, greaterThanOrEqualTo(AppSpacing.controlHeight));

      await tester.tap(find.text(l10n.operationsCashflowTab));
      await tester.pumpAndSettle();

      expect(selected, 'cashflow');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('не двигает родительский вертикальный список (22.60)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vertical = ScrollController();
    addTearDown(vertical.dispose);

    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: AppScaffold(
          body: SingleChildScrollView(
            controller: vertical,
            child: Column(
              children: [
                const SizedBox(height: 1200),
                OperationsTabs(current: 'recurring', onChanged: (_) {}),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(vertical.offset, 0);
  });
}
