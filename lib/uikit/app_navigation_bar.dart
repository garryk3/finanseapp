import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Destination адаптивной навигации (label + icon, опционально selectedIcon).
class AppNavigationDestination {
  const AppNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

/// Нижняя навигация для узких экранов (<600dp, compact).
///
/// Экраны: адаптивный shell — пять root-разделов (Главная, Операции,
/// Активы, Цели, Ещё); подключается в задаче 3.5.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(selectedIndex >= 0);

  final List<AppNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    assert(selectedIndex < destinations.length);
    // Под material-`MaterialApp` в тестах shadcn-темы может не быть —
    // локальная обёртка ставит её точечно; под `ShadcnApp` проходит насквозь.
    return AppShadcnLocalTheme(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
          // При увеличенном шрифте подпись оставляем только у выбранного
          // раздела, а на 320dp дополнительно ограничиваем масштаб до 1.0,
          // чтобы даже «Операции» оставались в одну строку.
          final compact = textScale > 1.15;
          final maxScale = constraints.maxWidth < 340 ? 1.0 : 1.1;
          final tokens = AppTheme.of(context);
          final textTheme = tokens.textTheme;
          return MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxScale,
            child: NavigationBar(
              // Равномерное распределение по ширине (22.14): без alignment
              // shadcn берёт start — пункты жались к левому краю.
              alignment: NavigationBarAlignment.spaceEvenly,
              selectedKey: ValueKey<int>(selectedIndex),
              labelType: compact
                  ? NavigationLabelType.selected
                  : NavigationLabelType.all,
              onSelected: (key) {
                if (key is ValueKey<int>) onDestinationSelected(key.value);
              },
              children: <Widget>[
                for (var i = 0; i < destinations.length; i++)
                  NavigationItem(
                    key: ValueKey<int>(i),
                    // Без заливки контейнера (22.59): активный пункт
                    // выделяется цветом иконки, а не «пилюлей» вокруг.
                    selectedStyle: const ButtonStyle.ghost(
                      density: ButtonDensity.icon,
                    ),
                    label: AppText(
                      destinations[i].label,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    child: AppIcon(
                      i == selectedIndex
                          ? (destinations[i].selectedIcon ??
                                destinations[i].icon)
                          : destinations[i].icon,
                      color: i == selectedIndex
                          ? tokens.colorScheme.primary
                          : null,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
