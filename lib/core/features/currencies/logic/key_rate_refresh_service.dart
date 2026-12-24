import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';

/// Итог попытки загрузить ключевую ставку ЦБ (26.7).
final class KeyRateRefreshReport {
  const KeyRateRefreshReport({
    this.refreshed = 0,
    this.skipped = false,
    this.error,
  });

  final int refreshed;
  final bool skipped;
  final DomainException? error;

  bool get hasError => error != null;
}

/// Загрузка ключевой ставки ЦБ только при отсутствии данных за текущий
/// месяц (26.7): при наличии записи в БД в сеть не ходит.
final class KeyRateRefreshService {
  KeyRateRefreshService({required this.repository, LocalDate Function()? today})
    : _today = today ?? (() => LocalDate.fromDateTime(DateTime.now()));

  final CbrKeyRateRepository repository;
  final LocalDate Function() _today;
  LocalDate? _lastRefreshDate;

  Future<KeyRateRefreshReport> refreshIfNeeded({bool force = false}) async {
    final today = _today();
    if (!force && _lastRefreshDate == today) {
      return const KeyRateRefreshReport(skipped: true);
    }
    _lastRefreshDate = today;
    try {
      if (!force && await repository.hasRateInMonth(today)) {
        return const KeyRateRefreshReport(skipped: true);
      }
      // С прошлого декабря, чтобы ставка на 1 января была известна.
      final from = LocalDate(today.year - 1, 12, 1);
      final saved = await repository.refreshFromCbr(from: from, to: today);
      return KeyRateRefreshReport(refreshed: saved.length);
    } on DomainException catch (error) {
      // Сеть/источник недоступны — UI покажет состояние и даст ввести вручную.
      return KeyRateRefreshReport(error: error);
    } on Exception {
      return const KeyRateRefreshReport(
        error: DomainException(DomainErrorCode.storageFailure),
      );
    }
  }
}
