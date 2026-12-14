// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';

/// Индикатор загрузки. [semanticLabel] обязателен для самостоятельного
/// spinner'а (иначе «Загрузка» по умолчанию).
///
/// Экраны: блокирующая загрузка деталей, inline-загрузка курсов ЦБ,
/// обновление списков.
class AppSpinner extends StatelessWidget {
  const AppSpinner({
    super.key,
    this.size = 24,
    this.semanticLabel = 'Загрузка',
    this.color,
  });

  final double size;

  /// Семантический ярлык — переопределяется feature (l10n).
  final String semanticLabel;

  /// Цвет дуги; null — primary темы. Нужен экранам на нетиповом фоне
  /// (заставка холодного старта).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    Widget indicator = const CircularProgressIndicator();
    if (color != null) {
      indicator = ComponentTheme<CircularProgressIndicatorTheme>(
        data: CircularProgressIndicatorTheme(color: color),
        child: indicator,
      );
    }
    return AppShadcnLocalTheme(
      child: Semantics(
        label: semanticLabel,
        child: SizedBox(width: size, height: size, child: indicator),
      ),
    );
  }
}
