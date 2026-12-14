// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';

/// Tooltip для элементов, чей смысл иначе неочевиден (icon-only действия).
///
/// Поверхность — shadcn [TooltipContainer], показ/скрытие — на
/// `RawTooltip` из `flutter/widgets`: он же отдаёт семантический tooltip
/// (TalkBack) и остаётся находкой `find.byTooltip` в тестах.
///
/// Экраны: все экраны — trailing-действия тайлов, маркеры графиков,
/// пояснения курсоров/иконок в деталях операций.
class AppTooltip extends StatelessWidget {
  const AppTooltip({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawTooltip(
      semanticsTooltip: message,
      tooltipBuilder: (context, animation) => FadeTransition(
        opacity: animation,
        child: AppShadcnLocalTheme(
          child: TooltipContainer(child: Text(message)),
        ),
      ),
      child: child,
    );
  }
}
