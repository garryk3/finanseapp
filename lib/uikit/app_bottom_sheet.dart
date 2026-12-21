// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Модальный bottom sheet с закруглением 24 сверху и опциональным заголовком.
/// Учитывает системные insets.
///
/// Экраны: выбор счёта/категории/актива из длинных списков — формы операций
/// и денежного потока, фильтры Операций, связанные записи.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.padding,
  });

  final Widget child;
  final String? title;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: AppText(
                  title!,
                  style: textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Flexible(
              child: Padding(
                padding:
                    padding ??
                    const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Показывает [AppBottomSheet] (по умолчанию на весь экран по высоте контента
/// с учётом клавиатуры).
///
/// Маршрут — `PopupRoute` из `flutter/widgets`: системный BACK, тап по скриму
/// и `Navigator.pop` внутри шторки работают как с прежним material-листом;
/// поверхность (заливка, скругление сверху, скрим) рисует [_AppSheetSurface].
/// Свайп вниз за drag-handle сверху шторки закрывает её (жест ведёт
/// контроллер маршрута); дополнительно — тап по скриму, BACK и кнопки
/// контента.
///
/// Экраны: см. [AppBottomSheet].
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    _AppSheetRoute<T>(
      builder: builder,
      scrollControlled: isScrollControlled,
      barrierLabel: Localizations.of<AppLocalizations>(
        context,
        AppLocalizations,
      )?.commonDismiss,
    ),
  );
}

class _AppSheetRoute<T> extends PopupRoute<T> {
  _AppSheetRoute({
    required this.builder,
    required this.scrollControlled,
    required String? barrierLabel,
  }) : _barrierLabel = barrierLabel;

  final WidgetBuilder builder;
  final bool scrollControlled;
  final String? _barrierLabel;

  @override
  bool get barrierDismissible => true;

  /// Прежний material-скрим модального листа: 54% чёрного.
  @override
  Color? get barrierColor => const Color(0x8A000000);

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    // Как у material: не scroll-controlled лист занимает не больше 9/16 экрана.
    final double maxHeight = scrollControlled
        ? screenHeight
        : screenHeight * 9 / 16;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SizedBox(
          width: double.infinity,
          child: _AppSheetSurface(
            controller: controller,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: child,
    );
  }
}

/// Поверхность шторки: заливка `surfaceContainerLow`, скругление 24 сверху
/// и drag-handle «пилюля» сверху — свайп вниз за него закрывает шторку.
class _AppSheetSurface extends StatelessWidget {
  const _AppSheetSurface({required this.child, this.controller});

  final Widget child;
  final AnimationController? controller;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    return AppShadcnLocalTheme(
      child: ClipRRect(
        borderRadius: AppRadii.sheetTop,
        child: ColoredBox(
          color: scheme.surfaceContainerLow,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _SheetDragHandle(color: scheme.outline, controller: controller),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ручка перетаскивания шторки: вертикальный жест ведёт контроллер
/// маршрута — при отпускании с достаточной скоростью или сдвиге больше
/// трети высоты шторка закрывается, иначе анимация возвращается.
class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle({required this.color, this.controller});

  final Color color;

  /// Контроллер маршрута шторки (TransitionRoute.controller): свайп ведёт
  /// именно его; `ModalRoute.animation` — ProxyAnimation, каст к
  /// AnimationController падал с TypeError (22.80).
  final AnimationController? controller;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    return GestureDetector(
      key: const ValueKey<String>('appSheetDragHandle'),
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (details) {
        if (controller == null ||
            controller.status == AnimationStatus.reverse) {
          return;
        }
        final height = MediaQuery.sizeOf(context).height;
        controller.value = (controller.value - details.delta.dy / height).clamp(
          0.0,
          1.0,
        );
      },
      onVerticalDragEnd: (details) {
        if (controller == null) return;
        final velocity = details.primaryVelocity ?? 0;
        if (velocity > 700 || controller.value < 2 / 3) {
          Navigator.of(context).pop();
        } else {
          controller.animateTo(
            1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: SizedBox(
        height: 24,
        width: double.infinity,
        child: Center(
          child: Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
        ),
      ),
    );
  }
}
