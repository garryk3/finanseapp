// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';

/// Тонкий разделитель (1dp) цвета границы темы.
///
/// Экраны: Аудит (хронология ревизий), детали операций/активов, списки
/// Настроек и Ещё.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0, this.endIndent = 0});

  final double indent, endIndent;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: Divider(
        indent: indent,
        endIndent: endIndent,
        theme: const DividerTheme(height: 1),
      ),
    );
  }
}
