import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';

/// Repository ключевых ставок ЦБ РФ (26.7).
abstract interface class CbrKeyRateRepository {
  /// Все сохранённые ставки, новые даты первыми.
  Stream<List<CbrKeyRate>> watchAll();

  Future<List<CbrKeyRate>> getAll();

  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date);

  /// Есть ли ставка за месяц [date] (защита от повторной загрузки).
  Future<bool> hasRateInMonth(LocalDate date);

  /// Загружает ставки из ЦБ за диапазон и сохраняет их (кэш/ЦБ не
  /// перетирают ручные значения). Возвращает сохранённые ставки.
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  });

  /// Ручная правка/добавление ставки (при ошибке загрузки).
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent);
}
