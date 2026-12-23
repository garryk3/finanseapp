import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Shell пяти primary-разделов: нижний бар всегда внизу на любой ширине
/// (24.1), слева ничего не размещается; контент уходит под прозрачный бар.
class ShellScreen extends StatelessWidget {
  const ShellScreen({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;
  final List<AppNavigationDestination> destinations;

  void _select(int index) {
    navigationShell.goBranch(
      index,
      // Повторный tap по текущему разделу возвращает на его root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavigationBar(
        destinations: destinations,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _select,
      ),
    );
  }
}
