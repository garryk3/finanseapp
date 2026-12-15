// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';

/// Диалог с доступным title, контентом и действиями. При узком экране
/// действия переносятся без overflow (Wrap с runSpacing).
///
/// Экраны: выбор периода Аналитики, информационные диалоги О приложении,
/// все подтверждения через [AppConfirmDialog].
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const <Widget>[],
    this.scrollable = false,
  });

  final Widget? title, content;
  final List<Widget> actions;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final Widget? contentValue = content;
    final Widget? contentWidget = contentValue == null
        ? null
        : Flexible(
            child: scrollable
                ? SingleChildScrollView(child: contentValue)
                : contentValue,
          );
    return AppShadcnLocalTheme(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: ColoredBox(
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: title,
                  ),
                if (contentWidget != null) contentWidget,
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Показывает [AppDialog]; [barrierDismissible] = false только для
/// blocking-сценариев (import/restart).
///
/// Маршрут — `RawDialogRoute` из `flutter/widgets`: системный BACK,
/// `PopScope` (blocking-сценарии) и `Navigator.pop` внутри контента работают
/// как с прежним material-диалогом, а поверхность рисует [AppDialog].
///
/// [anchorLeft] — глобальная x-координата левого края поля-триггера:
/// диалог выравнивается левым краем по полю (22.50), иначе — по центру
/// окна. Вертикальное центрирование и барьер не меняются.
///
/// Экраны: см. [AppDialog], [AppConfirmDialog], Настройки (import).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double? anchorLeft,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    _AppDialogRoute<T>(
      builder: builder,
      barrierDismissible: barrierDismissible,
      anchorLeft: anchorLeft,
      barrierLabel: Localizations.of<AppLocalizations>(
        context,
        AppLocalizations,
      )?.commonDismiss,
    ),
  );
}

class _AppDialogRoute<T> extends RawDialogRoute<T> {
  /// Глобальная x-координата левого края поля-триггера (22.50).
  final double? anchorLeft;

  _AppDialogRoute({
    required WidgetBuilder builder,
    required bool barrierDismissible,
    required String? barrierLabel,
    this.anchorLeft,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) =>
             _AppDialogPage(builder: builder, anchorLeft: anchorLeft),
         barrierDismissible: barrierDismissible,
         barrierLabel: barrierLabel,
         // Прежний material-скрим диалога: 54% чёрного.
         barrierColor: const Color(0x8A000000),
         transitionDuration: const Duration(milliseconds: 200),
         transitionBuilder: (context, animation, secondaryAnimation, child) =>
             FadeTransition(
               opacity: CurvedAnimation(
                 parent: animation,
                 curve: Curves.easeOut,
                 reverseCurve: Curves.easeIn,
               ),
               child: child,
             ),
       );
}

/// Рамка диалога: системные insets, ограничение ширины и высоты.
class _AppDialogPage extends StatelessWidget {
  const _AppDialogPage({required this.builder, this.anchorLeft});

  final WidgetBuilder builder;

  /// Глобальная x-координата левого края поля-триггера (22.50);
  /// null — центрирование по окну.
  final double? anchorLeft;

  static const double _maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context);
    final anchor = anchorLeft;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg)
            .add(EdgeInsets.only(bottom: insets.bottom)),
        child: anchor == null
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Builder(builder: builder),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  // Левый край диалога — по левому краю поля, но не
                  // дальше правого экранного отступа (22.50).
                  final maxLeft = constraints.maxWidth - _maxWidth;
                  final left = maxLeft <= 0
                      ? 0.0
                      : (anchor - AppSpacing.lg).clamp(0.0, maxLeft);
                  return Stack(
                    children: [
                      Positioned(
                        left: left,
                        top: 0,
                        bottom: 0,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _maxWidth,
                            ),
                            child: Builder(builder: builder),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
