import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/domain/transaction_filter.dart';

/// Repository операций по активам и переводов (domain_model §9).
abstract interface class AssetTransactionRepository {
  Stream<List<AssetTransaction>> watch(TransactionFilter filter);

  /// Soft-deleted операции: вход в аудит и восстановление (13.1).
  Stream<List<AssetTransaction>> watchDeleted();

  Future<AssetTransaction> getById(int id);

  Future<int> create(AssetTransactionDraft draft);

  Future<void> revise(int id, AssetTransactionDraft draft);

  Future<void> softDelete(int id);

  Future<void> restore(int id);

  Future<void> restoreTransfer(int transferId);

  Future<int> transfer(TransferDraft draft);

  Future<void> reviseTransfer(int transferId, TransferDraft draft);

  Future<void> softDeleteTransfer(int transferId);
}

/// Быстрое чтение даты самой ранней операции (22.80): без полного скана
/// журнала и без гонки пресета «Всё время».
abstract interface class AssetTransactionEarliestSource {
  Future<LocalDate?> earliestOccurredOn();
}

/// Чтение двух ног перевода по transferId одним запросом (22.80):
/// без полного скана журнала при открытии формы редактирования перевода.
abstract interface class AssetTransactionTransferSource {
  Future<List<AssetTransaction>> transferLegs(int transferId);
}
