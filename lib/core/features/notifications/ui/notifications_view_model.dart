import 'dart:async';

import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';
import 'package:signals/signals.dart';

/// ViewModel ленты уведомлений (23.11).
class NotificationsViewModel {
  NotificationsViewModel({required this.repository, this.currencyRepository});

  final NotificationRepository repository;

  /// Справочник валют для корректных fractionDigits сумм в payload.
  final CurrencyRepository? currencyRepository;

  final Signal<List<AppNotification>> items = signal(const []);
  final Signal<Map<String, Currency>> currencies = signal(const {});
  final Signal<bool> loading = signal(true);
  final Signal<DomainErrorCode?> error = signal(null);

  StreamSubscription<List<AppNotification>>? _subscription;
  StreamSubscription<List<Currency>>? _currenciesSubscription;
  bool _disposed = false;

  void init() {
    _subscription?.cancel();
    _currenciesSubscription?.cancel();
    loading.value = true;
    error.value = null;
    _currenciesSubscription = currencyRepository?.watchAll().listen((list) {
      if (_disposed) return;
      currencies.value = {for (final currency in list) currency.code: currency};
    }, onError: (Object _) {});
    _subscription = repository.watchAll().listen(
      (list) {
        if (_disposed) return;
        items.value = list;
        loading.value = false;
        error.value = null;
      },
      onError: (Object _) {
        if (_disposed) return;
        loading.value = false;
        error.value = DomainErrorCode.storageFailure;
      },
    );
  }

  Future<void> markRead(int id) => repository.markRead(id);

  Future<void> markAllRead() => repository.markAllRead();

  /// Очистка ленты после просмотра пользователем.
  Future<void> clearAll() => repository.clearAll();

  String? amountText(AppNotification notification) {
    final minor = notification.intPayload('amountMinor');
    final code = notification.stringPayload('currencyCode');
    if (minor == null || code == null) return null;
    final currency =
        currencies.value[code] ??
        Currency(
          code: code,
          name: code,
          fractionDigits: 2,
          isPreset: true,
          isEnabled: true,
        );
    return const MoneyFormatter().format(
      Money(minorUnits: minor, currencyCode: code),
      currency,
    );
  }

  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    unawaited(_currenciesSubscription?.cancel());
    _subscription = null;
    _currenciesSubscription = null;
  }
}
