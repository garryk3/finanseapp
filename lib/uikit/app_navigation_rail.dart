import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Боковая навигация для средних/широких экранов (>=600dp, fold/планшет).
///
/// Экраны: адаптивный shell — те же пять root-разделов, что у
/// [AppNavigationBar]; подключается в задаче 3.5.
class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
  }) : assert(selectedIndex >= 0);

  final List<AppNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    assert(selectedIndex < destinations.length);
    final textTheme = AppTheme.of(context).textTheme;
    // Под material-`MaterialApp` в тестах shadcn-темы может не быть —
    // локальная обёртка ставит её точечно; под `ShadcnApp` проходит насквозь.
    return AppShadcnLocalTheme(
      child: NavigationRail(
        // Пункты от верхнего края (22.14), а не по центру высоты.
        alignment: NavigationRailAlignment.start,
        expanded: extended,
        selectedKey: ValueKey<int>(selectedIndex),
        labelType: extended
            ? NavigationLabelType.none
            : NavigationLabelType.all,
        onSelected: (key) {
          if (key is ValueKey<int>) onDestinationSelected(key.value);
        },
        children: <Widget>[
          for (var i = 0; i < destinations.length; i++)
            NavigationItem(
              key: ValueKey<int>(i),
              label: AppText(
                destinations[i].label,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              child: AppIcon(
                i == selectedIndex
                    ? (destinations[i].selectedIcon ?? destinations[i].icon)
                    : destinations[i].icon,
              ),
            ),
        ],
      ),
    );
  }
}
