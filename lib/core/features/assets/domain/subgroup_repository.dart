import 'package:finanseapp/core/features/assets/domain/subgroup.dart';

/// Repository справочников банков и брокеров (domain_model §9).
abstract interface class SubgroupRepository {
  Stream<List<Subgroup>> watchByKind(SubgroupKind kind);

  /// Снимок справочника для форм: одноразовое чтение без подписки на поток.
  Future<List<Subgroup>> getByKind(SubgroupKind kind);

  Future<int> create(SubgroupKind kind, String name, {String? colorKey});

  Future<void> rename(int id, String name, {String? colorKey});

  Future<int> countAssets(int id);

  Future<void> deleteIfUnused(int id);

  Future<void> moveAssetsAndDelete(int id, int targetId);
}
