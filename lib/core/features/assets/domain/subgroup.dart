/// Справочник банков и брокеров (domain_model §3).
final class Subgroup {
  const Subgroup({
    required this.id,
    required this.kind,
    required this.name,
    this.colorKey,
  });

  final int id;
  final SubgroupKind kind;
  final String name;

  /// Цвет иконки: `#RRGGBB` или legacy semantic key; null — нейтральный.
  final String? colorKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Subgroup &&
          other.id == id &&
          other.kind == kind &&
          other.name == name &&
          other.colorKey == colorKey;

  @override
  int get hashCode => Object.hash(id, kind, name, colorKey);
}

/// Вид справочника банков/брокеров.
enum SubgroupKind { bank, broker }
