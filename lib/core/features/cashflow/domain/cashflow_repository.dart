import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_filter.dart';

/// Repository доходов и расходов (domain_model §9).
abstract interface class CashflowRepository {
  Stream<List<CashflowEntry>> watch(CashflowFilter filter);

  /// Soft-deleted записи: вход в аудит и восстановление (13.1).
  Stream<List<CashflowEntry>> watchDeleted();

  Future<CashflowEntry> getById(int id);

  Future<int> create(CashflowEntryDraft draft);

  Future<int> createLinked(
    CashflowEntryDraft draft, {
    required int assetTransactionId,
  });

  Future<void> revise(int id, CashflowEntryDraft draft);

  Future<void> softDelete(int id);

  Future<void> restore(int id);
}

/// Быстрое чтение даты самой ранней записи (22.80); [propertyId] ограничивает
/// выборку денежным потоком объекта.
abstract interface class CashflowEarliestSource {
  Future<LocalDate?> earliestOccurredOn({int? propertyId});
}
