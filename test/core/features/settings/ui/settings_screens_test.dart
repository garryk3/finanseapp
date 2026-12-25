import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/features/backup/domain/backup_service.dart';
import 'package:finanseapp/core/features/backup/logic/backup_view_model.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/update_service.dart';
import 'package:finanseapp/core/features/settings/logic/update_check_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/about_screen.dart';
import 'package:finanseapp/core/features/settings/ui/about_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/more_screen.dart';
import 'package:finanseapp/core/features/settings/ui/more_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/settings_screen.dart';
import 'package:finanseapp/core/features/settings/ui/settings_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_switch.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:go_router/go_router.dart';

const _usd = Currency(
  code: 'USD',
  name: 'Доллар',
  fractionDigits: 2,
  isPreset: true,
  isEnabled: true,
);

final class _Gateway implements BackupFileGateway {
  @override
  Future<String?> pickDatabase() async => null;

  @override
  Future<BackupShareOutcome> share(BackupFile file) async =>
      BackupShareOutcome.cancelled;

  @override
  Future<bool> save(BackupFile file, {required String dialogTitle}) async =>
      false;
}

final class _Updates implements UpdateService {
  @override
  Future<ReleaseInfo?> fetchLatestRelease() async => null;
}

final class _Settings implements SettingsRepository {
  int taxRatePercent = defaultTaxRatePercent;

  @override
  Stream<Currency> watchBaseCurrency() => Stream.value(_usd);

  @override
  Future<Currency> getBaseCurrency() async => _usd;

  @override
  Future<void> setBaseCurrency(String code) async {}
  @override
  Future<int> getTaxRatePercent() async => taxRatePercent;

  @override
  Stream<int> watchTaxRatePercent() => Stream.value(taxRatePercent);

  @override
  Future<void> setTaxRatePercent(int percent) async => taxRatePercent = percent;
}

final class _DisplaySettings implements DisplaySettingsRepository {
  _DisplaySettings({this.hidden = false});

  bool hidden;
  AppThemePreference theme = AppThemePreference.system;

  @override
  Stream<bool> watchAmountsHidden() => Stream.value(hidden);

  @override
  Future<bool> getAmountsHidden() async => hidden;

  @override
  Future<void> setAmountsHidden(bool value) async => hidden = value;

  @override
  Stream<AppThemePreference> watchThemePreference() => Stream.value(theme);

  @override
  Future<AppThemePreference> getThemePreference() async => theme;

  @override
  Future<void> setThemePreference(AppThemePreference preference) async =>
      theme = preference;
}

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    required Widget home,
    List<GoRoute> routes = const [],
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => home),
        ...routes,
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('More ведёт в справочники, настройки и about', (tester) async {
    final router = await pump(
      tester,
      home: MoreScreen(viewModel: MoreViewModel()),
      routes: [
        GoRoute(
          path: '/more/settings',
          builder: (context, state) => const AppText('SETTINGS'),
        ),
        GoRoute(
          path: '/more/about',
          builder: (context, state) => const AppText('ABOUT'),
        ),
        GoRoute(
          path: '/more/currencies',
          builder: (context, state) => const AppText('CURRENCIES'),
        ),
        GoRoute(
          path: '/more/key-rates',
          builder: (context, state) => const AppText('KEY_RATES'),
        ),
        GoRoute(
          path: '/more/audit',
          builder: (context, state) => const AppText('AUDIT'),
        ),
      ],
    );

    expect(find.text(l10n.categoriesTitle), findsOneWidget);
    expect(find.text(l10n.subgroupsTitle), findsOneWidget);
    expect(find.text(l10n.currenciesTitle), findsOneWidget);
    expect(find.text(l10n.keyRatesTitle), findsOneWidget);
    // Ключевые ставки ЦБ — в «Справочниках» сразу под «Валютами» (29.7).
    expect(
      tester.getTopLeft(find.text(l10n.keyRatesTitle)).dy,
      greaterThan(tester.getTopLeft(find.text(l10n.currenciesTitle)).dy),
    );
    expect(find.text(l10n.settingsTitle), findsOneWidget);
    expect(find.text(l10n.aboutTitle), findsOneWidget);

    await tester.tap(find.text(l10n.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.currenciesTitle));
    await tester.pumpAndSettle();
    expect(find.text('CURRENCIES'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.keyRatesTitle));
    await tester.pumpAndSettle();
    expect(find.text('KEY_RATES'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.auditTitle));
    await tester.pumpAndSettle();
    expect(find.text('AUDIT'), findsOneWidget);
  });

  testWidgets('Settings показывает базовую валюту; «Подробнее» нет (22.55)', (
    tester,
  ) async {
    final router = await pump(
      tester,
      home: SettingsScreen(
        viewModel: SettingsViewModel(
          repository: _Settings(),
          display: _DisplaySettings(hidden: true),
        ),
        backupViewModel: BackupViewModel(
          () => throw UnimplementedError(),
          _Gateway(),
        ),
        updateViewModel: UpdateCheckViewModel(
          service: _Updates(),
          installedVersionProvider: () async => '0.1.0',
        ),
      ),
      routes: [
        GoRoute(
          path: '/more/currencies/base',
          builder: (context, state) => const AppText('BASE'),
        ),
        GoRoute(
          path: '/more/about',
          builder: (context, state) => const AppText('ABOUT'),
        ),
      ],
    );

    expect(find.text(l10n.baseCurrencyTitle), findsOneWidget);
    expect(find.text('USD · Доллар'), findsOneWidget);
    expect(find.text(l10n.settingsUpdateVersion('0.1.0')), findsOneWidget);
    // 29.7: ключевые ставки ЦБ перенесены в «Ещё» → Справочники.
    expect(find.text(l10n.keyRatesTitle), findsNothing);
    // Настройка отображения отражает сохранённое значение (D21.4).
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);

    await tester.tap(find.text(l10n.baseCurrencyTitle));
    await tester.pumpAndSettle();
    expect(find.text('BASE'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('Подробнее'), findsNothing);
  });

  testWidgets('Settings: переключатель скрытия сумм меняет настройку', (
    tester,
  ) async {
    final display = _DisplaySettings();
    await pump(
      tester,
      home: SettingsScreen(
        viewModel: SettingsViewModel(repository: _Settings(), display: display),
        backupViewModel: BackupViewModel(
          () => throw UnimplementedError(),
          _Gateway(),
        ),
        updateViewModel: UpdateCheckViewModel(
          service: _Updates(),
          installedVersionProvider: () async => '0.1.0',
        ),
      ),
    );

    expect(find.text(l10n.settingsDisplaySection), findsOneWidget);
    expect(find.text(l10n.settingsHideAmountsLabel), findsOneWidget);
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isFalse);

    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();

    expect(display.hidden, isTrue);
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
  });

  testWidgets('Settings: селект темы сохраняет выбор (22.19)', (tester) async {
    final display = _DisplaySettings();
    final vm = SettingsViewModel(repository: _Settings(), display: display);
    await pump(
      tester,
      home: SettingsScreen(
        viewModel: vm,
        backupViewModel: BackupViewModel(
          () => throw UnimplementedError(),
          _Gateway(),
        ),
        updateViewModel: UpdateCheckViewModel(
          service: _Updates(),
          installedVersionProvider: () async => '0.1.0',
        ),
      ),
    );

    // Триггер показывает системную тему по умолчанию.
    expect(find.text(l10n.settingsThemeLabel), findsOneWidget);
    expect(find.text(l10n.settingsThemeSystem), findsWidgets);

    await tester.tap(find.text(l10n.settingsThemeSystem).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(l10n.settingsThemeDark).last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(display.theme, AppThemePreference.dark);
    expect(vm.themePreference.value, AppThemePreference.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings: ставка налога сохраняется и валидируется (22.19)', (
    tester,
  ) async {
    final settings = _Settings();
    final vm = SettingsViewModel(
      repository: settings,
      display: _DisplaySettings(),
    );
    await pump(
      tester,
      home: SettingsScreen(
        viewModel: vm,
        backupViewModel: BackupViewModel(
          () => throw UnimplementedError(),
          _Gateway(),
        ),
        updateViewModel: UpdateCheckViewModel(
          service: _Updates(),
          installedVersionProvider: () async => '0.1.0',
        ),
      ),
    );

    expect(find.text(l10n.settingsTaxSection), findsOneWidget);
    expect(find.text(l10n.settingsTaxRateLabel), findsOneWidget);
    // Загруженная ставка подставлена в поле.
    await tester.pump(const Duration(milliseconds: 50));
    final field = find.byType(shadcn.TextField);
    expect(
      tester.widget<shadcn.TextField>(field).controller?.text,
      '$defaultTaxRatePercent',
    );

    await tester.enterText(field, '20');
    await tester.pump(const Duration(milliseconds: 50));
    // Набор текста не пишет в БД на каждый символ (22.80).
    expect(settings.taxRatePercent, defaultTaxRatePercent);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 50));
    expect(settings.taxRatePercent, 20);
    expect(find.text(l10n.settingsTaxRateInvalid), findsNothing);

    await tester.enterText(field, '101');
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(l10n.settingsTaxRateInvalid), findsOneWidget);
    expect(settings.taxRatePercent, 20);
    expect(tester.takeException(), isNull);
  });

  testWidgets('About показывает назначение и offline-дисклеймер', (
    tester,
  ) async {
    await pump(tester, home: AboutScreen(viewModel: AboutViewModel()));

    expect(find.text(l10n.aboutTitle), findsOneWidget);
    expect(find.text(l10n.aboutDescription), findsOneWidget);
    // Подробное описание: возможности, ограничения, дисклеймер (22.54).
    expect(find.text(l10n.aboutFeaturesTitle), findsOneWidget);
    expect(find.text(l10n.aboutFeatures), findsOneWidget);
    expect(find.text(l10n.aboutLimitationsTitle), findsOneWidget);
    expect(find.text(l10n.aboutLimitations), findsOneWidget);
    expect(find.text(l10n.aboutDisclaimerTitle), findsOneWidget);
    expect(find.text(l10n.aboutDisclaimer), findsOneWidget);
  });

  group('22.12: экран «Ещё» — карточки и выравнивание', () {
    for (final dark in [false, true]) {
      testWidgets(
        'пункты в карточках, иконки на одной оси (${dark ? 'dark' : 'light'})',
        (tester) async {
          await pump(
            tester,
            home: MoreScreen(viewModel: MoreViewModel()),
            dark: dark,
          );

          final tiles = find.byType(AppListTile);
          expect(tester.widgetList(tiles), hasLength(9));
          // Разделители между строками групп, без хвостовых (23.7).
          expect(find.byType(AppDivider), findsNWidgets(5));
          // Каждый пункт — внутри карточки секции (видимое отделение
          // от фона, в тёмной теме особенно).
          expect(
            find.ancestor(of: tiles, matching: find.byType(AppCard)),
            findsNWidgets(9),
          );

          // Иконки всех строк на одной вертикальной оси.
          final iconLefts = <double>[];
          for (var i = 0; i < 9; i++) {
            final tile = tiles.at(i);
            final icon = find.descendant(
              of: tile,
              matching: find.byType(AppIcon),
            );
            iconLefts.add(tester.getTopLeft(icon).dx);
          }
          for (final left in iconLefts) {
            expect(left, closeTo(iconLefts.first, 1));
          }

          // Заголовок секции выровнен по левому краю карточки.
          final headerLeft = tester
              .getTopLeft(find.text(l10n.moreOverviewSection))
              .dx;
          final cardLeft = tester.getTopLeft(find.byType(AppCard).first).dx;
          expect(headerLeft, closeTo(cardLeft, 1));
        },
      );
    }

    testWidgets('иконка «Настроек» центрирована по строке с текстом', (
      tester,
    ) async {
      await pump(
        tester,
        home: MoreScreen(viewModel: MoreViewModel()),
        dark: true,
      );

      final tile = find.ancestor(
        of: find.text(l10n.settingsTitle),
        matching: find.byType(AppListTile),
      );
      final iconCenter = tester.getCenter(
        find.descendant(of: tile, matching: find.byType(AppIcon)),
      );
      final titleCenter = tester.getCenter(find.text(l10n.settingsTitle));
      expect(iconCenter.dy, closeTo(titleCenter.dy, 6));
    });
  });
}
