// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:flutter/widgets.dart';

/// Общий контроллер scroll-hide/reveal для [AppScrollAwareSection]: копит
/// вертикальное смещение и переключает видимость шапки при скролле
/// вниз/вверх; у верха списка шапка видима.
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

/// Высота зарезервированного места шапки (26.5): scroll-aware шапка лежит
/// overlay-слоем поверх скролла, а её место добавляется верхним отступом
/// внутрь прокручиваемого контента ([AppListView] читает это значение) и
/// уезжает вместе с контентом.
class AppScrollAwareHeaderExtent extends InheritedWidget {
  const AppScrollAwareHeaderExtent({
    super.key,
    required this.height,
    required super.child,
  });

  final double height;

  static double maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AppScrollAwareHeaderExtent>()
          ?.height ??
      0;

  @override
  bool updateShouldNotify(AppScrollAwareHeaderExtent oldWidget) =>
      height != oldWidget.height;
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

/// Overlay-шапка (табы/фильтры/кнопки): лежит поверх скролла, уезжает вверх
/// при скролле вниз и возвращается при скролле вверх (24.9, 26.5).
///
/// Управляется [controller]. При [forceVisible] (фокус/раскрытая панель)
/// блок всегда видим. Скрытая шапка вне семантики и не ловит тапы; при
/// `MediaQuery.disableAnimations` анимация отключается. Место шапки в
/// скроллируемом контенте резервирует [AppScrollAwareSection] через
/// [AppScrollAwareHeaderExtent] — у скрытой шапки нет фиксированной пустой
/// полосы над списком.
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
            child: FractionalTranslation(
              translation: Offset(0, factor - 1),
              child: child,
            ),
          ),
          // Дерево шапки не пересоздаётся при show/forceVisible: поле поиска
          // и фокус сохраняются между кадрами; высота содержимого (раскрытие
          // панели фильтров) не анимируется самой обёрткой. Непрозрачная
          // подложка не даёт строкам списка просвечивать под overlay-шапкой.
          child: ColoredBox(
            color: AppTheme.of(context).colorScheme.surface,
            child: Semantics(
              hidden: !show,
              child: ExcludeSemantics(
                excluding: !show,
                child: IgnorePointer(ignoring: !show, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Верхний отступ под overlay-шапку для не-скроллируемых состояний
/// (loading/error/empty): берёт измеренную высоту шапки из
/// [AppScrollAwareHeaderExtent], чтобы шапка не перекрывала контент.
class AppScrollAwarePadded extends StatelessWidget {
  const AppScrollAwarePadded({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppScrollAwareHeaderExtent.maybeOf(context),
      ),
      child: child,
    );
  }
}

/// Самодостаточная обёртка «overlay-шапка + скроллируемое содержимое» для
/// экранов с одним header-слотом (24.9, 26.5): шапка живёт в [Stack] поверх
/// [child], а её измеренная высота передаётся внутрь скролла
/// ([AppScrollAwareHeaderExtent]) как верхний отступ — место шапки
/// прокручивается вместе с контентом.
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
  final GlobalKey _headerKey = GlobalKey();
  double _headerHeight = 0;

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _headerKey.currentContext?.findRenderObject() as RenderBox?;
      final height = box?.size.height ?? 0;
      if ((height - _headerHeight).abs() > 0.5) {
        setState(() => _headerHeight = height);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _scheduleMeasure();
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        _scheduleMeasure();
        return true;
      },
      child: AppScrollAwareArea(
        forceVisible: widget.forceVisible,
        builder: (context, scroll) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AppScrollAwareHeaderExtent(
              height: _headerHeight,
              child: widget.child,
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AppScrollAwareHeader(
                controller: scroll,
                forceVisible: widget.forceVisible,
                child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(key: _headerKey, child: widget.header),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
