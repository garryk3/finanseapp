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
          // Клампинг масштаба зависит только от ширины, не от выбранного
          // пункта: геометрия бара одинакова в любом состоянии (23.6).
          final maxScale = constraints.maxWidth < 340 ? 1.0 : 1.1;
          final tokens = AppTheme.of(context);
          final textTheme = tokens.textTheme;
          return MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxScale,
            child: Builder(
              builder: (context) {
                // Общий коэффициент ужатия подписей: измеряем самую широкую
                // подпись при текущем масштабе и даём всем одинаковую ширину
                // внутри FittedBox, чтобы «Цели»/«Ещё» не оставались крупнее
                // «Главной»/«Операций» (design review M3).
                final scaler = MediaQuery.textScalerOf(context);
                final direction = Directionality.of(context);
                var maxLabelWidth = 0.0;
                for (final destination in destinations) {
                  final painter = TextPainter(
                    text: TextSpan(
                      text: destination.label,
                      style: textTheme.bodySmall,
                    ),
                    maxLines: 1,
                    textDirection: direction,
                    textScaler: scaler,
                  )..layout();
                  if (painter.width > maxLabelWidth) {
                    maxLabelWidth = painter.width;
                  }
                  painter.dispose();
                }
                return NavigationBar(
                  // Равные слоты через Expanded ниже; alignment не влияет на
                  // геометрию, но оставляем равномерное распределение (22.14).
                  alignment: NavigationBarAlignment.spaceEvenly,
                  selectedKey: ValueKey<int>(selectedIndex),
                  // Подписи всегда у всех пунктов: переключение labelType при
                  // выборе меняло ширину и высоту пунктов и заставляло их
                  // «скакать» (23.6).
                  labelType: NavigationLabelType.all,
                  onSelected: (key) {
                    if (key is ValueKey<int>) onDestinationSelected(key.value);
                  },
                  children: <Widget>[
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: NavigationItem(
                          key: ValueKey<int>(i),
                          // style и selectedStyle совпадают по размерам и
                          // padding; без заливки контейнера (22.59) активный
                          // пункт выделяется только цветом/иконкой.
                          style: const ButtonStyle.ghost(
                            density: ButtonDensity.icon,
                          ),
                          selectedStyle: const ButtonStyle.ghost(
                            density: ButtonDensity.icon,
                          ),
                          // Без marquee-анимации: подпись масштабируется в слот.
                          overflow: NavigationOverflow.ellipsis,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: maxLabelWidth > 0 ? maxLabelWidth : null,
                              child: AppText(
                                destinations[i].label,
                                style: textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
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
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
