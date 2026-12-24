import 'package:finanseapp/core/features/categories/domain/category.dart';

/// Категория доходов/расходов (domain_model §3).
final class CashflowCategory {
  const CashflowCategory({
    required this.id,
    required this.kind,
    required this.name,
    required this.isPreset,
    this.colorKey,
    this.iconKey,
    this.archivedAt,
    this.isDepositInterest = false,
  });

  final int id;
  final CashflowKind kind;
  final String name;
  final bool isPreset;

  /// Системная категория процентов по вкладам (22.10): налог и
  /// автоначисления находят её по этому флагу, а не по имени.
  final bool isDepositInterest;

  /// Пользовательский цвет `#RRGGBB` или legacy semantic key UIKit.
  final String? colorKey;
  final String? iconKey;
  final DateTime? archivedAt;
}

/// Draft категории.
final class CashflowCategoryDraft {
  const CashflowCategoryDraft({
    required this.kind,
    required this.name,
    this.colorKey,
    this.iconKey,
  });

  final CashflowKind kind;
  final String name;
  final String? colorKey;
  final String? iconKey;
}
