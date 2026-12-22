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
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final bool enabled;

  /// Выбранная/активная строка: фон `secondaryContainer` и семантика
  /// `selected` (23.7).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final BorderRadius radius = borderRadius ?? AppRadii.card;
    final callback = (onTap == null || !enabled) ? null : onTap;
    final Widget ink = callback == null
        ? (selected
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: radius,
                  ),
                  child: child,
                )
              : child)
        : AppShadcnLocalTheme(
            child: Clickable(
              onPressed: callback,
              decoration: WidgetStateProperty.resolveWith<Decoration?>((
                states,
              ) {
                final bool pressed = states.contains(WidgetState.pressed);
                final bool hovered = states.contains(WidgetState.hovered);
                final bool focused = states.contains(WidgetState.focused);
                final bool active = pressed || hovered || focused;
                final overlay = scheme.onSurface.withValues(
                  alpha: pressed
                      ? 0.12
                      : hovered
                      ? 0.04
                      : 0.08,
                );
                if (selected) {
                  return BoxDecoration(
                    color: active
                        ? Color.alphaBlend(overlay, scheme.secondaryContainer)
                        : scheme.secondaryContainer,
                    borderRadius: radius,
                  );
                }
                if (!active) return null;
                return BoxDecoration(color: overlay, borderRadius: radius);
              }),
              child: child,
            ),
          );
    if (semanticLabel == null && !selected) return ink;
    return Semantics(
      label: semanticLabel,
      button: semanticLabel != null,
      enabled: semanticLabel != null ? enabled : null,
      selected: selected ? true : null,
      child: ink,
    );
  }
}
