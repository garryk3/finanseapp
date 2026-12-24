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
    try {
      if (!force && await _hasRequiredData(today)) {
        _lastRefreshDate = today;
        return const KeyRateRefreshReport(skipped: true);
      }
      // С начала прошлого года: последнее изменение ставки перед 1 января
      // могло быть в октябре–ноябре, а не в декабре.
      final from = LocalDate(today.year - 1, 1, 1);
      final saved = await repository.refreshFromCbr(from: from, to: today);
      _lastRefreshDate = today;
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

  /// Ставка за текущий месяц есть и данных достаточно для расчёта года:
  /// на 1-е число каждого прошедшего месяца есть действующая ставка либо
  /// есть ручная ставка текущего года (27.3) — она действует для месяцев до
  /// своей даты.
  Future<bool> _hasRequiredData(LocalDate today) async {
    if (!await repository.hasRateInMonth(today)) return false;
    for (var month = 1; month <= today.month; month++) {
      final first = LocalDate(today.year, month, 1);
      if (await repository.findLatestOnOrBefore(first) == null) break;
      if (month == today.month) return true;
    }
    final rates = await repository.getAll();
    final lastDay = DateTime.utc(today.year, today.month + 1, 0).day;
    final periodEnd = LocalDate(today.year, today.month, lastDay);
    return rates.any(
      (rate) =>
          rate.date.year == today.year && rate.date.compareTo(periodEnd) <= 0,
    );
  }
}
