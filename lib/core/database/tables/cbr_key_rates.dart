import 'package:drift/drift.dart';
import 'package:finanseapp/core/database/converters/decimal_converter.dart';
import 'package:finanseapp/core/database/converters/enum_converters.dart';
import 'package:finanseapp/core/database/converters/local_date_converter.dart';
import 'package:finanseapp/core/database/converters/utc_timestamp_converter.dart';

/// Ключевая ставка ЦБ РФ на дату (26.7): процент годовых, уникальность по дате.
@DataClassName('CbrKeyRateRow')
class CbrKeyRates extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get date => text().map(const LocalDateConverter())();

  TextColumn get ratePercent => text().map(const DecimalConverter())();

  TextColumn get source => text()
      .map(const ExchangeRateSourceConverter())
      .customConstraint("NOT NULL CHECK (source IN ('cbr', 'manual'))")();

  TextColumn get fetchedAt => text().map(const UtcTimestampConverter())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {date},
  ];
}
