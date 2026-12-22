import 'package:flutter/widgets.dart';
import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/domain/asset_draft.dart';
import 'package:finanseapp/core/features/assets/domain/asset_repository.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/assets/ui/assets_screen.dart';
import 'package:finanseapp/core/features/assets/ui/assets_view_model.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:go_router/go_router.dart';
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

final class FakeAssets implements AssetRepository {
  FakeAssets(this.snapshots);

  final List<AssetSnapshot> snapshots;

  @override
  Stream<List<AssetSnapshot>> watchAll({bool includeArchived = false}) =>
      Stream.value([
        for (final snapshot in snapshots)
          if (includeArchived || snapshot.asset.archivedAt == null) snapshot,
      ]);

  @override
  Stream<AssetSnapshot?> watchById(int id) => Stream.value(
    snapshots.where((snapshot) => snapshot.asset.id == id).firstOrNull,
  );

  @override
  Future<AssetSnapshot> getById(int id) async =>
      snapshots.firstWhere((snapshot) => snapshot.asset.id == id);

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
  Future<AssetReferenceCounts> referenceCounts(int id) async =>
      const AssetReferenceCounts(
        transactions: 0,
        valuations: 0,
        goals: 0,
        cashflow: 0,
      );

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

  FakeRates({this.usdRate = true});

  final bool usdRate;

  @override
  Future<ExchangeRate?> find(String currencyCode, LocalDate date) async {
    if (currencyCode != 'USD' || !usdRate) return null;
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

AssetSnapshot _account() => AssetSnapshot(
  asset: AccountAsset(
    id: 1,
    name: 'Вклад',
    currencyCode: 'RUB',
    openingValue: const Money(minorUnits: 100000, currencyCode: 'RUB'),
    createdAt: DateTime.utc(2026),
    bankId: 1,
    annualRate: Decimal.zero,
    startDate: LocalDate(2026, 1, 1),
  ),
  currentValue: const Money(minorUnits: 100000, currencyCode: 'RUB'),
);

AssetSnapshot _investment() => AssetSnapshot(
  asset: InvestmentAsset(
    id: 2,
    name: 'Брокерский портфель',
    currencyCode: 'USD',
    openingValue: const Money(minorUnits: 100000, currencyCode: 'USD'),
    createdAt: DateTime.utc(2026),
    brokerId: 1,
  ),
  currentValue: const Money(minorUnits: 100000, currencyCode: 'USD'),
);

AssetSnapshot _archivedInvestment() => AssetSnapshot(
  asset: InvestmentAsset(
    id: 3,
    name: 'Старая инвестиция',
    currencyCode: 'RUB',
    openingValue: const Money(minorUnits: 50000, currencyCode: 'RUB'),
    createdAt: DateTime.utc(2026),
    brokerId: 1,
    archivedAt: DateTime.utc(2026, 2, 1),
  ),
  currentValue: const Money(minorUnits: 50000, currencyCode: 'RUB'),
);

AssetSnapshot _property() => AssetSnapshot(
  asset: PropertyAsset(
    id: 4,
    name: 'Дом на Ленина',
    currencyCode: 'RUB',
    openingValue: const Money(minorUnits: 500000000, currencyCode: 'RUB'),
    createdAt: DateTime.utc(2026),
  ),
  currentValue: const Money(minorUnits: 500000000, currencyCode: 'RUB'),
);

AssetsViewModel _viewModel(List<AssetSnapshot> snapshots, {FakeRates? rates}) =>
    AssetsViewModel(
      repository: FakeAssets(snapshots),
      currencyRepository: FakeCurrencies(),
      settingsRepository: FakeSettings(),
      rateRepository: rates ?? FakeRates(),
      today: LocalDate(2026, 1, 3),
    );

Future<void> _pump(WidgetTester tester, AssetsViewModel viewModel) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    shadcn.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: shadcn.ThemeMode.light,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('ru')],
      home: AssetsScreen(viewModel: viewModel),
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

  testWidgets('список показывает виды, суммы и base equivalent', (
    tester,
  ) async {
    await _pump(tester, _viewModel([_account(), _investment(), _property()]));

    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Брокерский портфель'), findsOneWidget);
    expect(find.text('Дом на Ленина'), findsOneWidget);
    expect(find.text(l10n.assetKindProperty), findsWidgets);
    expect(find.text(l10n.assetKindAccount), findsWidgets);
    expect(find.text(l10n.assetKindInvestment), findsWidgets);
    expect(find.textContaining('90\u00A0000'), findsOneWidget);
  });

  testWidgets('поиск сужает список, очистка поиска возвращает все виды '
      '(22.40, 22.68)', (tester) async {
    final vm = _viewModel([_account(), _investment(), _property()]);
    await _pump(tester, vm);

    // Мультиселекта видов нет (22.40): вид — одиночный селект (22.45).
    expect(find.byType(AppMultiSelect<AssetKind>), findsNothing);
    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Брокерский портфель'), findsOneWidget);
    expect(find.text('Дом на Ленина'), findsOneWidget);

    await tester.enterText(find.byType(shadcn.TextField), 'Брокер');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Брокерский портфель'), findsOneWidget);
    expect(find.text('Вклад'), findsNothing);
    expect(find.text('Дом на Ленина'), findsNothing);

    // Отдельной кнопки «Сбросить фильтры» в шапке нет (22.68):
    // поиск сбрасывается крестиком самого поля.
    expect(find.text(l10n.assetsResetFilters), findsNothing);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is shadcn.Icon && widget.icon == shadcn.LucideIcons.x,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Дом на Ленина'), findsOneWidget);
  });

  testWidgets('селект вида актива на уровне поиска фильтрует каталог (22.45)', (
    tester,
  ) async {
    final vm = _viewModel([_account(), _investment(), _property()]);
    await _pump(tester, vm);

    final kindSelect = find.byType(AppSelect<AssetKind?>);
    expect(kindSelect, findsOneWidget);
    // По умолчанию — «Все»: список не сужен, поиск и селект в одном ряду
    // (ширина теста 1000), поля на одной оси.
    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Брокерский портфель'), findsOneWidget);
    expect(find.text('Дом на Ленина'), findsOneWidget);
    final searchRect = tester.getRect(find.byType(shadcn.TextField));
    final selectRect = tester.getRect(
      find.descendant(
        of: kindSelect,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString().startsWith('Select<'),
        ),
      ),
    );
    expect(selectRect.top, closeTo(searchRect.top, 1));
    expect(selectRect.height, closeTo(searchRect.height, 1));
    // Высоты полей — компактный стандарт 40dp (23.5).
    expect(searchRect.height, closeTo(AppSpacing.controlHeight, 0.5));
    expect(selectRect.height, closeTo(AppSpacing.controlHeight, 0.5));

    // Триггер → пункт «Счёт»: остаются только счета.
    await tester.tap(
      find.descendant(
        of: kindSelect,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString().startsWith('Select<'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(l10n.assetKindAccount).last);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Брокерский портфель'), findsNothing);
    expect(find.text('Дом на Ленина'), findsNothing);

    // Отдельной кнопки «Сбросить фильтры» в шапке нет (22.68):
    // вид сбрасывается своим селектом — пунктом «Все».
    expect(find.text(l10n.assetsResetFilters), findsNothing);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: kindSelect,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString().startsWith('Select<'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(l10n.assetsFilterAll).last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Вклад'), findsOneWidget);
    expect(find.text('Брокерский портфель'), findsOneWidget);
    expect(find.text('Дом на Ленина'), findsOneWidget);
    expect(
      find.descendant(
        of: kindSelect,
        matching: find.text(l10n.assetsFilterAll),
      ),
      findsOneWidget,
    );
  });

  testWidgets('архивные показываются по фильтру с бейджем', (tester) async {
    await _pump(
      tester,
      _viewModel([_account(), _investment(), _archivedInvestment()]),
    );

    expect(find.text('Старая инвестиция'), findsNothing);
    // «Только активные» — switch (22.39): OFF показывает архивные.
    expect(find.text(l10n.assetsArchivedHide), findsOneWidget);
    await tester.tap(find.text(l10n.assetsArchivedHide));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Старая инвестиция'), findsOneWidget);
    expect(find.text(l10n.accountArchivedBadge), findsOneWidget);
  });

  testWidgets('пустой фильтр отличается от пустого каталога', (tester) async {
    await _pump(tester, _viewModel([_account(), _investment()]));

    await tester.enterText(find.byType(shadcn.TextField), 'нет такого');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.assetsFilteredEmptyTitle), findsOneWidget);
    expect(find.text(l10n.assetsEmptyTitle), findsNothing);

    await tester.tap(find.text(l10n.assetsResetFilters).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Вклад'), findsOneWidget);
    expect(
      tester
          .widget<shadcn.TextField>(find.byType(shadcn.TextField))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('каталог только из архивных не выглядит пустым', (tester) async {
    await _pump(tester, _viewModel([_archivedInvestment()]));

    expect(find.text(l10n.assetsAllArchivedTitle), findsOneWidget);
    expect(find.text(l10n.assetsEmptyTitle), findsNothing);

    await tester.ensureVisible(find.text(l10n.assetsArchivedHide));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(l10n.assetsArchivedHide));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Старая инвестиция'), findsOneWidget);
  });

  testWidgets('без курса эквивалент показывает «Курс недоступен»', (
    tester,
  ) async {
    await _pump(
      tester,
      _viewModel([_investment()], rates: FakeRates(usdRate: false)),
    );

    expect(find.text(l10n.assetBaseUnavailable), findsOneWidget);
  });

  testWidgets('пустой каталог без кнопки создания (только FAB)', (
    tester,
  ) async {
    await _pump(tester, _viewModel([]));

    expect(find.text(l10n.assetsEmptyTitle), findsOneWidget);
    // Кнопки «Добавить актив» в пустом состоянии нет (22.13);
    // создание доступно через FAB «Актив».
    expect(find.text(l10n.assetsAddAsset), findsNothing);
    expect(find.text(l10n.assetsFabLabel), findsOneWidget);
  });

  testWidgets('FAB «Актив» открывает меню типов и ведёт на форму', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => AssetsScreen(viewModel: _viewModel([])),
        ),
        GoRoute(
          path: AppRoutes.accountNew,
          builder: (context, state) => const AppTextStub('ACCOUNT_NEW'),
        ),
        GoRoute(
          path: AppRoutes.investmentNew,
          builder: (context, state) => const AppTextStub('INVESTMENT_NEW'),
        ),
        GoRoute(
          path: AppRoutes.propertyNew,
          builder: (context, state) => const AppTextStub('PROPERTY_NEW'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text(l10n.assetsFabLabel));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l10n.assetsAddAccount), findsOneWidget);
    expect(find.text(l10n.assetsAddInvestment), findsOneWidget);
    expect(find.text(l10n.assetsAddProperty), findsOneWidget);

    await tester.tap(find.text(l10n.assetsAddInvestment));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('INVESTMENT_NEW'), findsOneWidget);
  });
}

/// Заглушка экрана формы для навигационных тестов.
class AppTextStub extends StatelessWidget {
  const AppTextStub(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AppText(text);
}
