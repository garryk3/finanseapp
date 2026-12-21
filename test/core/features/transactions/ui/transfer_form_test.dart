import 'package:flutter/widgets.dart';
import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_draft.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_repository.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';
import 'package:finanseapp/core/features/transactions/ui/transfer_form_screen.dart';
import 'package:finanseapp/core/features/transactions/ui/transfer_form_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_asset_select.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

const _rub = Currency(
  code: 'RUB',
  name: 'Рубль',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);
const _usd = Currency(
  code: 'USD',
  name: 'Доллар',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

AccountAsset _account(
  int id,
  String code, {
  int opening = 1000000,
  DateTime? archivedAt,
}) => AccountAsset(
  id: id,
  name: 'Счёт $id',
  currencyCode: code,
  openingValue: Money(minorUnits: opening, currencyCode: code),
  createdAt: DateTime.utc(2026),
  bankId: 1,
  annualRate: Decimal.zero,
  startDate: LocalDate(2026, 1, 1),
  archivedAt: archivedAt,
);

InvestmentAsset _investment(int id, String code, {int opening = 0}) =>
    InvestmentAsset(
      id: id,
      name: 'Инвестиция $id',
      currencyCode: code,
      openingValue: Money(minorUnits: opening, currencyCode: code),
      createdAt: DateTime.utc(2026),
      brokerId: 1,
    );

final class FakeAssets implements AssetRepository {
  FakeAssets(this.assets);

  final List<Asset> assets;

  @override
  Stream<List<AssetSnapshot>> watchAll({bool includeArchived = false}) =>
      Stream.value([
        for (final asset in assets)
          if (includeArchived || asset.archivedAt == null)
            AssetSnapshot(asset: asset, currentValue: asset.openingValue),
      ]);

  @override
  Stream<AssetSnapshot?> watchById(int id) => const Stream.empty();

  @override
  Future<AssetSnapshot> getById(int id) => throw UnimplementedError();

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

  FakeTransactions({this.failure, this.legs = const []});

  final DomainException? failure;
  final List<AssetTransaction> legs;
  final List<TransferDraft> transfers = [];
  final List<TransferDraft> revisedTransfers = [];
  final List<int> revisedTransferIds = [];

  @override
  Future<int> transfer(TransferDraft draft) async {
    if (failure != null) throw failure!;
    transfers.add(draft);
    return 1;
  }

  @override
  Stream<List<AssetTransaction>> watch(TransactionFilter filter) =>
      Stream.value(legs);

  @override
  Future<AssetTransaction> getById(int id) => throw UnimplementedError();

  @override
  Future<int> create(AssetTransactionDraft draft) => throw UnimplementedError();

  @override
  Future<void> revise(int id, AssetTransactionDraft draft) async {}

  @override
  Future<void> softDelete(int id) async {}

  @override
  Future<void> restore(int id) async {}

  @override
  Future<void> reviseTransfer(int transferId, TransferDraft draft) async {
    revisedTransferIds.add(transferId);
    revisedTransfers.add(draft);
  }

  @override
  Future<void> softDeleteTransfer(int transferId) async {}

  @override
  Future<void> restoreTransfer(int transferId) async {}
}

final class FakeCurrencies implements CurrencyRepository {
  @override
  Stream<List<Currency>> watchAll() => Stream.value(const [_rub, _usd]);

  @override
  Future<List<Currency>> getEnabled() async => const [_rub, _usd];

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

final class FakeRates implements ExchangeRateRepository {
  @override
  Future<List<ExchangeRate>> historyPage({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async => const [];

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async {
    if (currencyCode != 'USD') return null;
    return ExchangeRate(
      id: 1,
      currencyCode: 'USD',
      date: date,
      rateToRub: Decimal.fromInt(90),
      source: ExchangeRateSource.cbr,
      fetchedAt: DateTime.utc(2026),
    );
  }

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

TransferFormViewModel _viewModel(
  FakeTransactions transactions, {
  List<Asset>? assets,
}) => TransferFormViewModel(
  assetRepository: FakeAssets(
    assets ?? [_account(1, 'RUB'), _account(2, 'RUB')],
  ),
  transactionRepository: transactions,
  currencyRepository: FakeCurrencies(),
  rateRepository: FakeRates(),
  today: LocalDate(2026, 1, 3),
  initialFromId: 1,
);

Future<void> _pump(WidgetTester tester, TransferFormViewModel vm) async {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: TransferFormScreen(viewModel: vm),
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

  test('same-currency перевод: суммы и курс совпадают', () async {
    final transactions = FakeTransactions();
    final vm = _viewModel(transactions);
    await vm.load();

    final result = await vm.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 100000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 3),
    );

    expect(result, isA<Success<int>>());
    final draft = transactions.transfers.single;
    expect(draft.destinationAmount.minorUnits, 100000);
    expect(draft.fromRateToRub, Decimal.one);
    expect(draft.toRateToRub, Decimal.one);
  });

  test('cross-currency перевод берёт курс валюты назначения', () async {
    final transactions = FakeTransactions();
    final vm = _viewModel(
      transactions,
      assets: [_account(1, 'RUB'), _account(2, 'USD')],
    );
    await vm.load();

    final result = await vm.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 900000, currencyCode: 'RUB'),
      destinationAmount: const Money(minorUnits: 10000, currencyCode: 'USD'),
      occurredOn: LocalDate(2026, 1, 3),
    );

    expect(result, isA<Success<int>>());
    final draft = transactions.transfers.single;
    expect(draft.fromRateToRub, Decimal.one);
    expect(draft.toRateToRub, Decimal.fromInt(90));
    expect(draft.destinationAmount.minorUnits, 10000);
  });

  test('нулевая сумма и будущая дата отклоняются', () async {
    final transactions = FakeTransactions();
    final vm = _viewModel(transactions);
    await vm.load();

    final zero = await vm.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 0, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 3),
    );
    expect(zero, isA<Failure<int>>());

    final future = await vm.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 1000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2030, 1, 1),
    );
    expect(future, isA<Failure<int>>());
    expect(transactions.transfers, isEmpty);
  });

  test('одинаковые счета и отрицательный баланс отклоняются', () async {
    final vm = _viewModel(FakeTransactions());
    await vm.load();

    final same = await vm.save(
      fromId: 1,
      toId: 1,
      amount: const Money(minorUnits: 1000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 3),
    );
    expect(same, isA<Failure<int>>());

    final failing = _viewModel(
      FakeTransactions(
        failure: const DomainException(DomainErrorCode.negativeBalance),
      ),
    );
    await failing.load();
    final result = await failing.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 100000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 3),
    );
    expect(result, isA<Failure<int>>());
    expect(
      (result as Failure<int>).error.code,
      DomainErrorCode.negativeBalance,
    );
  });

  testWidgets('кросс-курс RUB→USD показывает обратное направление', (
    tester,
  ) async {
    final vm = _viewModel(
      FakeTransactions(),
      assets: [_account(1, 'RUB'), _account(2, 'USD')],
    );
    await _pump(tester, vm);

    await tester.enterText(find.byType(shadcn.TextField).at(0), '90000');
    await tester.enterText(find.byType(shadcn.TextField).at(1), '1000');
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('1,00 \$ ≈ 90,00 ₽'), findsOneWidget);
  });

  testWidgets('кросс-курс USD→RUB показывает прямой курс', (tester) async {
    final vm = _viewModel(
      FakeTransactions(),
      assets: [_account(1, 'USD'), _account(2, 'RUB')],
    );
    await _pump(tester, vm);

    await tester.enterText(find.byType(shadcn.TextField).at(0), '1000');
    await tester.enterText(find.byType(shadcn.TextField).at(1), '90000');
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('1,00 \$ ≈ 90,00 ₽'), findsOneWidget);
  });

  testWidgets('устаревший fromId заменяется первым счётом', (tester) async {
    final vm = TransferFormViewModel(
      assetRepository: FakeAssets([_account(1, 'RUB'), _account(2, 'RUB')]),
      transactionRepository: FakeTransactions(),
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      initialFromId: 999,
    );
    await _pump(tester, vm);

    final source = tester
        .widgetList<AppAssetSelect>(find.byType(AppAssetSelect))
        .first;
    expect(source.valueId, 1);
  });

  testWidgets('счёт-источник не предлагается в списке назначения', (
    tester,
  ) async {
    await _pump(tester, _viewModel(FakeTransactions()));

    final selects = tester.widgetList<AppAssetSelect>(
      find.byType(AppAssetSelect),
    );
    final destination = selects.last;
    expect(destination.items.map((item) => item.id), isNot(contains(1)));
    expect(destination.items.map((item) => item.id), contains(2));
  });

  testWidgets('форма перевода сохраняет сумму и счета', (tester) async {
    final transactions = FakeTransactions();
    await _pump(tester, _viewModel(transactions));

    await tester.enterText(find.byType(shadcn.TextField).first, '1000');
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump(const Duration(milliseconds: 300));

    expect(transactions.transfers, hasLength(1));
    expect(transactions.transfers.single.fromAccountId, 1);
    expect(transactions.transfers.single.toAccountId, 2);
    expect(transactions.transfers.single.amount.minorUnits, 100000);
  });

  test('перевод счёта в инвестицию сохраняется', () async {
    final transactions = FakeTransactions();
    final vm = _viewModel(
      transactions,
      assets: [_account(1, 'RUB'), _investment(2, 'RUB')],
    );
    await vm.load();

    final result = await vm.save(
      fromId: 1,
      toId: 2,
      amount: const Money(minorUnits: 100000, currencyCode: 'RUB'),
      occurredOn: LocalDate(2026, 1, 3),
    );

    expect(result, isA<Success<int>>());
    expect(transactions.transfers.single.toAccountId, 2);
  });

  testWidgets('инвестиция доступна в списке перевода с подписью вида', (
    tester,
  ) async {
    final transactions = FakeTransactions();
    await _pump(
      tester,
      _viewModel(
        transactions,
        assets: [_account(1, 'RUB'), _investment(2, 'RUB')],
      ),
    );

    final destination = tester
        .widgetList<AppAssetSelect>(find.byType(AppAssetSelect))
        .last;
    final investment = destination.items.firstWhere((item) => item.id == 2);
    expect(investment.kindLabel, l10n.assetKindInvestment);
    expect(investment.currencyCode, 'RUB');

    await tester.enterText(find.byType(shadcn.TextField).first, '1000');
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump(const Duration(milliseconds: 300));

    expect(transactions.transfers.single.toAccountId, 2);
  });

  testWidgets(
    'редактирование предзаполняет ноги и пишет reviseTransfer (22.47)',
    (tester) async {
      AssetTransaction leg(int id, int assetId, AssetTransactionKind kind) =>
          AssetTransaction(
            id: id,
            assetId: assetId,
            kind: kind,
            amount: const Money(minorUnits: 100000, currencyCode: 'RUB'),
            occurredOn: LocalDate(2026, 1, 2),
            rateToRub: Decimal.one,
            amountRub: const Money(minorUnits: 100000, currencyCode: 'RUB'),
            revisionNo: 1,
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
            comment: 'Перевод на отпуск',
            transferId: 5,
          );
      final transactions = FakeTransactions(
        legs: [
          leg(11, 1, AssetTransactionKind.transferOut),
          leg(12, 2, AssetTransactionKind.transferIn),
        ],
      );
      final vm = TransferFormViewModel(
        assetRepository: FakeAssets([_account(1, 'RUB'), _account(2, 'RUB')]),
        transactionRepository: transactions,
        currencyRepository: FakeCurrencies(),
        rateRepository: FakeRates(),
        today: LocalDate(2026, 1, 3),
        editingTransferId: 5,
      );
      await _pump(tester, vm);

      // Заголовок редактирования (шапка + текущий пункт крошек).
      expect(find.text(l10n.transferFormEdit), findsWidgets);
      expect(
        tester
            .widget<shadcn.TextField>(find.byType(shadcn.TextField).first)
            .controller!
            .text,
        '1000',
      );

      await tester.enterText(find.byType(shadcn.TextField).first, '1500');
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump(const Duration(milliseconds: 300));

      expect(transactions.transfers, isEmpty);
      expect(transactions.revisedTransferIds, [5]);
      final draft = transactions.revisedTransfers.single;
      expect(draft.fromAccountId, 1);
      expect(draft.toAccountId, 2);
      expect(draft.amount.minorUnits, 150000);
      expect(draft.destinationAmount.minorUnits, 150000);
      expect(draft.comment, 'Перевод на отпуск');
      expect(draft.occurredOn, LocalDate(2026, 1, 2));
    },
  );

  testWidgets('редактирование перевода с архивным счётом доступно (22.81)', (
    tester,
  ) async {
    AssetTransaction leg(int id, int assetId, AssetTransactionKind kind) =>
        AssetTransaction(
          id: id,
          assetId: assetId,
          kind: kind,
          amount: const Money(minorUnits: 100000, currencyCode: 'RUB'),
          occurredOn: LocalDate(2026, 1, 2),
          rateToRub: Decimal.one,
          amountRub: const Money(minorUnits: 100000, currencyCode: 'RUB'),
          revisionNo: 1,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          comment: 'Перевод со старого счёта',
          transferId: 5,
        );
    final transactions = FakeTransactions(
      legs: [
        leg(11, 1, AssetTransactionKind.transferOut),
        leg(12, 2, AssetTransactionKind.transferIn),
      ],
    );
    final vm = TransferFormViewModel(
      assetRepository: FakeAssets([
        _account(1, 'RUB', archivedAt: DateTime.utc(2026, 3)),
        _account(2, 'RUB'),
      ]),
      transactionRepository: transactions,
      currencyRepository: FakeCurrencies(),
      rateRepository: FakeRates(),
      today: LocalDate(2026, 1, 3),
      editingTransferId: 5,
    );
    await _pump(tester, vm);

    // Архивный счёт-источник остаётся в селекте, сохранение работает.
    expect(tester.takeException(), isNull);
    expect(vm.assetById(1), isNotNull);
    await tester.tap(find.text(l10n.commonSave));
    await tester.pump(const Duration(milliseconds: 300));
    expect(transactions.revisedTransferIds, [5]);
    expect(transactions.revisedTransfers.single.fromAccountId, 1);
  });
}
