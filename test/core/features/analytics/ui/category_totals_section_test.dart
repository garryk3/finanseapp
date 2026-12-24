import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/analytics/ui/category_totals_section.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_pie_chart.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

String _format(Money money) => '${money.minorUnits ~/ 100} ₽';

CashflowCategory _category(
  int id,
  CashflowKind kind,
  String name, {
  DateTime? archivedAt,
  String? colorKey,
}) => CashflowCategory(
  id: id,
  kind: kind,
  name: name,
  isPreset: false,
  colorKey: colorKey,
  archivedAt: archivedAt,
);

Map<int, CashflowCategory> _map(List<CashflowCategory> categories) => {
  for (final category in categories) category.id: category,
};

double Function(CategoryTotal) _shareByKind(
  Map<int, CashflowCategory> categories,
  int incomeTotal,
  int expenseTotal,
) => (total) {
  final kind = categories[total.categoryId]?.kind;
  final denominator = kind == CashflowKind.income ? incomeTotal : expenseTotal;
  if (denominator == 0) return 0;
  return (total.total.minorUnits / denominator).clamp(0, 1).toDouble();
};

Widget _app({
  required AppLocalizations l10n,
  required List<CategoryTotal> totals,
  required List<CashflowCategory> categories,
  CashflowKind? cashflowKind,
  bool showShare = true,
}) {
  final map = _map(categories);
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: SingleChildScrollView(
      child: CategoryTotalsSection(
        totals: totals,
        categories: map,
        cashflowKind: cashflowKind,
        l10n: l10n,
        formatMoney: _format,
        shareOf: _shareByKind(map, 10000000, 10000000),
        showShare: showShare,
      ),
    ),
  );
}

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  final categories = [
    _category(1, CashflowKind.expense, 'Продукты'),
    _category(2, CashflowKind.expense, 'Транспорт'),
    _category(3, CashflowKind.income, 'Зарплата'),
  ];
  const totals = [
    CategoryTotal(
      categoryId: 1,
      total: Money(minorUnits: 2500000, currencyCode: 'RUB'),
    ),
    CategoryTotal(
      categoryId: 2,
      total: Money(minorUnits: 7500000, currencyCode: 'RUB'),
    ),
    CategoryTotal(
      categoryId: 3,
      total: Money(minorUnits: 10000000, currencyCode: 'RUB'),
    ),
  ];

  testWidgets('27.4: Все операции — без подписей вида, проценты в скобках', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(l10n: l10n, totals: totals, categories: categories),
    );

    expect(find.text(l10n.analyticsCategoriesTitle), findsOneWidget);
    expect(find.byType(AppSegmentedControl<CashflowKind>), findsNothing);
    // Заголовки «Доходы»/«Расходы» убраны (27.4) — вид задаёт фильтр.
    expect(find.text(l10n.analyticsCashflowIncome), findsNothing);
    expect(find.text(l10n.analyticsCashflowExpense), findsNothing);
    // Доходы по-прежнему выше расходов, процент — в скобках в той же строке.
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text('Продукты (25%)'), findsOneWidget);
    expect(find.text('Транспорт (75%)'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Зарплата (100%)')).dy,
      lessThan(tester.getTopLeft(find.text('Продукты (25%)')).dy),
    );
    expect(
      tester
          .widget<AppMoneyText>(find.widgetWithText(AppMoneyText, '25000 ₽'))
          .tone,
      AppMoneyTone.expense,
    );
    expect(
      tester
          .widget<AppMoneyText>(find.widgetWithText(AppMoneyText, '100000 ₽'))
          .tone,
      AppMoneyTone.income,
    );
  });

  testWidgets('cashflowKind следует фильтру: только выбранный вид', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: totals,
        categories: categories,
        cashflowKind: CashflowKind.income,
      ),
    );

    expect(find.byType(AppSegmentedControl<CashflowKind>), findsNothing);
    expect(find.text(l10n.analyticsCashflowIncome), findsNothing);
    expect(find.text(l10n.analyticsCashflowExpense), findsNothing);
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text('Продукты (25%)'), findsNothing);
    expect(find.text('Транспорт (75%)'), findsNothing);

    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: totals,
        categories: categories,
        cashflowKind: CashflowKind.expense,
      ),
    );
    await tester.pump();

    expect(find.byType(AppSegmentedControl<CashflowKind>), findsNothing);
    expect(find.text(l10n.analyticsCashflowExpense), findsNothing);
    expect(find.text(l10n.analyticsCashflowIncome), findsNothing);
    expect(find.text('Продукты (25%)'), findsOneWidget);
    expect(find.text('Транспорт (75%)'), findsOneWidget);
    expect(find.text('Зарплата (100%)'), findsNothing);
  });

  testWidgets('«Все» без одной группы не рисует пустой заголовок', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: const [
          CategoryTotal(
            categoryId: 3,
            total: Money(minorUnits: 10000000, currencyCode: 'RUB'),
          ),
        ],
        categories: categories,
      ),
    );

    expect(find.text('Зарплата (100%)'), findsOneWidget);
    expect(find.text(l10n.analyticsCashflowIncome), findsNothing);
    expect(find.text(l10n.analyticsCashflowExpense), findsNothing);
  });

  testWidgets(
    'пустой вид показывает сообщение, пустые totals скрывают секцию',
    (tester) async {
      await tester.pumpWidget(
        _app(
          l10n: l10n,
          totals: const [
            CategoryTotal(
              categoryId: 1,
              total: Money(minorUnits: 2500000, currencyCode: 'RUB'),
            ),
          ],
          categories: categories,
          cashflowKind: CashflowKind.income,
        ),
      );

      expect(find.text(l10n.analyticsCategoriesEmptyIncome), findsOneWidget);
      expect(find.text('Продукты (25%)'), findsNothing);
      expect(find.text(l10n.analyticsCategoriesTitle), findsOneWidget);

      await tester.pumpWidget(
        _app(
          l10n: l10n,
          totals: const [
            CategoryTotal(
              categoryId: 3,
              total: Money(minorUnits: 10000000, currencyCode: 'RUB'),
            ),
          ],
          categories: categories,
          cashflowKind: CashflowKind.expense,
        ),
      );
      await tester.pump();

      expect(find.text(l10n.analyticsCategoriesEmptyExpense), findsOneWidget);
      expect(find.text('Зарплата (100%)'), findsNothing);

      await tester.pumpWidget(
        _app(l10n: l10n, totals: const [], categories: categories),
      );
      await tester.pump();

      expect(find.text(l10n.analyticsCategoriesTitle), findsNothing);
    },
  );

  testWidgets('архивный бейдж сохраняется', (tester) async {
    final archived = _category(
      1,
      CashflowKind.expense,
      'Продукты',
      archivedAt: DateTime.utc(2026, 11, 1),
    );
    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: const [
          CategoryTotal(
            categoryId: 1,
            total: Money(minorUnits: 2500000, currencyCode: 'RUB'),
          ),
        ],
        categories: [archived],
        cashflowKind: CashflowKind.expense,
      ),
    );

    expect(find.text('Продукты (25%)'), findsOneWidget);
    expect(find.text(l10n.accountArchivedBadge), findsOneWidget);
  });

  testWidgets('27.5: круговая диаграмма выше списка, цвета строк совпадают', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: totals,
        categories: categories,
        cashflowKind: CashflowKind.expense,
      ),
    );
    await tester.pumpAndSettle();

    final pie = tester.widget<AppPieChart>(find.byType(AppPieChart));
    expect(pie.slices.map((s) => s.label), ['Транспорт', 'Продукты']);
    expect(pie.slices.map((s) => s.percentText), ['75%', '25%']);
    expect(pie.slices[0].color, isNot(pie.slices[1].color));

    final pieRect = tester.getRect(find.byType(AppPieChart));
    final firstRow = tester.getRect(find.text('Транспорт (75%)'));
    expect(pieRect.bottom, lessThanOrEqualTo(firstRow.top));

    // Иконки строк окрашены теми же цветами, что и сектора (по порядку).
    final icons = tester
        .widgetList<Icon>(find.byIcon(shadcn.LucideIcons.trendingDown))
        .toList();
    expect(icons, hasLength(2));
    expect(icons[0].color, pie.slices[0].color);
    expect(icons[1].color, pie.slices[1].color);
    final label = tester.widget<Text>(find.text('Транспорт (75%)'));
    expect(label.style?.color, pie.slices[0].color);
  });

  testWidgets('иконка категории окрашена её цветом', (tester) async {
    await tester.pumpWidget(
      _app(
        l10n: l10n,
        totals: const [
          CategoryTotal(
            categoryId: 1,
            total: Money(minorUnits: 2500000, currencyCode: 'RUB'),
          ),
        ],
        categories: [
          _category(1, CashflowKind.expense, 'Продукты', colorKey: '#12AB34'),
        ],
      ),
    );

    final icon = tester.widget<Icon>(
      find.byIcon(shadcn.LucideIcons.trendingDown),
    );
    expect(icon.color, parseEntityHexColor('#12AB34'));
  });
}
