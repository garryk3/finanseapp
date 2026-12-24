// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:ui' as ui;

import 'package:finanseapp/app/theme/app_color_scheme.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Destination навигации (label + icon, опционально selectedIcon).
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

/// Нижняя навигация — всегда внизу экрана на любой ширине (24.1).
///
/// Узкая плавающая «пилюля» с горизонтальными отступами от краёв и
/// полупрозрачным blur-фоном: контент под ней просвечивает, иконки читаются
/// в обеих темах. Подписей под иконками нет — смысл пункта доступен в
/// тултипе и Semantics (TalkBack). Активный пункт выделяется цветом иконки
/// (primary), а не заливкой контейнера (22.59).
///
/// Экраны: адаптивный shell — шесть root-разделов (Главная, Операции,
/// Активы, Аналитика, Цели, Ещё).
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

  /// Высота визуальной «пилюли» (без SafeArea и нижнего зазора).
  static const double height = 56;

  /// Максимальная ширина бара на широких экранах (не растягивается).
  static const double maxWidth = 480;

  /// Горизонтальный отступ «пилюли» от краёв экрана.
  static const double horizontalMargin = AppSpacing.md;

  /// Нижний зазор между «пилюлей» и SafeArea/краем экрана.
  static const double bottomMargin = AppSpacing.xs;

  /// Прозрачность фона бара (контент под ним остаётся виден).
  static const double backgroundOpacity = 0.78;

  /// Sigma blur-фона.
  static const double blurSigma = 18;

  @override
  Widget build(BuildContext context) {
    assert(selectedIndex < destinations.length);
    final tokens = AppTheme.of(context);
    final scheme = tokens.colorScheme;
    // Под material-`MaterialApp` в тестах shadcn-темы может не быть —
    // локальная обёртка ставит её точечно; под `ShadcnApp` проходит насквозь.
    return AppShadcnLocalTheme(
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: bottomMargin),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: horizontalMargin),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxWidth),
              child: SizedBox(
                width: double.infinity,
                height: height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadii.pill),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: scheme.shadow.withValues(alpha: 0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadii.pill),
                    ),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(
                        sigmaX: blurSigma,
                        sigmaY: blurSigma,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(
                            alpha: backgroundOpacity,
                          ),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppRadii.pill),
                          ),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: NavigationBar(
                          alignment: NavigationBarAlignment.spaceEvenly,
                          selectedKey: ValueKey<int>(selectedIndex),
                          labelType: NavigationLabelType.none,
                          // Только вертикальный padding: на 320dp шесть
                          // пунктов получают ровно 48dp ширины хи-зоны.
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxs,
                          ),
                          // Фон «пилюли» задаёт DecoratedBox выше:
                          // NavigationBar должен быть прозрачным.
                          backgroundColor: scheme.surface.withValues(alpha: 0),
                          onSelected: (key) {
                            if (key is ValueKey<int>) {
                              onDestinationSelected(key.value);
                            }
                          },
                          children: <Widget>[
                            for (var i = 0; i < destinations.length; i++)
                              Expanded(child: _item(context, i, scheme)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, AppColorScheme scheme) {
    final destination = destinations[index];
    final selected = index == selectedIndex;
    final icon = AppIcon(
      selected
          ? (destination.selectedIcon ?? destination.icon)
          : destination.icon,
      color: selected ? scheme.primary : scheme.onSurfaceVariant,
    );
    // Пункт без какой-либо подсветки фона (24.1): ghost-hover shadcn
    // рисовал скругление radiusMd и обрезался по «пилюле» бара. Прозрачный
    // decoration во всех состояниях оставляет только цвет иконки; focus
    // outline сохраняется для клавиатуры и берёт радиус «пилюли».
    AbstractButtonStyle noHighlight(AbstractButtonStyle base) => base.copyWith(
      decoration: (context, states, decoration) => BoxDecoration(
        color: scheme.surface.withValues(alpha: 0),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.pill)),
      ),
    );
    return AppTooltip(
      message: destination.label,
      preferBelow: false,
      child: Semantics(
        container: true,
        label: destination.label,
        button: true,
        selected: selected,
        child: NavigationItem(
          key: ValueKey<int>(index),
          // Иконка по центру высоты пункта: без alignment дочерний контент
          // прижимался к верху, и нижний отступ был больше верхнего (24.1).
          alignment: Alignment.center,
          // style и selectedStyle совпадают по геометрии; без заливки
          // контейнера (22.59) активный пункт выделяется только иконкой.
          style: noHighlight(
            const ButtonStyle.ghost(density: ButtonDensity.icon),
          ),
          selectedStyle: noHighlight(
            const ButtonStyle.ghost(density: ButtonDensity.icon),
          ),
          child: icon,
        ),
      ),
    );
  }
}
