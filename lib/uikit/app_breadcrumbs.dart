// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Пункт хлебных крошек: подпись и необязательный переход по предку.
/// Последний пункт (текущий экран) — без [onTap].
class AppBreadcrumbItem {
  const AppBreadcrumbItem({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;
}

/// Хлебные крошки внутреннего экрана (22.14): корень раздела › … › текущий
/// экран. Предки кликабельны, последний пункт — текущий (не кликабелен,
/// акцентный цвет). Разделитель — chevron-right.
///
/// Экраны: детали актива (Активы › имя), детали цели (Цели › имя),
/// детали операции (Операции › название).
class AppBreadcrumbs extends StatelessWidget {
  const AppBreadcrumbs({super.key, required this.items});

  final List<AppBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final tokens = AppTheme.of(context);
    final scheme = tokens.colorScheme;
    final style = tokens.textTheme.bodySmall;
    return AppShadcnLocalTheme(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: AppIcon(
                  LucideIcons.chevronRight,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (items[i].onTap != null && i < items.length - 1)
              // Длинное имя промежуточного пункта тоже обрезается, а не
              // раздувает Row за экран (22.80).
              Flexible(
                child: Clickable(
                  onPressed: items[i].onTap,
                  padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                    EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  ),
                  // Тап-цель предка — не ниже контракта 48dp (22.29):
                  // minHeight форсит высоту, Align с факторами 1.0 не даёт
                  // неограниченной ширине Row увести размер в бесконечность.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: AppText(
                        items[i].label,
                        style: style.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        semanticsLabel: items[i].label,
                      ),
                    ),
                  ),
                ),
              )
            else
              // Последний пункт — в Flexible: длинное имя обрезается
              // ellipsis в доступной ширине, полная подпись — в семантике.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  child: AppText(
                    items[i].label,
                    style: style.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    semanticsLabel: items[i].label,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
