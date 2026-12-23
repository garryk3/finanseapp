import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/dashboard/logic/safety_cushion.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_safety_cushion.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/uikit/app_section.dart';

SafetyCushion _cushion({
  required int months,
  int? monthsToTarget,
  int cashMinor = -1,
}) => SafetyCushion(
  cash: Money(
    minorUnits: cashMinor >= 0 ? cashMinor : months * 100,
    currencyCode: 'RUB',
  ),
  avgExpenses: const Money(minorUnits: 100, currencyCode: 'RUB'),
  avgIncome: const Money(minorUnits: 120, currencyCode: 'RUB'),
  monthlyProfit: const Money(minorUnits: 20, currencyCode: 'RUB'),
  months: months,
  target: const Money(minorUnits: 600, currencyCode: 'RUB'),
  monthsToTarget: monthsToTarget,
);

String _formatMoney(Money value) => '${value.minorUnits} ₽';

Widget _app(
  AppLocalizations l10n,
  SafetyCushion cushion, {
  double textScale = 1.3,
  bool dark = false,
  bool hidden = false,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: AppMoneyVisibility(
      hidden: hidden,
      child: SizedBox(
        width: 288,
        child: DashboardSafetyCushion(
          cushion: cushion,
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

  testWidgets('23.8: скрытие сумм не меняет высоту блока подушки', (
    tester,
  ) async {
    final cushion = _cushion(months: 3, monthsToTarget: 5, cashMinor: 300);
    await tester.pumpWidget(_app(l10n, cushion));
    await tester.pump();
    final visible = tester.getSize(find.byType(DashboardSafetyCushion));

    await tester.pumpWidget(_app(l10n, cushion, hidden: true));
    await tester.pump();
    final hidden = tester.getSize(find.byType(DashboardSafetyCushion));
    expect(hidden.width, closeTo(visible.width, 0.5));
    expect(hidden.height, closeTo(visible.height, 0.5));
    expect(find.text('100 ₽'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('больше года — заголовок годы+месяцы, без дублирующих мес', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 13, monthsToTarget: 5)),
    );
    await tester.pump();

    expect(
      find.text(
        l10n.dashboardSafetyYearsMonths(l10n.dashboardSafetyYears(1), 1),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.dashboardSafetyMonths(13)), findsNothing);
    expect(find.text(l10n.dashboardSafetyRunway), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyAvgExpensesLabel), findsOneWidget);
    expect(find.text('100 ₽'), findsOneWidget);
    final value = tester.renderObject<RenderParagraph>(
      find.text(
        l10n.dashboardSafetyYearsMonths(l10n.dashboardSafetyYears(1), 1),
      ),
    );
    expect(value.didExceedMaxLines, isFalse);
  });

  testWidgets('меньше года — только месяцы', (tester) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 3, cashMinor: 300)));
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyMonths(3)), findsOneWidget);
    expect(find.textContaining(l10n.dashboardSafetyYears(0)), findsNothing);
  });

  testWidgets('не достигнута — иконка провала и недостача (22.20)', (
    tester,
  ) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 3, cashMinor: 300)));
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyShortfallPrefix), findsOneWidget);
    expect(find.text('300 ₽'), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyReached), findsNothing);
    final scheme = AppTheme.of(
      tester.element(find.text(l10n.dashboardSafetyShortfallPrefix)),
    ).colorScheme;
    final icon = tester.widget<AppIcon>(find.byType(AppIcon));
    expect(icon.color, scheme.error);
  });

  testWidgets('тултип «i» показывает формулу с цифрами (22.20)', (
    tester,
  ) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 3, cashMinor: 300)));
    await tester.pump();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    await gesture.moveTo(
      tester.getCenter(find.byIcon(shadcn.LucideIcons.info)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final message = l10n.dashboardSafetyTooltip('300 ₽', '100 ₽', '600 ₽');
    expect(find.text(message), findsOneWidget);
    await gesture.removePointer();
    await tester.pump();
  });

  testWidgets('тап по «i» открывает диалог с формулой (22.63)', (tester) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 3, cashMinor: 300)));
    await tester.pump();

    // Кнопка активна (не disabled): иконка как у заблокированных активов.
    final button = tester.widget<AppIconButton>(
      find.ancestor(
        of: find.byIcon(shadcn.LucideIcons.info),
        matching: find.byType(AppIconButton),
      ),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.byIcon(shadcn.LucideIcons.info));
    await tester.pumpAndSettle();

    final message = l10n.dashboardSafetyTooltip('300 ₽', '100 ₽', '600 ₽');
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
  });

  testWidgets('24.14: иконка «i» по центру карточки по вертикали', (
    tester,
  ) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 3, cashMinor: 300)));
    await tester.pump();

    final iconCenter = tester.getCenter(find.byIcon(shadcn.LucideIcons.info));
    final card = tester.getRect(find.byType(AppCard));
    // Карточка padding 12 + половина 48dp-кнопки: иконка в правом краю
    // и по вертикальному центру всей карточки.
    expect(
      card.right - iconCenter.dx,
      closeTo(AppSpacing.sm + AppSpacing.minTouchTarget / 2, 1),
    );
    expect(iconCenter.dy, closeTo(card.center.dy, 1));
  });

  testWidgets('ровно 2 года — без «0 мес»', (tester) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 24)));
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyYears(2)), findsOneWidget);
    expect(
      find.text(
        l10n.dashboardSafetyYearsMonths(l10n.dashboardSafetyYears(2), 0),
      ),
      findsNothing,
    );
  });

  testWidgets('нулевой запас — «Запаса нет»', (tester) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 0, monthsToTarget: 3)));
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyNoReserve), findsOneWidget);
  });

  testWidgets('деньги есть, но меньше месяца — «Меньше чем на месяц»', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 0, monthsToTarget: 3, cashMinor: 50000)),
    );
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyLessThanMonth), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyNoReserve), findsNothing);
  });

  testWidgets('1500 мес при 320dp/2.0 — «100+ лет» без overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 1500, monthsToTarget: 200), textScale: 2.0),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.dashboardSafetyMoreThan100Years), findsOneWidget);
    final value = tester.renderObject<RenderParagraph>(
      find.text(l10n.dashboardSafetyMoreThan100Years),
    );
    expect(value.didExceedMaxLines, isFalse);
  });

  testWidgets('достигнутая цель — success-тон и иконка', (tester) async {
    await tester.pumpWidget(_app(l10n, _cushion(months: 8, monthsToTarget: 0)));
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyReached), findsOneWidget);
    expect(find.byType(AppIcon), findsOneWidget);
    final text = tester.widget<Text>(find.text(l10n.dashboardSafetyReached));
    final colors = AppSemanticColors.of(
      tester.element(find.text(l10n.dashboardSafetyReached)),
    );
    expect(text.style?.color, colors.success);
  });

  testWidgets('семантика карточки — одна строка', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 13, monthsToTarget: 5)),
    );
    await tester.pump();

    expect(
      find.bySemanticsLabel(
        RegExp(
          '${l10n.dashboardSafetyRunway}.*'
          '${l10n.dashboardSafetyAvgExpensesLabel}.*'
          '${l10n.dashboardSafetyReached}',
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('семантика нулевого запаса начинается с «Запаса нет»', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(l10n, _cushion(months: 0, monthsToTarget: 3)));
    await tester.pump();

    expect(
      find.bySemanticsLabel(RegExp('^${l10n.dashboardSafetyNoReserve}')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('семантика 100+ лет не склеивает «хватит на»', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 1500, monthsToTarget: 200)),
    );
    await tester.pump();

    expect(
      find.bySemanticsLabel(
        RegExp('^${RegExp.escape(l10n.dashboardSafetyMoreThan100Years)}'),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('хватит на 100\\+ лет')), findsNothing);
    semantics.dispose();
  });

  testWidgets('ошибка курса — inline «Курс недоступен» и повтор (S5)', (
    tester,
  ) async {
    var retried = 0;
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 288,
          child: DashboardSafetyCushion(
            error: DomainErrorCode.rateUnavailable,
            l10n: l10n,
            formatMoney: _formatMoney,
            onRetry: () => retried++,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    expect(retried, 1);
  });

  testWidgets('ошибка хранилища — без повтора', (tester) async {
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 288,
          child: DashboardSafetyCushion(
            error: DomainErrorCode.storageFailure,
            l10n: l10n,
            formatMoney: _formatMoney,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.retry), findsNothing);
  });

  testWidgets('24.13: embedded — без AppSection/AppCard, заголовок и статус', (
    tester,
  ) async {
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        home: SizedBox(
          width: 288,
          child: DashboardSafetyCushion(
            cushion: _cushion(months: 3, monthsToTarget: 5, cashMinor: 300),
            l10n: l10n,
            formatMoney: _formatMoney,
            embedded: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.dashboardSafetyTitle), findsOneWidget);
    expect(find.text(l10n.dashboardSafetyRunway), findsOneWidget);
    expect(find.byType(AppSection), findsNothing);
    expect(find.byType(AppCard), findsNothing);
  });
  testWidgets('24.17: скрытые суммы не попадают в тултип и диалог подушки', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(l10n, _cushion(months: 3, cashMinor: 300), hidden: true),
    );
    await tester.pump();
    await tester.tap(find.byIcon(shadcn.LucideIcons.info));
    await tester.pumpAndSettle();

    final masked = AppAmountBlur.hiddenDots;
    expect(
      find.text(l10n.dashboardSafetyTooltip(masked, masked, masked)),
      findsOneWidget,
    );
    expect(find.textContaining('300 ₽'), findsNothing);
    expect(find.textContaining('100 ₽'), findsNothing);
  });
}
