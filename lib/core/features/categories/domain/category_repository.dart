import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';

/// Repository категорий денежного потока (domain_model §9).
abstract interface class CategoryRepository {
  Stream<List<CashflowCategory>> watchByKind(
    CashflowKind kind, {
    bool includeArchived = false,
  });

  Future<int> create(CashflowCategoryDraft draft);

  /// id активной (неархивной) категории с именем [name] и видом [kind];
  /// null — категории нет или она архивирована (D21.6/X1).
  Future<int?> findActiveIdByName(String name, CashflowKind kind);

  /// id активной системной категории процентов по вкладам (по флагу, не по
  /// имени); null — категории нет или она архивирована (22.10).
  Future<int?> findActiveDepositInterestCategoryId();

  Future<void> update(CashflowCategory category);

  Future<int> countEntries(int id);

  Future<void> archive(int id);

  Future<void> restore(int id);

  Future<void> moveEntriesAndDelete(int id, int targetId);

  Future<void> deleteIfUnused(int id);
}
