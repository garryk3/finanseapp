import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';

/// Точка истории актива для графика динамики (22.21): дата и значение
/// в валюте актива.
final class AssetHistoryPoint {
  const AssetHistoryPoint({required this.date, required this.value});

  final LocalDate date;
  final Money value;
}

/// Серия по оценкам инвестиции/недвижимости: по возрастанию даты,
/// при равной дате — последняя по id.
List<AssetHistoryPoint> valuationHistorySeries(
  List<AssetValuation> valuations,
) {
  final sorted = [...valuations]
    ..sort((a, b) {
      final byDate = a.effectiveOn.compareTo(b.effectiveOn);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  return [
    for (final valuation in sorted)
      AssetHistoryPoint(date: valuation.effectiveOn, value: valuation.value),
  ];
}

/// Серия счёта: начальное значение на дату старта и баланс на конец
/// каждого дня с операциями (накопленный итог со знаками по видам).
/// Чужие валюты и soft-deleted операции в расчёт не входят.
List<AssetHistoryPoint> accountHistorySeries({
  required Money openingValue,
  required LocalDate startDate,
  required List<AssetTransaction> transactions,
}) {
  final relevant =
      [
        for (final transaction in transactions)
          if (transaction.deletedAt == null &&
              transaction.amount.currencyCode == openingValue.currencyCode)
            transaction,
      ]..sort((a, b) {
        final byDate = a.occurredOn.compareTo(b.occurredOn);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });

  final points = <AssetHistoryPoint>[
    AssetHistoryPoint(date: startDate, value: openingValue),
  ];
  var balance = openingValue.minorUnits;
  LocalDate? currentDate;
  for (final transaction in relevant) {
    final signed = switch (transaction.kind) {
      AssetTransactionKind.deposit ||
      AssetTransactionKind.transferIn => transaction.amount.minorUnits,
      AssetTransactionKind.withdrawal ||
      AssetTransactionKind.transferOut => -transaction.amount.minorUnits,
    };
    if (currentDate != transaction.occurredOn) {
      if (currentDate != null) {
        points.add(
          AssetHistoryPoint(
            date: currentDate,
            value: Money(
              minorUnits: balance,
              currencyCode: openingValue.currencyCode,
            ),
          ),
        );
      }
      currentDate = transaction.occurredOn;
    }
    balance += signed;
  }
  if (currentDate != null) {
    points.add(
      AssetHistoryPoint(
        date: currentDate,
        value: Money(
          minorUnits: balance,
          currencyCode: openingValue.currencyCode,
        ),
      ),
    );
  }
  return points;
}
