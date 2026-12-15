import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Локализованное отображение курса рубля за единицу валюты.
///
/// Десятичный разделитель и группировка разрядов — по локали; точность —
/// не более 6 знаков после запятой, хвостовые нули обрезаются (курс в БД
/// хранится с точностью до 10 знаков — для экрана 6 достаточно и не
/// плодит ложную точность). Сырая строка `Decimal.toString()` в UI не
/// попадает: она даёт точку и произвольное число знаков (22.34).
final class ExchangeRateFormatter {
  const ExchangeRateFormatter();

  /// Форматирует [rateToRub] (RUB за единицу валюты) для локали [locale].
  String format(Decimal rateToRub, {required String locale}) =>
      NumberFormat('#,##0.######', locale).format(rateToRub.toDouble());
}
