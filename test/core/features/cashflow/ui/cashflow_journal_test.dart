import 'package:flutter/widgets.dart';

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_draft.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_filter.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_repository.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_screen.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_view_model.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/categories/domain/category_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

final class FakeCashflow implements CashflowRepository {
  @override
  Stream<List<CashflowEntry>> watchDeleted() => const Stream.empty();

  FakeCashflow(this.entries);

  final List<CashflowEntry> entries;

  @override
  Stream<List<CashflowEntry>> watch(CashflowFilter filter) {
    final search = filter.query.toLowerCase();
    return Stream.value([
      for (final entry in entries)
        if ((filter.kind == null || entry.kind == filter.kind) &&
            (filter.period == null ||
                filter.period!.contains(entry.occurredOn)) &&
            (filter.categoryId == null ||
                entry.categoryId == filter.categoryId) &&
            (search.isEmpty ||
                (entry.comment ?? '').toLowerCase().contains(search)))
          entry,
    ]);
  }

  @override
  Future<CashflowEntry> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(CashflowEntryDraft draft) async => 1;

  @override
  Future<int> createLinked(
    CashflowEntryDraft draft, {
    required int assetTransactionId,
  }) async => 1;

  @override
  Future<void> revise(int id, CashflowEntryDraft draft) async {}

  @override
  Future<void> softDelete(int id) async {}

  @override
  Future<void> restore(int id) async {}
}

final class FakeCategories implements CategoryRepository {
  @override
  Stream<List<CashflowCategory>> watchByKind(
    CashflowKind kind, {
    bool includeArchived = false,
  }) => Stream.value([
    CashflowCategory(
      id: kind == CashflowKind.income ? 10 : 20,
      kind: kind,
      name: kind == CashflowKind.income ? 'Зарплата' : 'Продукты',
      isPreset: true,
    ),
  ]);

  @override
  Future<int> create(CashflowCategoryDraft draft) async => 1;

  @override
  Future<void> update(CashflowCategory category) async {}

  @override
  Future<int> countEntries(int id) async => 0;

  @override
  Future<void> archive(int id) async {}

  @override
  Future<void> restore(int id) async {}

  @override
  Future<void> moveEntriesAndDelete(int id, int targetId) async {}

  @override
  Future<void> deleteIfUnused(int id) async {}
  @override
  Future<int?> findActiveIdByName(String name, CashflowKind kind) async => null;

  @override
  Future<int?> findActiveDepositInterestCategoryId() async => null;
}

final class FakeCurrencies implements CurrencyRepository {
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

final class FakeAssets implements AssetRepository {
  @override
  Stream<List<AssetSnapshot>> watchAll({bool includeArchived = false}) =>
      Stream.value(const []);

  @override
  Stream<AssetSnapshot?> watchById(int id) => const Stream.empty();

  @override
  Future<AssetSnapshot> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(AssetDraft draft) async => 1;

  @override
  Future<void> update(int id, AssetDraft draft) async {}

  @override
  Future<void> deleteIfUnused(int id) async {}

  @override
  Future<void> archive(int id) async {}

  @override
  Future<void> recordValuation(AssetValuationDraft draft) async {}

  @override
  Future<AssetReferenceCounts> referenceCounts(int id) =>
      throw UnimplementedError();

  @override
  Future<List<AssetValuation>> valuations(int id) async => const [];

  @override
  Future<void> setLockedAmount(
    int assetId,
    String currencyCode,
    Money amount,
  ) async {}

  @override
  Future<List<Money>> lockedAmounts(int assetId) async => const [];
}

void main() {
  testWidgets('пустой фильтр даёт reset и восстанавливает журнал', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final vm = CashflowViewModel(
      repository: FakeCashflow([
        CashflowEntry(
          id: 1,
          kind: CashflowKind.expense,
          categoryId: 20,
          amount: const Money(minorUnits: 10000, currencyCode: 'RUB'),
          occurredOn: LocalDate(2026, 1, 2),
          rateToRub: Decimal.one,
          amountRub: const Money(minorUnits: 10000, currencyCode: 'RUB'),
          affectsBalance: false,
          revisionNo: 1,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      ]),
      categoryRepository: FakeCategories(),
      currencyRepository: FakeCurrencies(),
      assetRepository: FakeAssets(),
      today: LocalDate(2026, 1, 3),
    );

    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Продукты'), findsOneWidget);

    // Вид операции — селект в блоке фильтров (24.5): выбираем «Доход».
    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppSelect<CashflowKindFilterOption>));
    await tester.pumpAndSettle();
    final incomeOption = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is shadcn.SelectItemButton<CashflowKindFilterOption>,
      ),
      matching: find.text(l10n.cashflowIncome),
    );
    expect(incomeOption, findsOneWidget);
    await tester.tap(incomeOption);
    await tester.pumpAndSettle();

    expect(vm.kind.value, CashflowKind.income);
    expect(find.text(l10n.cashflowFilteredEmptyTitle), findsOneWidget);
    expect(find.text(l10n.cashflowEmptyTitle), findsNothing);

    // Кнопки внизу нет — сброс крестиком в правом краю поля фильтра (28.2).
    expect(find.text(l10n.cashflowResetFilters), findsNothing);
    final resetCross = find.bySemanticsLabel(l10n.cashflowResetFilters);
    expect(resetCross, findsOneWidget);
    await tester.tap(resetCross);
    await tester.pump(const Duration(seconds: 1));
    expect(vm.kind.value, isNull);
    expect(find.text('Продукты'), findsOneWidget);
    semantics.dispose();
  });

  CashflowEntry entryAt(
    LocalDate date, {
    int id = 1,
    CashflowKind kind = CashflowKind.expense,
    int amountMinor = 10000,
  }) => CashflowEntry(
    id: id,
    kind: kind,
    categoryId: kind == CashflowKind.income ? 10 : 20,
    amount: Money(minorUnits: amountMinor, currencyCode: 'RUB'),
    occurredOn: date,
    rateToRub: Decimal.one,
    amountRub: Money(minorUnits: amountMinor, currencyCode: 'RUB'),
    affectsBalance: false,
    revisionNo: 1,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );

  CashflowViewModel viewModel(List<CashflowEntry> entries) => CashflowViewModel(
    repository: FakeCashflow(entries),
    categoryRepository: FakeCategories(),
    currencyRepository: FakeCurrencies(),
    assetRepository: FakeAssets(),
    today: LocalDate(2026, 1, 3),
  );

  testWidgets(
    '24.7: итоги в ₽ — только выбранная метрика при фильтре вида операции',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([
        entryAt(LocalDate(2026, 1, 2), id: 1, amountMinor: 67890),
        entryAt(
          LocalDate(2026, 1, 2),
          id: 2,
          kind: CashflowKind.income,
          amountMinor: 12345,
        ),
      ]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();

      Future<void> choose(String label) async {
        await tester.tap(find.byType(shadcn.Select<CashflowKindFilterOption>));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is shadcn.SelectItemButton<CashflowKindFilterOption>,
            ),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
      }

      final summary = find.byType(AppCashflowSummary);
      Finder inSummary(String text) =>
          find.descendant(of: summary, matching: find.text(text));

      // «Все» — три метрики, как раньше.
      expect(summary, findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsIncome), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsExpense), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsNet), findsOneWidget);

      // «Доход» — только доход; расхода и итога (и ложного нуля) нет.
      await choose(l10n.cashflowIncome);
      expect(vm.kind.value, CashflowKind.income);
      expect(find.text('Зарплата'), findsWidgets);
      expect(inSummary(l10n.cashflowTotalsIncome), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsExpense), findsNothing);
      expect(inSummary(l10n.cashflowTotalsNet), findsNothing);
      expect(find.textContaining('0,00'), findsNothing);

      // «Расход» — только расход.
      await choose(l10n.cashflowExpense);
      expect(vm.kind.value, CashflowKind.expense);
      expect(find.text('Продукты'), findsWidgets);
      expect(inSummary(l10n.cashflowTotalsIncome), findsNothing);
      expect(inSummary(l10n.cashflowTotalsExpense), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsNet), findsNothing);
      expect(find.textContaining('0,00'), findsNothing);

      // Снова «Все» — три метрики.
      await choose(l10n.cashflowFilterAll);
      expect(vm.kind.value, isNull);
      expect(inSummary(l10n.cashflowTotalsIncome), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsExpense), findsOneWidget);
      expect(inSummary(l10n.cashflowTotalsNet), findsOneWidget);
    },
  );

  testWidgets(
    '24.9: скролл вниз скрывает табы/фильтры, вверх возвращает; панель всегда видна',
    (tester) async {
      tester.view.physicalSize = const Size(420, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([
        for (var day = 1; day <= 20; day++)
          entryAt(LocalDate(2026, 1, day), id: day),
      ]);
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(OperationsTabs), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.byType(OperationsTabs).hitTestable(), findsNothing);
      // Заголовок экрана со стрелкой на месте.
      expect(find.text(l10n.navOperations), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, 150));
      await tester.pumpAndSettle();
      expect(find.byType(OperationsTabs).hitTestable(), findsOneWidget);

      // Раскрытая панель фильтров удерживает шапку видимой при скролле.
      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      expect(find.byType(AppSearchField), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.byType(OperationsTabs).hitTestable(), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
    },
  );

  testWidgets('23.7: разделитель между операциями внутри одной даты', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = viewModel([
      entryAt(LocalDate(2026, 1, 2), id: 1),
      entryAt(LocalDate(2026, 1, 2), id: 2),
    ]);
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AppOperationListTile), findsNWidgets(2));
    expect(find.byType(AppDivider), findsOneWidget);
  });

  testWidgets('фильтры Операций одной компактной высоты 36dp (24.2/24.5)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    const expected = AppSpacing.controlHeight;
    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    expect(
      tester.getRect(find.byType(OperationsTabs)).height,
      closeTo(expected, 0.5),
    );
    // Все фильтры, включая вид операций, скрыты до раскрытия панели (24.5).
    expect(find.byType(AppSelect<CashflowKindFilterOption>), findsNothing);
    expect(find.byType(AppSearchField), findsNothing);
    expect(find.byType(AppPeriodField), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppFilterField &&
            widget.placeholder == l10n.cashflowAllFilters,
      ),
      findsNothing,
    );

    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pumpAndSettle();
    expect(
      tester
          .getRect(find.byType(shadcn.Select<CashflowKindFilterOption>))
          .height,
      closeTo(expected, 0.5),
    );
    expect(
      tester
          .getRect(
            find.descendant(
              of: find.byType(AppSearchField),
              matching: find.byType(shadcn.TextField),
            ),
          )
          .height,
      closeTo(expected, 0.5),
    );
    final periodField = find.descendant(
      of: find.byType(AppPeriodField),
      matching: find.byType(shadcn.Clickable),
    );
    expect(tester.getRect(periodField).height, closeTo(expected, 0.5));
    expect(
      tester
          .getRect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is AppFilterField &&
                  widget.placeholder == l10n.cashflowAllFilters,
            ),
          )
          .height,
      closeTo(expected, 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '24.5: вид операции — селект в панели, под табами только переключатель',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Под табами нет ни сегмента вида операций, ни селекта.
      expect(find.byType(AppSegmentedControl<CashflowKind?>), findsNothing);
      expect(find.byType(AppSelect<CashflowKindFilterOption>), findsNothing);
      expect(find.byType(AppSearchField), findsNothing);
      expect(find.byType(AppPeriodField), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is AppFilterField &&
              widget.placeholder == l10n.cashflowAllFilters,
        ),
        findsNothing,
      );
      expect(find.text(l10n.operationsFiltersShow), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byType(AppButton))
            .getSemanticsData()
            .flagsCollection
            .isExpanded
            .toBoolOrNull(),
        isFalse,
      );

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      expect(find.byType(AppSelect<CashflowKindFilterOption>), findsOneWidget);
      expect(find.text(l10n.cashflowFilterKindLabel), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
      expect(find.byType(AppPeriodField), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is AppFilterField &&
              widget.placeholder == l10n.cashflowAllFilters,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.operationsFiltersHide), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byType(AppButton))
            .getSemanticsData()
            .flagsCollection
            .isExpanded
            .toBoolOrNull(),
        isTrue,
      );

      // В селекте три опции; «Все» сбрасывает фильтр вида операции.
      await tester.tap(find.byType(shadcn.Select<CashflowKindFilterOption>));
      await tester.pumpAndSettle();
      final options = find.byWidgetPredicate(
        (w) => w is shadcn.SelectItemButton<CashflowKindFilterOption>,
      );
      expect(options, findsNWidgets(3));
      expect(
        find.descendant(
          of: options,
          matching: find.text(l10n.cashflowFilterAll),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: options, matching: find.text(l10n.cashflowExpense)),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, CashflowKind.expense);

      await tester.tap(find.byType(shadcn.Select<CashflowKindFilterOption>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is shadcn.SelectItemButton<CashflowKindFilterOption>,
          ),
          matching: find.text(l10n.cashflowFilterAll),
        ),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, isNull);

      // Счётчик учитывает вид операции вместе с остальными фильтрами, а
      // выбор сохраняется при сворачивании/раскрытии.
      await tester.tap(find.byType(shadcn.Select<CashflowKindFilterOption>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is shadcn.SelectItemButton<CashflowKindFilterOption>,
          ),
          matching: find.text(l10n.cashflowIncome),
        ),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, CashflowKind.income);
      vm.setCategory(20);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.operationsFiltersHide));
      await tester.pumpAndSettle();
      expect(find.text(l10n.operationsFiltersShowCount(2)), findsOneWidget);
      expect(find.byType(AppChip), findsNothing);
      expect(vm.kind.value, CashflowKind.income);
      expect(vm.categoryId.value, 20);

      await tester.tap(find.text(l10n.operationsFiltersShowCount(2)));
      await tester.pumpAndSettle();
      expect(find.byType(AppChip), findsOneWidget);
      expect(vm.kind.value, CashflowKind.income);
      expect(vm.categoryId.value, 20);
      semantics.dispose();
    },
  );

  testWidgets('23.3: 360x640/1.3 раскрытая панель фильтров без overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppFilterField &&
            widget.placeholder == l10n.cashflowAllFilters,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'диалог фильтров: отступ между категорией и недвижимостью (22.48)',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      // Попап открывает иконка фильтров (22.64), а не текстовая кнопка.
      await tester.tap(find.bySemanticsLabel(l10n.cashflowFilters));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(l10n.cashflowPropertyLabel), findsOneWidget);
      final categoryBottom = tester
          .getBottomLeft(find.byType(AppSelect<int>).at(0))
          .dy;
      final propertyLabelTop = tester
          .getTopLeft(find.text(l10n.cashflowPropertyLabel))
          .dy;
      // Отступ между фильтрами не должен пропадать (был 0 — 22.48).
      expect(
        propertyLabelTop - categoryBottom,
        greaterThanOrEqualTo(AppSpacing.md - 1),
      );
    },
  );

  testWidgets(
    '24.4: в модалке «Все фильтры» селект категории открывается и применяет выбор',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(l10n.cashflowFilters).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(l10n.cashflowCategoryLabel), findsOneWidget);
      // 28.3: все целочисленные фильтры (категория/недвижимость/счёт) —
      // обычные селекты без поиска.
      expect(
        tester
            .widgetList<AppSelect<int>>(find.byType(AppSelect<int>))
            .where((select) => select.searchable),
        isEmpty,
      );

      // Тап по селекту категории открывает попап поверх диалога.
      await tester.tap(find.byType(AppSelect<int>).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      final option = find.descendant(
        of: find.byWidgetPredicate((w) => w is shadcn.SelectItemButton<int>),
        matching: find.text('Продукты'),
      );
      expect(option, findsOneWidget);

      await tester.tap(option);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(vm.categoryId.value, 20);

      // 28.3: «Недвижимость» и «Счёт» — обычные селекты без поиска.
      await tester.tap(find.byType(AppSelect<int>).at(1));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Поиск'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.byType(AppSelect<int>).at(2));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Поиск'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      // Строковый селект валюты — тот же попап поверх диалога.
      await tester.tap(find.byType(AppSelect<String>));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      final rub = find.descendant(
        of: find.byWidgetPredicate((w) => w is shadcn.SelectItemButton<String>),
        matching: find.text('RUB'),
      );
      expect(rub, findsOneWidget);
      await tester.tap(rub);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(vm.currencyCode.value, 'RUB');

      await tester.tap(find.text(l10n.commonDone));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(l10n.commonDone), findsNothing);
      expect(find.byType(AppChip), findsWidgets);
    },
  );

  testWidgets(
    '28.4: после закрытия фильтров поиск по комментарию не в фокусе',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(l10n.cashflowFilters).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(l10n.commonDone));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      final searchField = find.byType(AppSearchField);
      expect(searchField, findsOneWidget);
      final editable = tester.widget<EditableText>(
        find.descendant(of: searchField, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    },
  );

  testWidgets(
    'chip-input: выбранная категория чипом, крестик сбрасывает (22.64)',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);

      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: CashflowScreen(viewModel: vm, onTabChanged: (_) {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pumpAndSettle();
      // Текстовой кнопки «Фильтры» больше нет — только иконка/чипы.
      expect(find.text(l10n.cashflowFilters), findsNothing);
      expect(find.byType(AppChip), findsNothing);
      final emptyFilterHeight = tester
          .getRect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is AppFilterField &&
                  widget.placeholder == l10n.cashflowAllFilters,
            ),
          )
          .height;
      expect(emptyFilterHeight, closeTo(AppSpacing.controlHeight, 0.5));

      vm.setCategory(20);
      await tester.pumpAndSettle();

      // 29.4: чипсы в одну строку не увеличивают высоту поля «Все фильтры».
      expect(
        tester
            .getRect(
              find.byWidgetPredicate(
                (widget) =>
                    widget is AppFilterField &&
                    widget.placeholder == l10n.cashflowAllFilters,
              ),
            )
            .height,
        closeTo(emptyFilterHeight, 0.5),
      );
      expect(
        tester.getRect(find.byType(AppChip)).height,
        closeTo(AppSpacing.filterChipHeight, 0.5),
      );

      final chip = find.descendant(
        of: find.byType(AppChip),
        matching: find.text('Продукты'),
      );
      expect(chip, findsOneWidget);

      // Крестик чипа сбрасывает именно этот фильтр.
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppChip),
          matching: find.byIcon(shadcn.LucideIcons.x),
        ),
      );
      await tester.pumpAndSettle();

      expect(vm.categoryId.value, isNull);
      expect(find.byType(AppChip), findsNothing);

      // Иконка открывает тот же попап фильтров.
      await tester.tap(find.bySemanticsLabel(l10n.cashflowFilters));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(l10n.cashflowFilters), findsOneWidget);
      expect(find.text(l10n.cashflowPropertyLabel), findsOneWidget);
      await tester.tap(find.text(l10n.commonDone));
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  test('произвольный период фильтрует журнал по диапазону (22.15)', () async {
    final vm = viewModel([entryAt(LocalDate(2026, 1, 2))]);
    addTearDown(vm.dispose);
    vm.init();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(vm.state.value, isA<ViewData<List<CashflowEntry>>>());
    expect(
      (vm.state.value as ViewData<List<CashflowEntry>>).value,
      hasLength(1),
    );

    // Диапазон не включает запись (2 января) — список пуст, фильтр активен.
    vm.setCustomPeriod(
      DateRange(start: LocalDate(2026, 2, 1), end: LocalDate(2026, 2, 28)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(vm.period.value, CashflowJournalPeriod.custom);
    expect(vm.filtersActive, isTrue);
    expect((vm.state.value as ViewData<List<CashflowEntry>>).value, isEmpty);

    // Диапазон включает запись — запись возвращается.
    vm.setCustomPeriod(
      DateRange(start: LocalDate(2026, 1, 1), end: LocalDate(2026, 1, 31)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      (vm.state.value as ViewData<List<CashflowEntry>>).value,
      hasLength(1),
    );

    // Пресет периода сбрасывает произвольный диапазон.
    vm.setPeriod(CashflowJournalPeriod.all);
    expect(vm.customRange.value, isNull);
    expect(vm.filtersActive, isFalse);
  });
}
