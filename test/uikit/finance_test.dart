// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/app/theme/app_theme_tokens.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';

Widget testApp(Widget child, {bool dark = false}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: shadcn.Scaffold(child: child),
  );
}

void main() {
  group('AppMoneyText', () {
    testWidgets('expense использует tertiary, не error', (tester) async {
      final scheme = AppThemeTokens.fromShadcn(AppShadcnTheme.light())
          .colorScheme;
      await tester.pumpWidget(
        testApp(const AppMoneyText('−1 000,00 ₽', tone: AppMoneyTone.expense)),
      );
      final text = tester.widget<Text>(find.text('−1 000,00 ₽'));
      expect(text.style?.color, scheme.tertiary);
      expect(text.style?.color, isNot(scheme.error));
    });

    testWidgets('смысловой тон сильнее цвета textTheme', (tester) async {
      final theme = AppThemeTokens.fromShadcn(AppShadcnTheme.light());
      await tester.pumpWidget(
        testApp(
          AppMoneyText(
            '−1 000,00 ₽',
            tone: AppMoneyTone.expense,
            style: theme.textTheme.headlineSmall,
          ),
        ),
      );
      final context = tester.element(find.byType(AppMoneyText));
      final text = tester.widget<Text>(find.text('−1 000,00 ₽'));
      expect(
        text.style?.color,
        resolveMoneyToneColor(context, AppMoneyTone.expense),
      );
      expect(text.style?.color, isNot(theme.colorScheme.onSurface));
    });

    testWidgets('семантика содержит полное значение', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppMoneyText(
            '−1 000,00 ₽',
            tone: AppMoneyTone.expense,
            semanticsLabel: 'Расход: −1 000,00 ₽',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Расход: −1 000,00 ₽'), findsOneWidget);
    });
  });

  group('AppAssetListTile', () {
    testWidgets('archived без archivedLabel падает assert', (tester) async {
      expect(
        () => AppAssetListTile(
          name: 'Счёт',
          kindLabel: 'Счёт',
          amountText: '1 000 ₽',
          archived: true,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('архивный актив показывает badge и визуально приглушён', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppAssetListTile(
            name: 'Старый счёт',
            kindLabel: 'Счёт',
            amountText: '1 000 ₽',
            archived: true,
            archivedLabel: 'Архив',
          ),
        ),
      );
      expect(find.text('Архив'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Старый счёт')), findsWidgets);
    });
  });

  group('AppOperationListTile', () {
    testWidgets('семантика содержит typeLabel, сумму и дату', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppOperationListTile(
            title: 'Продукты',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 250,00 ₽',
            dateText: '15 ноября 2026',
            tone: AppMoneyTone.expense,
            categoryLabel: 'Еда',
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(AppOperationListTile));
      expect(semantics.label, contains('Расход'));
      expect(semantics.label, contains('−1 250,00 ₽'));
      expect(semantics.label, contains('15 ноября 2026'));
      expect(find.text('Расход · 15 ноября 2026 · Еда'), findsOneWidget);
    });

    testWidgets('23.7: selected — фон secondaryContainer и семантика', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          AppOperationListTile(
            title: 'Операция',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 000,00 ₽',
            dateText: '',
            tone: AppMoneyTone.expense,
            selected: true,
            onTap: () {},
          ),
        ),
      );
      final context = tester.element(find.byType(AppOperationListTile));
      final scheme = AppTheme.of(context).colorScheme;
      final clickable = tester.widget<shadcn.Clickable>(
        find.descendant(
          of: find.byType(AppOperationListTile),
          matching: find.byType(shadcn.Clickable),
        ),
      );
      final decoration =
          clickable.decoration?.resolve(<WidgetState>{}) as BoxDecoration?;
      expect(decoration?.color, scheme.secondaryContainer);
      expect(
        tester
            .getSemantics(find.byType(AppOperationListTile))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('пустые date/meta не оставляют висячий разделитель', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppOperationListTile(
            title: 'Продукты',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 250,00 ₽',
            dateText: '',
            tone: AppMoneyTone.expense,
          ),
        ),
      );

      expect(find.text('Расход'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    testWidgets('deleted без deletedLabel падает assert', (tester) async {
      expect(
        () => AppOperationListTile(
          title: 't',
          typeLabel: 'Расход',
          icon: shadcn.LucideIcons.arrowDown,
          amountText: '1 ₽',
          dateText: 'd',
          tone: AppMoneyTone.expense,
          deleted: true,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('сумма окрашена тоном income/expense/transfer', (tester) async {
      final colors = <AppMoneyTone, Color>{};
      for (final tone in <AppMoneyTone>[
        AppMoneyTone.income,
        AppMoneyTone.expense,
        AppMoneyTone.transfer,
      ]) {
        await tester.pumpWidget(
          testApp(
            AppOperationListTile(
              title: 'Операция',
              typeLabel: 'Тип',
              icon: shadcn.LucideIcons.arrowLeftRight,
              amountText: '1 000,00 ₽',
              dateText: '',
              tone: tone,
            ),
          ),
        );
        final context = tester.element(find.byType(AppOperationListTile));
        final text = tester.widget<Text>(find.text('1 000,00 ₽'));
        expect(
          text.style?.color,
          resolveMoneyToneColor(context, tone),
          reason: tone.name,
        );
        colors[tone] = text.style!.color!;
      }
      expect(colors.values.toSet(), hasLength(3));
    });

    testWidgets('deleted сумма приглушена, а не окрашена тоном', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppOperationListTile(
            title: 'Операция',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 000,00 ₽',
            dateText: '',
            tone: AppMoneyTone.expense,
            deleted: true,
            deletedLabel: 'Удалено',
          ),
        ),
      );
      final context = tester.element(find.byType(AppOperationListTile));
      final text = tester.widget<Text>(find.text('−1 000,00 ₽'));
      expect(
        text.style?.color,
        AppTheme.of(context).colorScheme.onSurfaceVariant,
      );
      expect(
        text.style?.color,
        isNot(resolveMoneyToneColor(context, AppMoneyTone.expense)),
      );
    });
  });

  group('AppGoalCard', () {
    testWidgets('semantics содержит текущий прогресс и цель, не только %', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppGoalCard(
            name: 'Подушка',
            progressText: '125 000,00 ₽',
            targetText: '100 000,00 ₽',
            ratio: 1.25,
            statusLabel: 'Превышено',
          ),
        ),
      );
      final cardSemantics = tester.getSemantics(find.byType(AppGoalCard));
      expect(cardSemantics.label, contains('125 000,00 ₽'));
      expect(cardSemantics.label, contains('100 000,00 ₽'));
      expect(find.text('125 000,00 ₽'), findsOneWidget);
      expect(find.text('100 000,00 ₽'), findsOneWidget);
    });

    testWidgets('ratio 0.75/0/1.25 рендерится без ошибок', (tester) async {
      for (final ratio in <double>[0, 0.75, 1, 1.25]) {
        await tester.pumpWidget(
          testApp(
            AppGoalCard(
              name: 'Цель',
              progressText: '1 ₽',
              targetText: '100 ₽',
              ratio: ratio,
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(AppGoalCard), findsOneWidget);
      }
    });
  });

  group('AppSummaryCard', () {
    testWidgets('очень большая сумма не overflow при 320dp и 1.3', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 320,
            child: AppSummaryCard(
              title:
                  'Очень длинное название финансовой операции, которое '
                  'должно полностью переноситься без обрезки',
              value: '−123 456 789 012,34 ₽',
            ),
          ),
          dark: true,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('−123 456 789 012,34 ₽'), findsOneWidget);
    });

    testWidgets('footer рендерится и отсутствует без него', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppSummaryCard(
            title: 'Итог',
            value: '1 000,00 ₽',
            footer: AppText('Разбивка'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Разбивка'), findsOneWidget);

      await tester.pumpWidget(
        testApp(const AppSummaryCard(title: 'Итог', value: '1 000,00 ₽')),
      );
      await tester.pump();
      expect(find.text('Разбивка'), findsNothing);
    });
  });

  group('AppCashflowSummary', () {
    testWidgets('compact — вертикальный стек метрик', (tester) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 360,
            child: AppCashflowSummary(
              incomeText: '150 000,00 ₽',
              expenseText: '90 000,00 ₽',
              netText: '+60 000,00 ₽',
              periodLabel: 'Ноябрь 2026',
            ),
          ),
        ),
      );
      expect(find.text('150 000,00 ₽'), findsOneWidget);
      expect(find.text('90 000,00 ₽'), findsOneWidget);
      expect(find.text('+60 000,00 ₽'), findsOneWidget);
      expect(find.text('Ноябрь 2026'), findsOneWidget);
    });

    testWidgets('24.7: подмножество метрик — только выбранная', (tester) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 360,
            child: AppCashflowSummary(
              incomeText: '150 000,00 ₽',
              expenseText: '90 000,00 ₽',
              netText: '+60 000,00 ₽',
              periodLabel: 'Ноябрь 2026',
              showExpense: false,
              showNet: false,
            ),
          ),
        ),
      );
      expect(find.text('Доход'), findsOneWidget);
      expect(find.text('150 000,00 ₽'), findsOneWidget);
      expect(find.text('Расход'), findsNothing);
      expect(find.text('90 000,00 ₽'), findsNothing);
      expect(find.text('Итог'), findsNothing);
      expect(find.text('+60 000,00 ₽'), findsNothing);
      expect(find.text('Ноябрь 2026'), findsOneWidget);
    });

    testWidgets('24.7: скрытые суммы остаются замаскированными', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 360,
            child: AppMoneyVisibility(
              hidden: true,
              child: AppCashflowSummary(
                incomeText: '150 000,00 ₽',
                expenseText: '90 000,00 ₽',
                netText: '+60 000,00 ₽',
                periodLabel: 'Ноябрь 2026',
                showExpense: false,
                showNet: false,
              ),
            ),
          ),
        ),
      );
      expect(find.text('150 000,00 ₽'), findsNothing);
      expect(find.text('90 000,00 ₽'), findsNothing);
      expect(find.text(AppAmountBlur.hiddenDots), findsWidgets);
      expect(find.text('Ноябрь 2026'), findsOneWidget);
    });
  });

  group('Цвет иконок сущностей в тайлах', () {
    testWidgets('AppOperationListTile окрашивает иконку iconColor', (
      tester,
    ) async {
      const custom = Color(0xFF12AB34);
      await tester.pumpWidget(
        testApp(
          const AppOperationListTile(
            title: 'Продукты',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 000,00 ₽',
            dateText: '',
            tone: AppMoneyTone.expense,
            iconColor: custom,
          ),
        ),
      );
      final icon = tester.widget<Icon>(
        find.byIcon(shadcn.LucideIcons.arrowDown),
      );
      expect(icon.color, custom);
    });

    testWidgets('AppOperationListTile deleted игнорирует iconColor', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppOperationListTile(
            title: 'Продукты',
            typeLabel: 'Расход',
            icon: shadcn.LucideIcons.arrowDown,
            amountText: '−1 000,00 ₽',
            dateText: '',
            tone: AppMoneyTone.expense,
            iconColor: Color(0xFF12AB34),
            deleted: true,
            deletedLabel: 'Удалено',
          ),
        ),
      );
      final icon = tester.widget<Icon>(
        find.byIcon(shadcn.LucideIcons.arrowDown),
      );
      final context = tester.element(find.byType(AppOperationListTile));
      expect(icon.color, AppTheme.of(context).colorScheme.onSurfaceVariant);
    });

    testWidgets('AppAssetListTile окрашивает иконку и глушит архивную', (
      tester,
    ) async {
      const custom = Color(0xFF12AB34);
      await tester.pumpWidget(
        testApp(
          const AppAssetListTile(
            name: 'Счёт',
            kindLabel: 'Счёт',
            amountText: '1 000 ₽',
            icon: shadcn.LucideIcons.landmark,
            iconColor: custom,
          ),
        ),
      );
      var icon = tester.widget<Icon>(find.byIcon(shadcn.LucideIcons.landmark));
      expect(icon.color, custom);

      await tester.pumpWidget(
        testApp(
          const AppAssetListTile(
            name: 'Счёт',
            kindLabel: 'Счёт',
            amountText: '1 000 ₽',
            icon: shadcn.LucideIcons.landmark,
            iconColor: custom,
            archived: true,
            archivedLabel: 'Архив',
          ),
        ),
      );
      final context = tester.element(find.byType(AppAssetListTile));
      icon = tester.widget<Icon>(find.byIcon(shadcn.LucideIcons.landmark));
      expect(icon.color, AppTheme.of(context).colorScheme.onSurfaceVariant);
    });
  });
}
