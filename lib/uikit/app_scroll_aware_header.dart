// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:flutter/widgets.dart';

/// Общий контроллер scroll-hide/reveal для [AppScrollAwareArea] и
/// [AppScrollAwareHeader] (24.9): копит вертикальное смещение и переключает
/// видимость шапки при скролле вниз/вверх; у верха списка шапка видима.
class AppScrollAwareController extends ChangeNotifier {
  AppScrollAwareController({this.threshold = 6});

  /// Порог накопленного вертикального смещения для переключения.
  final double threshold;

  bool _visible = true;
  bool _forced = false;
  double _accumulated = 0;

  bool get visible => _visible;

  /// Пока шапка удерживается forceVisible (фокус/раскрытая панель), скролл
  /// не должен менять скрытое состояние: после снятия force у верха/панели
  /// шапка остаётся видимой (24.16).
  void force(bool value) {
    if (_forced == value) return;
    _forced = value;
    if (_forced) {
      _accumulated = 0;
      _visible = true;
    }
  }

  void show() {
    _accumulated = 0;
    if (_visible) return;
    _visible = true;
    notifyListeners();
  }

  void hide() {
    _accumulated = 0;
    if (!_visible) return;
    _visible = false;
    notifyListeners();
  }

  bool handleNotification(ScrollNotification notification) {
    if (_forced) return false;
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      final delta = notification.scrollDelta ?? 0;
      if (metrics.extentBefore <= 0.5) {
        show();
        return false;
      }
      if (delta == 0) return false;
      _accumulated += delta;
      if (_accumulated >= threshold) {
        hide();
      } else if (_accumulated <= -threshold) {
        show();
      }
    } else if (notification is ScrollEndNotification) {
      _accumulated = 0;
    }
    return false;
  }
}

/// Область экрана, чьи вертикальные скроллы управляют [AppScrollAwareHeader]:
/// передаёт контроллер в [builder] и слушает уведомления потомков. Горизонтальные
/// скроллы/карусели игнорируются.
class AppScrollAwareArea extends StatefulWidget {
  const AppScrollAwareArea({
    super.key,
    required this.builder,
    this.forceVisible = false,
  });

  final Widget Function(BuildContext context, AppScrollAwareController scroll)
  builder;

  /// Внешний forceVisible (раскрытая панель фильтров): скроллы панели/списка
  /// не скрывают шапку и не оставляют её скрытой после снятия force.
  final bool forceVisible;

  @override
  State<AppScrollAwareArea> createState() => _AppScrollAwareAreaState();
}

class _AppScrollAwareAreaState extends State<AppScrollAwareArea> {
  final AppScrollAwareController _scroll = AppScrollAwareController();

  @override
  void initState() {
    super.initState();
    _scroll.force(widget.forceVisible);
  }

  @override
  void didUpdateWidget(covariant AppScrollAwareArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scroll.force(widget.forceVisible);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _scroll.handleNotification,
      child: Builder(builder: (context) => widget.builder(context, _scroll)),
    );
  }
}

/// Закреплённый над скроллом блок (табы/фильтры/кнопки), который уезжает
/// вверх при скролле вниз и возвращается при скролле вверх (24.9).
///
/// Управляется [controller] из [AppScrollAwareArea]. При [forceVisible]
/// (фокус/раскрытая панель/поиск) блок всегда видим. Скрытый блок уезжает
/// вверх внутри своей области, НО занимает прежнюю высоту (25.4): вьюпорт
/// списка не меняет размер, и scroll offset/контент не скачут при
/// скрытии/появлении. Вне семантики и не ловит тапы; при
/// `MediaQuery.disableAnimations` анимация отключается.
class AppScrollAwareHeader extends StatelessWidget {
  const AppScrollAwareHeader({
    super.key,
    required this.controller,
    required this.child,
    this.forceVisible = false,
  });

  final AppScrollAwareController controller;
  final Widget child;
  final bool forceVisible;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final show = forceVisible || controller.visible;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 1, end: show ? 1 : 0),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          builder: (context, factor, child) => ClipRect(
            // Высота шапки сохраняется в layout (без heightFactor): иначе
            // скрытие/появление схлопывало/разворачивало область и скролл
            // прыгал. Визуально содержимое уезжает вверх и обрезается.
            child: FractionalTranslation(
              translation: Offset(0, factor - 1),
              child: child,
            ),
          ),
          // Дерево шапки не пересоздаётся при show/forceVisible: поле поиска
          // и фокус сохраняются между кадрами; высота содержимого (раскрытие
          // панели фильтров) не анимируется самой обёрткой.
          child: Semantics(
            hidden: !show,
            child: ExcludeSemantics(
              excluding: !show,
              child: IgnorePointer(ignoring: !show, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// Самодостаточная обёртка «закреплённый блок + скроллируемое содержимое»
/// для экранов с одним header-слотом (24.9): слушает вертикальные скроллы
/// [child] сама и прячет/возвращает [header]. Для раздельных слотов (табы
/// снаружи, фильтры внутри builder'а) — [AppScrollAwareArea] + [AppScrollAwareHeader].
class AppScrollAwareSection extends StatefulWidget {
  const AppScrollAwareSection({
    super.key,
    required this.header,
    required this.child,
    this.forceVisible = false,
  });

  final Widget header;
  final Widget child;
  final bool forceVisible;

  @override
  State<AppScrollAwareSection> createState() => _AppScrollAwareSectionState();
}

class _AppScrollAwareSectionState extends State<AppScrollAwareSection> {
  @override
  Widget build(BuildContext context) {
    return AppScrollAwareArea(
      forceVisible: widget.forceVisible,
      builder: (context, scroll) => Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppScrollAwareHeader(
            controller: scroll,
            forceVisible: widget.forceVisible,
            child: widget.header,
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
