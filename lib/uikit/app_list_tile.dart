// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Стандартный list tile: title (обязателен), subtitle, leading/trailing.
/// Вся область — один tap target ≥48dp; trailing-элементы сохраняют
/// собственные targets. Hover/focus — в форме строки (радиус `AppRadii.md`).
///
/// Экраны: Ещё, Настройки, Валюты, Справочники (банки/брокеры, категории),
/// Аудит, детали операций (связанные записи).
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.semanticLabel,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final String? semanticLabel;

  /// Выбранная/активная строка: фон `secondaryContainer` и семантика
  /// `selected` (23.7).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final bool excludeChildren = semanticLabel != null;
    final Widget titleWidget = _orExcluded(
      excludeChildren,
      AppText(
        title,
        style: textTheme.bodyLarge,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
      ),
    );
    final Widget? subtitleWidget = subtitle == null
        ? null
        : _orExcluded(
            excludeChildren,
            AppText(
              subtitle!,
              style: textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          );
    final Widget? leadingWidget = leading == null
        ? null
        : _orExcluded(excludeChildren, leading!);
    final callback = (onTap == null || !enabled) ? null : onTap;
    Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Basic(
        leading: leadingWidget,
        title: titleWidget,
        subtitle: subtitleWidget,
        trailing: trailing,
        theme: const BasicTheme(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.listTileVertical,
          ),
          contentSpacing: AppSpacing.md,
          titleSpacing: AppSpacing.xxs,
          // Дефолт Basic — topCenter/topLeft: иконка прибита к верху строки,
          // а заголовок центрируется колонкой (22.12). Центрируем края
          // по вертикали на одну ось с текстом.
          leadingAlignment: Alignment.centerLeft,
          trailingAlignment: Alignment.centerRight,
        ),
      ),
    );
    if (!enabled) {
      content = Opacity(opacity: 0.5, child: content);
    }
    content = AppShadcnLocalTheme(child: content);
    if (callback != null) {
      content = AppShadcnLocalTheme(
        child: Clickable(
          onPressed: callback,
          decoration: WidgetStateProperty.resolveWith<Decoration?>((states) {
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
                borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
              );
            }
            if (!active) return null;
            return BoxDecoration(
              color: overlay,
              borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
            );
          }),
          child: content,
        ),
      );
    } else if (selected) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
        ),
        child: content,
      );
    }
    if (semanticLabel == null && !selected) return content;
    return Semantics(
      container: true,
      label: semanticLabel,
      selected: selected ? true : null,
      child: content,
    );
  }
}

Widget _orExcluded(bool exclude, Widget child) =>
    exclude ? ExcludeSemantics(child: child) : child;
