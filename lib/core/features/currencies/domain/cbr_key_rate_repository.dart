import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';

/// Repository ключевых ставок ЦБ РФ (26.7): одна строка на месяц с датой
/// `YYYY-MM-01`, значение — ставка, действовавшая на 1-е число месяца.
abstract interface class CbrKeyRateRepository {
  /// Все сохранённые ставки, новые даты первыми.
  Stream<List<CbrKeyRate>> watchAll();

  Future<List<CbrKeyRate>> getAll();

  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date);

  /// Есть ли ставка за месяц [date] (защита от повторной загрузки).
  Future<bool> hasRateInMonth(LocalDate date);

  /// Страница ставок: дата и id по убыванию, курсор `(beforeDate, beforeId)`
  /// эксклюзивно (как в истории курсов).
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  });

  /// Загружает ставки из ЦБ за диапазон, сворачивает дневные котировки в
  /// месячные и сохраняет их (кэш/ЦБ не перетирают ручные значения).
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  });

  /// Ручная правка/добавление ставки на месяц (дата нормализуется к 1-му
  /// числу месяца); при ошибке загрузки.
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent);
}
