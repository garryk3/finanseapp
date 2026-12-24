import 'package:finanseapp/uikit/app_navigation_back_scope.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Shell пяти primary-разделов: нижний бар всегда внизу на любой ширине
/// (24.1), слева ничего не размещается; контент уходит под прозрачный бар.
/// Хранит историю переходов между ветками (24.15): корневая страница ветки
/// показывает стрелку «назад» к предыдущему экрану/ветке.
class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;
  final List<AppNavigationDestination> destinations;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  final List<int> _history = [];
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.navigationShell.currentIndex;
  }

  @override
  void didUpdateWidget(covariant ShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.navigationShell.currentIndex;
    if (next != _currentIndex) {
      _history.add(_currentIndex);
      _currentIndex = next;
    }
  }

  void _select(int index) {
    // Явный tap по «Главной» всегда ведёт на корень её ветки (27.1):
    // не восстанавливаем сохранённое состояние ветки и не оставляем историю
    // предыдущего раздела, иначе на Главной появляется стрелка «назад» и
    // предыдущий экран может вернуться вместо неё.
    if (index == 0) {
      _history.clear();
      setState(() => _currentIndex = 0);
      widget.navigationShell.goBranch(0, initialLocation: true);
      return;
    }
    widget.navigationShell.goBranch(
      index,
      // Повторный tap по текущему разделу возвращает на его root.
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _back() {
    if (_history.isEmpty) return;
    final target = _history.removeLast();
    setState(() => _currentIndex = target);
    widget.navigationShell.goBranch(target, initialLocation: false);
  }

  @override
  Widget build(BuildContext context) {
    return AppNavigationBackScope(
      onBack: _history.isEmpty ? null : _back,
      child: PopScope(
        canPop: _history.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _history.isNotEmpty) _back();
        },
        child: AppScaffold(
          body: widget.navigationShell,
          bottomNavigationBar: AppNavigationBar(
            destinations: widget.destinations,
            selectedIndex: widget.navigationShell.currentIndex,
            onDestinationSelected: _select,
          ),
        ),
      ),
    );
  }
}
