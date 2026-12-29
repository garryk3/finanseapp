import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_uikit/flutter_uikit.dart';

/// Мост строк пакета `flutter_uikit` к словарю FinanseApp (`app_ru.arb`).
final class AppUIKitStrings extends UIKitStrings {
  const AppUIKitStrings(this._l10n);

  final AppLocalizations _l10n;

  @override
  String get back => _l10n.commonBack;
  @override
  String get cancel => _l10n.commonCancel;
  @override
  String get done => _l10n.commonDone;
  @override
  String get dismiss => _l10n.commonDismiss;
  @override
  String get colorDefault => _l10n.colorDefault;
  @override
  String get periodDialogTitle => _l10n.periodDialogTitle;
  @override
  String get periodMonth => _l10n.analyticsPeriodMonth;
  @override
  String get periodYear => _l10n.analyticsPeriodYear;
  @override
  String get periodAll => _l10n.analyticsPeriodAll;
}

/// Делегат `UIKitStrings` для локализации ru; регистрируется в `ShadcnApp`.
final class AppUIKitStringsDelegate
    extends LocalizationsDelegate<UIKitStrings> {
  const AppUIKitStringsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ru';

  @override
  Future<UIKitStrings> load(Locale locale) => SynchronousFuture<UIKitStrings>(
    AppUIKitStrings(lookupAppLocalizations(locale)),
  );

  @override
  bool shouldReload(AppUIKitStringsDelegate old) => false;
}
