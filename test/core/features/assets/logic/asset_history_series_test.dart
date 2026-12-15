import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/assets/domain/asset_valuation.dart';
import 'package:finanseapp/core/features/assets/logic/asset_history_series.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Money _rub(int minor) => Money(minorUnits: minor, currencyCode: 'RUB');

AssetTransaction _tx({
  required int id,
  required AssetTransactionKind kind,
  required int minor,
  required LocalDate on,
  String currency = 'RUB',
  bool deleted = false,
}) => AssetTransaction(
  id: id,
  assetId: 1,
  kind: kind,
  amount: Money(minorUnits: minor, currencyCode: currency),
  occurredOn: on,
  rateToRub: Decimal.one,
  amountRub: _rub(minor),
  revisionNo: 1,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  deletedAt: deleted ? DateTime(2026) : null,
);

AssetValuation _valuation({
  required int id,
  required int minor,
  required LocalDate on,
}) => AssetValuation(
  id: id,
  assetId: 2,
  effectiveOn: on,
  value: _rub(minor),
  rateToRub: Decimal.one,
  valueRub: _rub(minor),
  createdAt: DateTime(2026),
);

void main() {
  test('серия оценок сортируется по дате возрастанием', () {
    final points = valuationHistorySeries([
      _valuation(id: 2, minor: 200, on: LocalDate(2026, 3, 1)),
      _valuation(id: 1, minor: 100, on: LocalDate(2026, 1, 1)),
      _valuation(id: 3, minor: 150, on: LocalDate(2026, 2, 1)),
    ]);

    expect(points.map((p) => p.date), [
      LocalDate(2026, 1, 1),
      LocalDate(2026, 2, 1),
      LocalDate(2026, 3, 1),
    ]);
    expect(points.map((p) => p.value.minorUnits), [100, 150, 200]);
  });

  test('серия счёта: старт + баланс на конец дня со знаками', () {
    final points = accountHistorySeries(
      openingValue: _rub(1000),
      startDate: LocalDate(2026, 1, 1),
      transactions: [
        _tx(
          id: 3,
          kind: AssetTransactionKind.withdrawal,
          minor: 300,
          on: LocalDate(2026, 2, 1),
        ),
        _tx(
          id: 1,
          kind: AssetTransactionKind.deposit,
          minor: 500,
          on: LocalDate(2026, 1, 10),
        ),
        _tx(
          id: 2,
          kind: AssetTransactionKind.transferOut,
          minor: 200,
          on: LocalDate(2026, 1, 10),
        ),
        // Чужая валюта и удалённая операция не учитываются.
        _tx(
          id: 4,
          kind: AssetTransactionKind.deposit,
          minor: 9999,
          on: LocalDate(2026, 2, 2),
          currency: 'USD',
        ),
        _tx(
          id: 5,
          kind: AssetTransactionKind.deposit,
          minor: 9999,
          on: LocalDate(2026, 2, 3),
          deleted: true,
        ),
      ],
    );

    expect(points.map((p) => p.date), [
      LocalDate(2026, 1, 1),
      LocalDate(2026, 1, 10),
      LocalDate(2026, 2, 1),
    ]);
    // 1000 → +500 −200 = 1300 → −300 = 1000.
    expect(points.map((p) => p.value.minorUnits), [1000, 1300, 1000]);
  });

  test('счёт без операций — одна стартовая точка', () {
    final points = accountHistorySeries(
      openingValue: _rub(500),
      startDate: LocalDate(2026, 1, 1),
      transactions: const [],
    );

    expect(points, hasLength(1));
    expect(points.single.value, _rub(500));
  });
}
