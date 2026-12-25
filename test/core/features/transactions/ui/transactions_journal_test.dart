import 'package:flutter/widgets.dart';

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/domain/common/revision.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_draft.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/audit/domain/audit_repository.dart';
import 'package:finanseapp/core/features/audit/ui/audit_asset_transaction_screen.dart';
import 'package:finanseapp/core/features/audit/ui/audit_asset_transaction_view_model.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry_revision.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_revision.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';
import 'package:finanseapp/core/features/transactions/ui/transaction_details_screen.dart';
import 'package:finanseapp/core/features/transactions/ui/transaction_details_view_model.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_screen.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_view_model.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_checkbox.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_operation_list_tile.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_summary_card.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_text.dart';

final class FakeAssets implements AssetRepository {
  FakeAssets(this.accounts, {this.delay = Duration.zero});

  final List<Asset> accounts;

  /// Задержка потока активов — воспроизводит гонку 22.23 (операции
  /// приходят раньше названий).
  final Duration delay;

  @override
  Stream<List<AssetSnapshot>> watchAll({bool includeArchived = false}) async* {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    yield [
      for (final asset in accounts)
        AssetSnapshot(asset: asset, currentValue: asset.openingValue),
    ];
  }

  @override
  Stream<AssetSnapshot?> watchById(int id) => const Stream.empty();

  @override
  Future<AssetSnapshot> getById(int id) async {
    final asset = accounts.firstWhere((item) => item.id == id);
    return AssetSnapshot(asset: asset, currentValue: asset.openingValue);
  }

  @override
  Future<int> create(AssetDraft draft) => throw UnimplementedError();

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

final class FakeTransactions implements AssetTransactionRepository {
  @override
  Stream<List<AssetTransaction>> watchDeleted() => const Stream.empty();

  FakeTransactions(this.transactions, {this.deleted = false, this.deleteError});

  final List<AssetTransaction> transactions;
  final bool deleted;
  final DomainException? deleteError;
  final List<TransactionFilter> filters = [];
  int deletes = 0;
  int transferDeletes = 0;

  @override
  Stream<List<AssetTransaction>> watch(TransactionFilter filter) {
    filters.add(filter);
    final value = transactions
        .where((item) => filter.kind == null || item.kind == filter.kind)
        .where(
          (item) =>
              filter.assetIds == null ||
              filter.assetIds!.isEmpty ||
              filter.assetIds!.contains(item.assetId),
        )
        .toList();
    return Stream.value(value);
  }

  @override
  Future<AssetTransaction> getById(int id) async => transactions.firstWhere(
    (item) => item.id == id,
    orElse: () => transactions.first,
  );

  @override
  Future<int> create(AssetTransactionDraft draft) => throw UnimplementedError();

  @override
  Future<void> revise(int id, AssetTransactionDraft draft) async {}

  @override
  Future<void> softDelete(int id) async {
    final error = deleteError;
    if (error != null) throw error;
    deletes++;
  }

  @override
  Future<void> restore(int id) async {}

  @override
  Future<int> transfer(TransferDraft draft) => throw UnimplementedError();

  @override
  Future<void> reviseTransfer(int transferId, TransferDraft draft) async {}

  @override
  Future<void> softDeleteTransfer(int transferId) async {
    transferDeletes++;
  }

  @override
  Future<void> restoreTransfer(int transferId) async {}
}

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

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

final class FakeSettings implements SettingsRepository {
  @override
  Stream<Currency> watchBaseCurrency() => Stream.value(_rub);

  @override
  Future<Currency> getBaseCurrency() async => _rub;

  @override
  Future<void> setBaseCurrency(String code) async {}
  @override
  Future<int> getTaxRatePercent() async => defaultTaxRatePercent;

  @override
  Stream<int> watchTaxRatePercent() => Stream.value(defaultTaxRatePercent);

  @override
  Future<void> setTaxRatePercent(int percent) async {}
}

final class FakeRates implements ExchangeRateRepository {
  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async => null;

  @override
  Future<ExchangeRate?> findLatestOnOrBefore(
    String currencyCode,
    LocalDate date,
  ) async => null;

  @override
  Future<ExchangeRate> fetchFromCbr(String currencyCode, LocalDate date) =>
      throw const DomainException(DomainErrorCode.rateUnavailable);

  @override
  Future<ExchangeRate> saveManual(
    String currencyCode,
    LocalDate date,
    Decimal rateToRub,
  ) => throw const DomainException(DomainErrorCode.validation);
}

final class FakeAudit implements AuditRepository {
  FakeAudit(this.revisions);

  final List<AssetTransactionRevision> revisions;

  @override
  Stream<List<AssetTransactionRevision>> watchAssetTransactionRevisions(
    int id,
  ) => Stream.value(revisions);

  @override
  Stream<List<CashflowEntryRevision>> watchCashflowRevisions(int id) =>
      const Stream.empty();
}

AccountAsset _account(int id, String name) => AccountAsset(
  id: id,
  name: name,
  currencyCode: 'RUB',
  openingValue: const Money(minorUnits: 1000000, currencyCode: 'RUB'),
  createdAt: DateTime.utc(2026),
  bankId: 1,
  annualRate: Decimal.zero,
  startDate: LocalDate(2026, 1, 1),
);

AssetTransaction _transaction({
  int id = 1,
  int assetId = 1,
  AssetTransactionKind kind = AssetTransactionKind.deposit,
  int amount = 10000,
  LocalDate? date,
  String? comment,
  DateTime? deletedAt,
  int? transferId,
}) => AssetTransaction(
  id: id,
  assetId: assetId,
  kind: kind,
  amount: Money(minorUnits: amount, currencyCode: 'RUB'),
  occurredOn: date ?? LocalDate(2026, 1, 2),
  rateToRub: Decimal.one,
  amountRub: Money(minorUnits: amount, currencyCode: 'RUB'),
  revisionNo: 1,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  comment: comment,
  deletedAt: deletedAt,
  transferId: transferId,
);

TransactionDetailsViewModel _detailsVm(AssetTransaction transaction) =>
    TransactionDetailsViewModel(
      repository: FakeTransactions([transaction]),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      auditRepository: FakeAudit([]),
      settingsRepository: FakeSettings(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      transactionId: transaction.id,
    );

/// Детали под мини-роутером: edit-формы заменены маркерами, чтобы
/// проверить, куда ведёт кнопка «Изменить» (22.47).
Future<void> _pumpDetailsWithRouter(
  WidgetTester tester,
  TransactionDetailsViewModel vm,
) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/details',
    routes: [
      GoRoute(
        path: '/details',
        builder: (context, state) => TransactionDetailsScreen(viewModel: vm),
      ),
      GoRoute(
        path: AppRoutes.transactionEdit,
        builder: (context, state) =>
            AppText('EDIT-TX-${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: AppRoutes.transferEdit,
        builder: (context, state) =>
            AppText('EDIT-TRANSFER-${state.pathParameters['transferId']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    shadcn.ShadcnApp.router(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      routerConfig: router,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1000, 1800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: child,
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('журнал группирует по дате и применяет фильтры', (tester) async {
    final repository = FakeTransactions([
      _transaction(id: 1, comment: 'Первая'),
      _transaction(
        id: 2,
        kind: AssetTransactionKind.withdrawal,
        date: LocalDate(2026, 1, 1),
        comment: 'Вторая',
      ),
    ]);
    final vm = TransactionsViewModel(
      repository: repository,
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      today: LocalDate(2026, 1, 3),
    );
    await _pump(
      tester,
      TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
    );

    expect(find.text('02.01.2026'), findsOneWidget);
    expect(find.text('01.01.2026'), findsOneWidget);
    expect(find.textContaining('Счёт'), findsWidgets);

    // 24.6: вид операции — селект в раскрываемой панели фильтров.
    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pump();
    await tester.tap(find.byType(AppSelect<TransactionKindFilterOption>));
    await tester.pumpAndSettle();
    final depositOption = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is shadcn.SelectItemButton<TransactionKindFilterOption>,
      ),
      matching: find.text(l10n.transactionsFilterDeposit),
    );
    expect(depositOption, findsOneWidget);
    await tester.tap(depositOption);
    await tester.pumpAndSettle();

    expect(repository.filters.last.kind, AssetTransactionKind.deposit);
    expect(find.textContaining('Первая'), findsNothing);
    expect(find.textContaining('Пополнение'), findsOneWidget);
  });

  testWidgets('23.7: разделитель между операциями внутри одной даты', (
    tester,
  ) async {
    final vm = TransactionsViewModel(
      repository: FakeTransactions([
        _transaction(id: 1, comment: 'Первая'),
        _transaction(id: 2, comment: 'Вторая'),
      ]),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      today: LocalDate(2026, 1, 3),
    );
    await _pump(
      tester,
      TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
    );

    expect(find.byType(AppOperationListTile), findsNWidgets(2));
    expect(find.byType(AppDivider), findsOneWidget);
  });

  test('подпись поиска операций говорит про комментарий (22.76)', () {
    // Поиск ходит только по комментарию (asset_transaction_repository):
    // подпись поля должна это сообщать.
    expect(l10n.transactionsSearchLabel.toLowerCase(), contains('комментари'));
  });

  testWidgets(
    'фильтры на всю ширину контейнера и одной высоты 36dp (24.2/24.6)',
    (tester) async {
      final vm = TransactionsViewModel(
        repository: FakeTransactions([_transaction(id: 1, comment: 'Первая')]),
        assetRepository: FakeAssets([_account(1, 'Счёт')]),
        today: LocalDate(2026, 1, 3),
      );
      await _pump(
        tester,
        TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
      );

      // Ширина экрана в _pump — 1000dp: табы и фильтры по md-полям;
      // одиночные ряды тянутся на всю ширину и совпадают по левому краю.
      final tabs = tester.getRect(find.byType(OperationsTabs));
      expect(tabs.width, closeTo(1000 - AppSpacing.md * 2, 1));
      expect(tabs.height, closeTo(AppSpacing.controlHeight, 0.5));

      expect(
        find.byType(AppSegmentedControl<AssetTransactionKind?>),
        findsNothing,
      );
      // Все фильтры, включая вид операций, скрыты до раскрытия панели (24.6).
      expect(find.byType(AppSelect<TransactionKindFilterOption>), findsNothing);
      expect(find.byType(AppSearchField), findsNothing);
      expect(find.byType(AppPeriodField), findsNothing);

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pump();
      final kindSelect = find.byType(
        shadcn.Select<TransactionKindFilterOption>,
      );
      expect(
        tester.getRect(kindSelect).width,
        closeTo(1000 - AppSpacing.md * 2, 1),
      );
      expect(
        tester.getRect(kindSelect).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
      final search = find.byType(AppSearchField);
      expect(
        tester.getRect(search).width,
        closeTo(1000 - AppSpacing.md * 2, 1),
      );
      expect(
        tester
            .getRect(
              find.descendant(
                of: search,
                matching: find.byType(shadcn.TextField),
              ),
            )
            .height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );

      final periodField = find.descendant(
        of: find.byType(AppPeriodField),
        matching: find.byType(shadcn.Clickable),
      );
      expect(
        tester.getRect(periodField).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
    },
  );

  testWidgets(
    '24.6: вид операции — селект в панели, под табами только переключатель',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final vm = TransactionsViewModel(
        repository: FakeTransactions([_transaction(id: 1, comment: 'Первая')]),
        assetRepository: FakeAssets([_account(1, 'Счёт')]),
        today: LocalDate(2026, 1, 3),
      );
      await _pump(
        tester,
        TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
      );

      expect(
        find.byType(AppSegmentedControl<AssetTransactionKind?>),
        findsNothing,
      );
      expect(find.byType(AppSelect<TransactionKindFilterOption>), findsNothing);
      expect(find.byType(AppSearchField), findsNothing);
      expect(find.byType(AppPeriodField), findsNothing);
      expect(find.byType(AppMultiSelect<int>), findsNothing);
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
      await tester.pump();
      expect(
        find.byType(AppSelect<TransactionKindFilterOption>),
        findsOneWidget,
      );
      expect(find.text(l10n.cashflowFilterKindLabel), findsOneWidget);
      expect(find.byType(AppSearchField), findsOneWidget);
      expect(find.byType(AppPeriodField), findsOneWidget);
      expect(find.byType(AppMultiSelect<int>), findsOneWidget);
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

      // В селекте пять опций; «Все» сбрасывает фильтр вида операции.
      await tester.tap(find.byType(shadcn.Select<TransactionKindFilterOption>));
      await tester.pumpAndSettle();
      final options = find.byWidgetPredicate(
        (w) => w is shadcn.SelectItemButton<TransactionKindFilterOption>,
      );
      expect(options, findsNWidgets(5));
      for (final label in [
        l10n.transactionsFilterAll,
        l10n.transactionsFilterDeposit,
        l10n.transactionsFilterWithdrawal,
        l10n.transactionsFilterTransferOut,
        l10n.transactionsFilterTransferIn,
      ]) {
        expect(
          find.descendant(of: options, matching: find.text(label)),
          findsOneWidget,
          reason: label,
        );
      }
      await tester.tap(
        find.descendant(
          of: options,
          matching: find.text(l10n.transactionsFilterDeposit),
        ),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, AssetTransactionKind.deposit);

      await tester.tap(find.byType(shadcn.Select<TransactionKindFilterOption>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is shadcn.SelectItemButton<TransactionKindFilterOption>,
          ),
          matching: find.text(l10n.transactionsFilterAll),
        ),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, isNull);

      // Счётчик учитывает вид операции вместе с активами, выбор сохраняется
      // при сворачивании/раскрытии панели.
      await tester.tap(find.byType(shadcn.Select<TransactionKindFilterOption>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is shadcn.SelectItemButton<TransactionKindFilterOption>,
          ),
          matching: find.text(l10n.transactionsFilterWithdrawal),
        ),
      );
      await tester.pumpAndSettle();
      expect(vm.kind.value, AssetTransactionKind.withdrawal);
      vm.setAssetIds({1});
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.operationsFiltersHide));
      await tester.pump();
      expect(find.text(l10n.operationsFiltersShowCount(2)), findsOneWidget);
      expect(find.byType(AppMultiSelect<int>), findsNothing);
      expect(vm.assetIds.value, {1});
      expect(vm.kind.value, AssetTransactionKind.withdrawal);

      await tester.tap(find.text(l10n.operationsFiltersShowCount(2)));
      await tester.pump();
      expect(find.byType(AppMultiSelect<int>), findsOneWidget);
      expect(vm.assetIds.value, {1});
      expect(vm.kind.value, AssetTransactionKind.withdrawal);
      semantics.dispose();
    },
  );

  testWidgets(
    '28.5: «Все активы» — «Готово» в футере закрывает попап, выбор сохранён',
    (tester) async {
      final vm = TransactionsViewModel(
        repository: FakeTransactions([_transaction(id: 1, comment: 'Первая')]),
        assetRepository: FakeAssets([_account(1, 'Счёт')]),
        today: LocalDate(2026, 1, 3),
      );
      await _pump(
        tester,
        TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
      );

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pump();
      await tester.tap(find.byType(AppMultiSelect<int>));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonDone), findsOneWidget);

      await tester.tap(find.widgetWithText(AppCheckbox, 'Счёт'));
      await tester.pumpAndSettle();
      expect(vm.assetIds.value, {1});

      await tester.tap(find.text(l10n.commonDone));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonDone), findsNothing);
      expect(vm.assetIds.value, {1});
    },
  );

  testWidgets('23.3: 360x640/1.3 раскрытая панель фильтров без overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final vm = TransactionsViewModel(
      repository: FakeTransactions([_transaction(id: 1, comment: 'Первая')]),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      today: LocalDate(2026, 1, 3),
    );
    await _pump(
      tester,
      TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
      size: const Size(360, 640),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pump();
    expect(find.byType(AppSelect<TransactionKindFilterOption>), findsOneWidget);
    expect(find.byType(AppSearchField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('мультиселект активов с подгруппой фильтрует журнал (22.22)', (
    tester,
  ) async {
    final repository = FakeTransactions([
      _transaction(id: 1, assetId: 1, comment: 'Первый счёт'),
      _transaction(id: 2, assetId: 2, comment: 'Второй счёт'),
    ]);
    final vm = TransactionsViewModel(
      repository: repository,
      assetRepository: FakeAssets([
        _account(1, 'Первый'),
        _account(2, 'Второй'),
      ]),
      today: LocalDate(2026, 1, 3),
    );
    await _pump(
      tester,
      TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
    );

    await tester.tap(find.text(l10n.operationsFiltersShow));
    await tester.pump();
    expect(find.text(l10n.transactionsFilterAssets), findsOneWidget);
    expect(find.text(l10n.transactionsFilterAssetsPlaceholder), findsOneWidget);

    await tester.tap(find.text(l10n.transactionsFilterAssetsPlaceholder));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));

    // Подгруппа по виду и пункты активов видны в попапе.
    expect(find.text(l10n.assetKindAccount), findsWidgets);
    await tester.tap(find.text('Второй').last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.filters.last.assetIds, [2]);
    expect(vm.assetIds.value, {2});

    // Закрываем попап тапом по барьеру и проверяем журнал: осталась
    // только операция второго счёта (комментарий в строках не рисуется —
    // проверяем данные VM и имя актива в выдаче).
    await tester.tapAt(const Offset(4, 4));
    await tester.pump(const Duration(milliseconds: 300));
    final state = vm.state.value as ViewData<List<AssetTransaction>>;
    expect(state.value.map((item) => item.assetId), [2]);
    expect(find.text('Второй'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '26.9: попап фильтра активов не перекрывается навигационным баром',
    (tester) async {
      final repository = FakeTransactions([
        _transaction(id: 1, assetId: 1),
        _transaction(id: 2, assetId: 2),
      ]);
      final vm = TransactionsViewModel(
        repository: repository,
        assetRepository: FakeAssets([
          _account(1, 'Первый'),
          _account(2, 'Второй'),
        ]),
        today: LocalDate(2026, 1, 3),
      );
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: AppScaffold(
            body: TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
            bottomNavigationBar: AppNavigationBar(
              destinations: const [
                AppNavigationDestination(
                  label: 'Операции',
                  icon: shadcn.LucideIcons.receiptText,
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text(l10n.operationsFiltersShow));
      await tester.pump();
      await tester.tap(find.text(l10n.transactionsFilterAssetsPlaceholder));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      final barRect = tester.getRect(find.byType(AppNavigationBar));
      final resetButton = find.widgetWithText(AppButton, l10n.assetsKindsClear);
      expect(resetButton, findsOneWidget);
      final resetRect = tester.getRect(resetButton);
      expect(resetRect.bottom, lessThanOrEqualTo(barRect.top));
      expect(resetButton.hitTestable(), findsOneWidget);

      // Список прокручивается, чекбокс достижим и применяет выбор.
      await tester.tap(find.text('Второй').last);
      await tester.pump(const Duration(milliseconds: 100));
      expect(vm.assetIds.value, {2});

      await tester.tap(resetButton);
      await tester.pump(const Duration(milliseconds: 100));
      expect(vm.assetIds.value, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('поздний приход активов заменяет прочерки названиями (22.23)', (
    tester,
  ) async {
    final repository = FakeTransactions([_transaction(id: 1, assetId: 1)]);
    final vm = TransactionsViewModel(
      repository: repository,
      assetRepository: FakeAssets([
        _account(1, 'Счёт'),
      ], delay: const Duration(milliseconds: 900)),
      today: LocalDate(2026, 1, 3),
    );
    await _pump(
      tester,
      TransactionsScreen(viewModel: vm, onTabChanged: (_) {}),
    );

    // Операции уже отрисованы, активы ещё не пришли — прочерк временно.
    expect(find.textContaining('Пополнение'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    // Пришедшие активы перестроили строки: название вместо «—».
    expect(find.text('Счёт'), findsWidgets);
    expect(find.text('—'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('диапазон из поля периода ограничивает выборку (22.43)', () async {
    final repository = FakeTransactions([]);
    final vm = TransactionsViewModel(
      repository: repository,
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      today: LocalDate(2026, 1, 3),
    );
    vm.init();
    final range = DateRange(
      start: LocalDate(2026, 1, 1),
      end: LocalDate(2026, 1, 31),
    );
    vm.setRange(range);
    await pumpEventQueue();

    expect(repository.filters.last.period, range);
    expect(vm.filtersActive, isTrue);

    // Сброс возвращает «всё время» (без фильтра периода).
    vm.resetFilters();
    await pumpEventQueue();
    expect(repository.filters.last.period, isNull);
    expect(vm.filtersActive, isFalse);
  });

  testWidgets('удалённая операция в деталях даёт NotFound', (tester) async {
    final transaction = _transaction(deletedAt: DateTime.utc(2026, 1, 3));
    final vm = TransactionDetailsViewModel(
      repository: FakeTransactions([transaction], deleted: true),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      auditRepository: FakeAudit([]),
      settingsRepository: FakeSettings(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      transactionId: 1,
    );
    await _pump(tester, TransactionDetailsScreen(viewModel: vm));

    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    expect(find.text(l10n.transactionDetailsTitle), findsOneWidget);
    expect(find.text(l10n.transactionAuditAction), findsOneWidget);
  });

  testWidgets('аудит показывает ревизии удалённой операции', (tester) async {
    final deleted = _transaction(deletedAt: DateTime.utc(2026, 1, 3));
    final vm = AuditAssetTransactionViewModel(
      auditRepository: FakeAudit([
        AssetTransactionRevision(
          id: 2,
          transactionId: 1,
          revisionNo: 2,
          action: RevisionAction.delete,
          snapshot: deleted,
          changedAt: DateTime.utc(2026, 1, 3),
        ),
      ]),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      transactionRepository: FakeTransactions(const []),
      transactionId: 1,
    );
    await _pump(tester, AuditAssetTransactionScreen(viewModel: vm));

    expect(find.text(l10n.auditAssetTransactionTitle), findsOneWidget);
    expect(find.textContaining(l10n.revisionActionDelete), findsOneWidget);
    expect(find.text(l10n.auditRestore), findsOneWidget);
  });

  testWidgets('нога перевода удаляется вместе с парой', (tester) async {
    final transaction = AssetTransaction(
      id: 1,
      assetId: 1,
      kind: AssetTransactionKind.transferOut,
      amount: const Money(minorUnits: 10000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 2),
      rateToRub: Decimal.one,
      amountRub: const Money(minorUnits: 10000, currencyCode: 'RUB'),
      revisionNo: 1,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      transferId: 5,
    );
    final repository = FakeTransactions([transaction]);
    final vm = TransactionDetailsViewModel(
      repository: repository,
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      auditRepository: FakeAudit([]),
      settingsRepository: FakeSettings(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      transactionId: 1,
    );
    await _pump(tester, TransactionDetailsScreen(viewModel: vm));

    expect(find.text(l10n.transferDeleteAction), findsOneWidget);
    await tester.tap(find.text(l10n.transferDeleteAction));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.transferDeleteTitle), findsOneWidget);
    expect(find.text(l10n.transferDeleteMessage), findsOneWidget);
    await tester.tap(find.text(l10n.commonDelete).last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.transferDeletes, 1);
    expect(repository.deletes, 0);
    expect(find.text(l10n.transferDeleted), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('удаление с нарушением истории баланса объясняет причину', (
    tester,
  ) async {
    final transaction = _transaction();
    final vm = TransactionDetailsViewModel(
      repository: FakeTransactions([
        transaction,
      ], deleteError: const DomainException(DomainErrorCode.negativeBalance)),
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      auditRepository: FakeAudit([]),
      settingsRepository: FakeSettings(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      transactionId: 1,
    );
    await _pump(tester, TransactionDetailsScreen(viewModel: vm));

    await tester.tap(find.text(l10n.accountDelete));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(l10n.commonDelete).last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.transactionDeleteBalanceBlocked), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('детали операции окрашивают карточку по типу', (tester) async {
    const expected = <AssetTransactionKind, AppMoneyTone>{
      AssetTransactionKind.deposit: AppMoneyTone.income,
      AssetTransactionKind.withdrawal: AppMoneyTone.expense,
      AssetTransactionKind.transferOut: AppMoneyTone.transfer,
      AssetTransactionKind.transferIn: AppMoneyTone.transfer,
    };
    for (final kind in expected.keys) {
      final vm = TransactionDetailsViewModel(
        repository: FakeTransactions([_transaction(kind: kind)]),
        assetRepository: FakeAssets([_account(1, 'Счёт')]),
        auditRepository: FakeAudit([]),
        settingsRepository: FakeSettings(),
        currencyRepository: FakeCurrencies(),
        rateRepository: FakeRates(),
        today: LocalDate(2026, 1, 3),
        transactionId: 1,
      );
      await _pump(tester, TransactionDetailsScreen(viewModel: vm));

      final card = tester.widget<AppSummaryCard>(find.byType(AppSummaryCard));
      final context = tester.element(find.byType(AppSummaryCard));
      expect(card.tone, expected[kind], reason: kind.name);
      final amount = tester.widget<Text>(find.text(card.value));
      expect(
        amount.style?.color,
        resolveMoneyToneColor(context, expected[kind]!),
        reason: '${kind.name}: тон должен доходить до текста',
      );
    }
  });

  testWidgets('детали показывают ревизии и удаляют операцию', (tester) async {
    final transaction = _transaction(comment: 'Комментарий');
    final revisions = [
      AssetTransactionRevision(
        id: 1,
        transactionId: 1,
        revisionNo: 1,
        action: RevisionAction.create,
        snapshot: transaction,
        changedAt: DateTime.utc(2026, 1, 2),
      ),
    ];
    final repository = FakeTransactions([transaction]);
    final vm = TransactionDetailsViewModel(
      repository: repository,
      assetRepository: FakeAssets([_account(1, 'Счёт')]),
      auditRepository: FakeAudit(revisions),
      settingsRepository: FakeSettings(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      transactionId: 1,
    );
    await _pump(tester, TransactionDetailsScreen(viewModel: vm));

    expect(find.text(l10n.transactionRevisionsTitle), findsOneWidget);
    expect(find.textContaining(l10n.revisionActionCreate), findsOneWidget);

    await tester.tap(find.text(l10n.accountDelete));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(l10n.commonDelete).last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.deletes, 1);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('«Изменить» обычной операции ведёт в форму операции (22.47)', (
    tester,
  ) async {
    await _pumpDetailsWithRouter(tester, _detailsVm(_transaction(id: 3)));

    await tester.tap(find.text(l10n.accountEdit));
    await tester.pumpAndSettle();

    expect(find.text('EDIT-TX-3'), findsOneWidget);
  });

  testWidgets('«Изменить» ноги перевода ведёт в форму перевода (22.47)', (
    tester,
  ) async {
    final leg = _transaction(
      id: 11,
      kind: AssetTransactionKind.transferOut,
      transferId: 5,
    );
    await _pumpDetailsWithRouter(tester, _detailsVm(leg));

    await tester.tap(find.text(l10n.accountEdit));
    await tester.pumpAndSettle();

    expect(find.text('EDIT-TRANSFER-5'), findsOneWidget);
  });
}
