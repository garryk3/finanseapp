import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Кнопка главного действия экрана (shadcn `PrimaryButton` вместо material
/// FAB: у shadcn FAB нет, а material-вариант давал общий heroTag и падал
/// на push корневых форм при нескольких FAB в IndexedStack shell — 22.9).
/// Позиционирует `AppScaffold`. С [label] — с подписью. [pending]
/// блокирует повторный tap.
///
/// Экраны: главное добавление — Операции (доход/расход), Активы
/// (счёт/инвестиция/квартира), Цели (цель).
class AppFloatingActionButton extends StatelessWidget {
  const AppFloatingActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.label,
    this.onPressed,
    this.pending = false,
    this.pendingLabel = 'Выполняется',
  });

  final IconData icon;
  final String tooltip;
  final String? label;
  final VoidCallback? onPressed;
  final bool pending;

  /// Семантический статус pending — переопределяется feature (l10n).
  final String pendingLabel;

  @override
  Widget build(BuildContext context) {
    final callback = (onPressed == null || pending) ? null : onPressed;
    final scheme = AppTheme.of(context).colorScheme;
    final effectiveIcon = pending
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.onPrimary,
            ),
          )
        : AppIcon(icon);
    final button = label == null
        ? PrimaryButton(
            onPressed: callback,
            density: ButtonDensity.icon,
            child: effectiveIcon,
          )
        : PrimaryButton(
            onPressed: callback,
            leading: effectiveIcon,
            child: AppText(label!),
          );
    return Semantics(
      label: tooltip,
      button: true,
      enabled: callback != null,
      value: pending ? pendingLabel : null,
      // FAB у нижнего края: плашка — над кнопкой, иначе ей не хватает
      // места снизу и она заезжает на соседние блоки (22.11).
      child: AppTooltip(message: tooltip, preferBelow: false, child: button),
    );
  }
}
