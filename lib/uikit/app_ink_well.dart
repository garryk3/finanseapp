// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';

/// Hover/focus-подсветка на tap-области без собственной заливки:
/// shadcn `Clickable` рисует состояние в своей decoration, поэтому подсветка
/// не выходит за скругления. Disabled не даёт callback и подсветки.
///
/// Экраны: кликабельные области карточек без собственного onTap — quick
/// actions Dashboard, backup tiles Настроек, детали операций.
class AppInkWell extends StatelessWidget {
  const AppInkWell({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.semanticLabel,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final BorderRadius radius = borderRadius ?? AppRadii.card;
    final callback = (onTap == null || !enabled) ? null : onTap;
    final Widget ink = callback == null
        ? child
        : AppShadcnLocalTheme(
            child: Clickable(
              onPressed: callback,
              decoration: WidgetStateProperty.resolveWith<Decoration?>((
                states,
              ) {
                final bool hovered = states.contains(WidgetState.hovered);
                final bool focused = states.contains(WidgetState.focused);
                if (!hovered && !focused) return null;
                return BoxDecoration(
                  color: scheme.onSurface.withValues(
                    alpha: hovered ? 0.04 : 0.08,
                  ),
                  borderRadius: radius,
                );
              }),
              child: child,
            ),
          );
    return semanticLabel == null
        ? ink
        : Semantics(
            label: semanticLabel,
            button: true,
            enabled: enabled,
            child: ink,
          );
  }
}
