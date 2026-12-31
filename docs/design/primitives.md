# Primitives: сигнатуры и поведение

Все классы immutable `StatelessWidget`, кроме wrappers, которым действительно нужен State.
`Key? key` доступен у каждого public widget; ниже не повторяется в описании полей.

## 1. Scaffold, text, icon, layout

```dart
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key, required this.body, this.title, this.appBar,
    this.floatingActionButton, this.bottomNavigationBar, this.drawer,
    this.resizeToAvoidBottomInset,
  }) : assert(drawer == null);
  final Widget body;
  final String? title;
  final Widget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final bool? resizeToAvoidBottomInset;
}

class AppTopAppBar extends StatelessWidget {
  const AppTopAppBar({
    super.key, required this.title, this.leading,
    this.actions = const [], this.large = false,
  });
  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final bool large;
}

class AppText extends StatelessWidget {
  const AppText(this.data, {
    super.key, this.style, this.textAlign, this.maxLines,
    this.overflow, this.softWrap, this.semanticsLabel,
  });
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});
  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
}

class AppBox extends StatelessWidget {
  const AppBox({
    super.key, this.child, this.padding, this.margin, this.width, this.height,
    this.color, this.border, this.borderRadius, this.clipBehavior = Clip.none,
  });
  final Widget? child;
  final EdgeInsetsGeometry? padding, margin;
  final double? width, height;
  final Color? color;
  final BoxBorder? border;
  final BorderRadiusGeometry? borderRadius;
  final Clip clipBehavior;
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key, required this.child, this.padding = const EdgeInsets.all(16),
    this.onTap, this.semanticLabel, this.outlined = true,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool outlined;
}

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key, required this.title, this.subtitle, this.leading, this.trailing,
    this.onTap, this.enabled = true, this.semanticLabel,
  });
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final String? semanticLabel;
}

class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key, required this.children,
    this.dividerIndent = AppSpacing.md,
  });
  final List<Widget> children;
  final double dividerIndent;
}

class AppListView extends StatelessWidget {
  const AppListView({
    super.key, required this.children, this.padding, this.shrinkWrap = false,
    this.physics, this.controller,
  }) : itemCount = null, itemBuilder = null;
  const AppListView.builder({
    super.key, required this.itemCount, required this.itemBuilder,
    this.padding, this.controller, this.physics,
  }) : children = null, shrinkWrap = false;
  final List<Widget>? children;
  final int? itemCount;
  final NullableIndexedWidgetBuilder? itemBuilder;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final ScrollController? controller;
}

class AppGridView extends StatelessWidget {
  const AppGridView.builder({
    super.key, required this.itemCount, required this.itemBuilder,
    required this.gridDelegate, this.padding, this.controller,
  });
  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final SliverGridDelegate gridDelegate;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;
}

class AppInkWell extends StatelessWidget {
  const AppInkWell({
    super.key, required this.child, this.onTap, this.borderRadius,
    this.semanticLabel, this.enabled = true,
  });
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final bool enabled;
}

class AppAdaptiveGrid extends StatelessWidget {
  const AppAdaptiveGrid({
    super.key, required this.children, this.maxColumns = 2,
    this.maxWidth = AppSpacing.contentMaxWidth,
  }) : assert(maxColumns >= 1);
  final List<Widget> children;
  final int maxColumns;
  final double maxWidth;
}

class AppInfoGrid extends StatelessWidget {
  const AppInfoGrid({super.key, required this.children});
  final List<Widget> children;
}

class AppRevisionItem {
  const AppRevisionItem({
    required this.title, this.subtitle, this.lines = const <String>[],
  });
  final String title;
  final String? subtitle;
  final List<String> lines;
}

class AppRevisionList extends StatelessWidget {
  const AppRevisionList({
    super.key, required this.items, this.emptyText,
  });
  final List<AppRevisionItem> items;
  final String? emptyText;
}

class AppTapRegion extends StatelessWidget {
  const AppTapRegion({
    super.key, required this.child, this.onTap, this.semanticLabel,
    this.enabled = true,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool enabled;
}

class AppImage extends StatelessWidget {
  const AppImage.asset(this.name, {
    super.key, this.width, this.height, this.fit, this.semanticLabel,
  }) : bytes = null;
  const AppImage.memory(this.bytes, {
    super.key, this.width, this.height, this.fit, this.semanticLabel,
  }) : name = null;
  final String? name;
  final Uint8List? bytes;
  final double? width, height;
  final BoxFit? fit;
  final String? semanticLabel;
}
```

`AppListCard` — группа строк списка в одной `AppCard(padding: EdgeInsets.zero)`
с `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` и разделителями
`AppDivider(indent: dividerIndent, endIndent: dividerIndent)` только между
соседними детьми. Пустой `children` рендерит `SizedBox.shrink()` без карточки,
один ребёнок — без разделителей. Карточка не добавляет собственных подписей,
сохраняет семантику строк в порядке `children` и работает в светлой/тёмной
темах; строки должны сами обеспечивать перенос длинного текста.

```dart
AppListCard(
  children: [
    AppListTile(
      title: 'Профиль',
      leading: const AppIcon(LucideIcons.user),
      onTap: () {},
    ),
    AppListTile(
      title: 'Безопасность',
      leading: const AppIcon(LucideIcons.shield),
      onTap: () {},
    ),
  ],
)
```

`AppListView`/`.builder` — разные constructors, неиспользуемые fields имеют private/default
initialization без `late` crash. AppCard/AppInkWell disabled не дают callback и
hover-подсветки. Decorative AppImage имеет `semanticLabel = null` и
`excludeFromSemantics`; content image обязана получить label. Вместо сырых виджетов
дизайн-систем (`Container`/`InkWell`/`GestureDetector`/`Image` из `package:flutter/`,
`Scaffold`/`Button` из `package:shadcn_flutter/` напрямую) используются эти wrappers.

Каркас — shadcn `Scaffold`: `appBar`/`title` идут в `headers`,
`bottomNavigationBar` — в `footers` с `floatingFooter: true`, FAB — композиция
поверх тела (`Stack` + `Positioned(right: 16, bottom: 16)`), т.к. у shadcn FAB
нет. При плавающем [AppNavigationBar] контент идёт под полупрозрачный бар:
тело получает `MediaQuery` с нулевым нижним inset. Высота бара + SafeArea
доступна как `AppScaffold.bottomNavigationBarInsetOf(context)`, а суммарный
нижний inset контента с запасом под FAB текущей страницы — как
`AppScaffold.bottomContentInsetOf(context)` (25.5). Единый компонент
`AppBottomInset` применяет его одинаково на всех страницах: `AppListView`
автоматически добавляет к собственному нижнему padding (не меньше 24dp), а
`SingleChildScrollView`/фиксированные футеры оборачивают контент виджетом
`AppBottomInset`. Магические `bottom: 88` и ручные вычисления inset в экранах
не нужны.
`drawer` сохранён в сигнатуре для совместимости call-site'ов, но поддерживается
только `null` (assert): слота drawer у shadcn `Scaffold` нет, usages отсутствуют.
Тело оборачивается в `AppShadcnLocalTheme` и `DefaultTextStyle.merge`
(`bodyMedium` из `AppTheme.of`) — shadcn `Scaffold` сам text style не ставит.
`AppTopAppBar` больше не `PreferredSizeWidget` (у shadcn `AppBar` этого контракта
нет); при `leading == null` и запушенной странице (`!route.isFirst` —
стрелка не появляется от одного лишь попапа/диалога поверх корня ветки,
22.44) автоматически появляется кнопка назад (`AppIconButton`,
`LucideIcons.arrowLeft`, tooltip `commonBack`, действие — `maybePop`).

`AppAdaptiveGrid` — единая точка входа адаптивной сетки (DESIGN.md §4): `<600dp`
одна колонка (padding 16, gap 16), `>=600dp` — `maxColumns` равных колонок
(padding 24, gap 24); контент центрируется с ограничением `maxWidth` (по умолчанию
`AppSpacing.contentMaxWidth`). Формы на широких экранах остаются одной колонкой:
`maxColumns: 1, maxWidth: AppSpacing.formMaxWidth`. Реализация на LayoutBuilder
по constraints, не по platform/orientation; приложение зафиксировано в portrait,
адаптивность — по ширине (fold/планшет).

`AppAmountBlur` (D21.4, 26.6) прячет денежный узел рядом точек; маска
повторяет выравнивание исходного текста (`TextAlign.start/end/left/right/
center`, с учётом `Directionality`) и поддерживает явный `textAlign` для
fallback-детей; область исходной суммы и layout при скрытии/показе не
меняются.

`AppNavigationBackScope` (24.15) — inherited-область shell с callback
возврата к предыдущей ветке; `AppTopAppBar` показывает автоматическую стрелку
«назад» на корне ветки, если маршрут не может сделать pop, но история shell
есть (переход из Операций в Активы и т.п.).

`AppEqualHeightRow` (24.13) — два блока в строке с равной высотой, равной
максимальной высоте блока в строке; поддерживает детей с `LayoutBuilder`
(например, `AppAmountBlur` при скрытых суммах), поэтому не использует
`IntrinsicHeight`. При одном блоке занимает всю ширину; используется в группе
«Информация» и целях Главной.

`AppInfoGrid` — информационная карточка-сетка из одной `AppCard(padding:
EdgeInsets.zero)` с переданными ячейками `List<Widget>`. Пустой список
рендерит `SizedBox.shrink()` без карточки. Ширина измеряется `LayoutBuilder`
по фактическим ограничениям контейнера, а не по ширине окна: `<
AppSpacing.twoColumnBreakpoint` (600dp) — одна колонка с горизонтальными
`AppDivider`, `>=` — две равные по высоте колонки в строке (`AppEqualHeightRow`)
с вертикальным разделителем `AppSpacing.dividerThickness` цвета
`outlineVariant`; нечётная последняя ячейка занимает всю ширину строки.
Разделители стоят только между ячейками/строками, после последней не
рисуются. Ячейки задают собственные внутренние отступы; семантика ячеек
сохраняется в порядке чтения (сверху вниз, слева направо). Сетка не добавляет
собственных подписей и работает в светлой/тёмной темах.

```dart
AppInfoGrid(
  children: [
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AppText('Капитал'),
          AppMoneyText('1 250 000,00 ₽'),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [AppText('Доход'), AppMoneyText('120 000,00 ₽')],
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [AppText('Расход'), AppMoneyText('80 500,00 ₽')],
      ),
    ),
  ],
)
```



`AppRevisionList` — append-only список ревизий (`AppRevisionItem`: `title`,
`subtitle`, `lines`) с вертикальным отступом `AppSpacing.sm` у элемента и
`AppDivider` только между соседними элементами. Заголовок — `titleSmall`,
подзаголовок — `bodySmall` цветом `onSurfaceVariant`, строки diff — `bodySmall`
с tabular figures.
Каждый элемент объединён `MergeSemantics`, поэтому заголовок, подзаголовок и
строки читаются по порядку без дублирования. Пустой список показывает
`emptyText` (если задан) стилем `bodySmall`/`onSurfaceVariant` или
`SizedBox.shrink()`. Diff, форматирование даты/денег и локализация готовятся
потребителем.

```dart
AppRevisionList(
  emptyText: 'Ревизий пока нет',
  items: const [
    AppRevisionItem(
      title: 'Ревизия 2 · Изменение',
      subtitle: '31.12.2026 · 10:15',
      lines: ['Сумма: 100,00 ₽ → 120,00 ₽'],
    ),
    AppRevisionItem(
      title: 'Ревизия 1 · Создание',
      subtitle: '30.12.2026 · 09:00',
    ),
  ],
)
```

`AppScrollAwareArea`/`AppScrollAwareHeader`/`AppScrollAwareSection` —
scroll-hide/reveal overlay-шапки фильтров (24.9, 26.5): вертикальный скролл
вниз скрывает блок над списком (сдвиг вверх), скролл вверх возвращает его в
фиксированную позицию сверху; у верха/фокусе/раскрытой панели блок видим
всегда; `AppTopAppBar` не скрывается. `AppScrollAwareSection` кладёт шапку
overlay-слоем (`Stack`) поверх скролла, измеряет её высоту и передаёт внутрь
скролла через `AppScrollAwareHeaderExtent`: `AppListView` добавляет её к
верхнему padding контента, поэтому зарезервированное место уезжает вместе с
контентом (скрытая шапка не оставляет фиксированной пустой полосы и не меняет
вьюпорт/scroll offset). Скрытый блок исключён из семантики и не ловит тапы;
при `MediaQuery.disableAnimations` анимация отключена.

## 2. Buttons и навигация

```dart
enum AppButtonVariant { filled, tonal, outlined, text, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key, required this.label, this.onPressed, this.icon,
    this.variant = AppButtonVariant.filled, this.pending = false,
    this.expanded = false, this.semanticLabel,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool pending, expanded;
  final String? semanticLabel;
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key, required this.icon, required this.tooltip, this.onPressed,
    this.variant = AppButtonVariant.text, this.pending = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool pending;
}

class AppFloatingActionButton extends StatelessWidget {
  const AppFloatingActionButton({
    super.key, required this.icon, required this.tooltip,
    this.label, this.onPressed, this.pending = false,
  });
  final IconData icon;
  final String tooltip;
  final String? label;
  final VoidCallback? onPressed;
  final bool pending;
}

class AppNavigationDestination {
  const AppNavigationDestination({
    required this.label, required this.icon, this.selectedIcon,
  });
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key, required this.destinations, required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(selectedIndex >= 0 && selectedIndex < destinations.length);
  final List<AppNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  static const double height = 56;
  static const double maxWidth = 480;
  static const double horizontalMargin = 16;
  static const double bottomMargin = 8;
  static const double backgroundOpacity = 0.78;
  static const double blurSigma = 18;
}
```

`AppNavigationBar` — универсальная нижняя навигация: принимает любые
`AppNavigationDestination(label, icon, selectedIcon)` (иконки задаёт потребитель),
`selectedIndex` и `onDestinationSelected`; маршруты, подписи разделов и число
пунктов определяет приложение. Компонент не содержит иконок/маршрутов конкретного
приложения. Визуально — узкая плавающая «пилюля» (max 480dp, поля 16dp, нижний
зазор 8dp поверх SafeArea, высота 56dp) с полупрозрачным blur-фоном (`surface`
с alpha 0.78, рамка `outlineVariant`, без градиентов): контент просвечивает,
иконки читаются в обеих темах. Подписей под иконками нет
(`NavigationLabelType.none`); название пункта — в `AppTooltip` и `Semantics`
(button/selected). Активный пункт — primary-иконка (`selectedIcon`, если задан,
иначе `icon`), невыбранный — `onSurfaceVariant`; иконка центрируется в пункте
по вертикали, фон/hover/selected-подсветка контейнера полностью прозрачны во
всех состояниях. `selectedIndex` валидируется assert'ом (`0 <= index <
destinations.length`).

Pending сохраняет ширину, показывает spinner и semantics «Выполняется», блокирует callback.
Action-варианты `AppButton` (`filled`/`tonal`/`outlined`/`destructive`) имеют
минимальную визуальную ширину `AppSpacing.buttonMinWidth` 160dp (подпись по
центру; длинный текст расширяет), так что Save/Delete/Изменить на разных
экранах близки по размеру; `text` — по содержимому (24.1.1).
Варианты кнопки — shadcn-кнопки: `filled` → `PrimaryButton`, `tonal` →
`Button.secondary` с заливкой `secondaryContainer`/`onSecondaryContainer` из токенов
(залитая, отличимая от фона и `outlined`), `outlined` → `OutlineButton`, `text` →
`TextButton`, `destructive` → `DestructiveButton` (error roles). Expense/negative money
не destructive. FAB — композиция `PrimaryButton`: icon-only при `label == null`,
extended (leading-иконка + подпись) иначе. Navigation indices валидируются assert.
Нижний бар — `alignment: NavigationBarAlignment.spaceEvenly` (22.14): дефолт
shadcn `start` жал пункты к левому краю; обёртки равных ширин
(`Expanded`/`SizedBox`) вокруг `NavigationItem` уводят внутренний animated-size
в петлю — не использовать.

Хлебные крошки внутренних экранов (22.14) — `AppBreadcrumbs` в слоте
`breadcrumbs` у `AppTopAppBar`/`AppScaffold` (shadcn `AppBar.header`):
предки кликабельны, последний пункт — текущий экран.

```dart
class AppBreadcrumbItem {
  const AppBreadcrumbItem({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;
}

class AppBreadcrumbs extends StatelessWidget {
  const AppBreadcrumbs({super.key, required this.items});
  final List<AppBreadcrumbItem> items;
}
```

## 3. Dialogs, sheets, feedback

```dart
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key, this.title, this.content, this.actions = const [],
    this.scrollable = false,
  });
  final Widget? title, content;
  final List<Widget> actions;
  final bool scrollable;
}

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
});

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key, required this.child, this.title, this.padding,
  });
  final Widget child;
  final String? title;
  final EdgeInsetsGeometry? padding;
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
});

Future<void> showAppSnackBar(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  bool isError = false,
});

class AppSpinner extends StatelessWidget {
  const AppSpinner({
    super.key, this.size = 24, this.semanticLabel = 'Загрузка', this.color,
  });
  final double size;
  final String semanticLabel;
  final Color? color; // null — primary темы; нужен экранам на нетиповом фоне
}

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key, required this.width, required this.height, this.borderRadius = 8,
  });
  final double width, height;
  final double borderRadius;
}

class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 56,
    this.spacing = AppSpacing.sm,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  }) : assert(itemCount >= 0);
  final int itemCount;
  final double itemHeight, spacing;
  final EdgeInsetsGeometry padding;
}

class AppProgress extends StatelessWidget {
  const AppProgress({
    super.key, required this.value, this.label, this.semanticLabel,
    this.semanticsValue,
  });
  final double? value; // null = indeterminate, иначе clamp 0..1
  final String? label;
  final String? semanticLabel;
  final String? semanticsValue; // например, «50%» для TalkBack
}

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0, this.endIndent = 0});
  final double indent, endIndent;
}

class AppChip extends StatelessWidget {
  const AppChip({
    super.key, required this.label, this.icon, this.selected = false,
    this.onSelected, this.onDeleted, this.deleteTooltip, this.color,
    this.compact = false,
  }) : assert(onDeleted == null || deleteTooltip != null);
  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final String? deleteTooltip;
  final Color? color;
  final bool compact;
}
```

Удаляемый `AppChip` (`onDeleted != null`, чипы выбранных фильтров) — компактная
плашка высотой `AppSpacing.controlHeight` (36dp) с подписью и крестиком на одной
вертикальной оси и без пустых полей (28.1); остальные чипы — shadcn-`Chip`.
`compact: true` (этап 29) уменьшает удаляемый чип до
`AppSpacing.filterChipHeight` (28dp) — для поля «Все фильтры», чтобы один ряд
чипсов не увеличивал высоту поля относительно пустого (36dp); крестик
компактного чипа 28dp (≥24dp WCAG 2.2), крестик обычного удаляемого чипа —
48dp ширины (высота чипа 36dp). Неинтерактивный `AppChip`
(`onSelected == null`, `onDeleted == null`) — статический бейдж: его `label`
доступен в Semantics без tap/focus-action.

class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = true,
    this.visual = true,
  });
  final String message;
  final Widget child;
  final bool preferBelow;
  final bool visual;
}
```

Плашка тултипа — нейтральная компактная `inverseSurface`/`onInverseSurface`
(не shadcn-дефолт `TooltipContainer` в `primary`: seed-зелёный слишком ярок,
особенно в тёмной теме, 22.11). `visual: false` оставляет только
семантическую подсказку (кнопка «назад» в `AppTopAppBar`); `preferBelow: false`
ставит плашку над целью (FAB — `AppFloatingActionButton`).

Dialogs (`showAppDialog` — `RawDialogRoute` корневого навигатора) имеют accessible
title, actions при узком экране располагаются без overflow, barrierDismissible=false
используется только для blocking import/restart. Шторка (`showAppBottomSheet` —
`PopupRoute` корневого навигатора, поверхность рисует `_AppSheetSurface`): свайп вниз
за drag-handle, тап по скриму, BACK и кнопки контента закрывают её. Тост
(`showAppSnackBar` на shadcn `showToast`, `ToastLocation.bottomLeft` — тост не перекрывает FAB справа внизу, 22.9; 4 секунды,
макс. ширина 420): error использует errorContainer/onErrorContainer и дополнительный
icon (`LucideIcons.circleAlert`)/текст; требует `ToastLayer` в дереве (ставит
`ShadcnApp`). При наличии плавающего нижнего бара и/или FAB
(`AppScaffold.bottomContentInsetOf`) тост поднимается на inset контента за
вычетом нижнего SafeArea (этап 29.6/29.9), чтобы подтверждения архивации/
отключения категорий и валют не перекрывались баром или FAB. Skeleton исключён
из semantics и не анимируется при disableAnimations.

`AppSkeletonList` — стандартный список заглушек первичной загрузки: `Column`
из `itemCount` (по умолчанию 4) блоков `AppSkeleton(width: double.infinity,
height: itemHeight)` (по умолчанию 56) с вертикальным зазором `spacing`
(по умолчанию `AppSpacing.sm`) и внешним отступом `padding` (по умолчанию
`EdgeInsets.all(AppSpacing.md)`). При `itemCount: 0` рендерится
`SizedBox.shrink()` (без отступа); статичные заглушки наследуют
`ExcludeSemantics` от `AppSkeleton` и не анимируются. Внутри `AppSection`
(он уже задаёт 16dp горизонтального отступа) передавайте
`padding: EdgeInsets.zero`, иначе получится двойной отступ; для нестандартных
блоков (summary, графики) используется `AppSkeleton` напрямую.

```dart
AppSkeletonList(
  itemCount: 4,
  itemHeight: 56,
  spacing: AppSpacing.sm,
  padding: const EdgeInsets.all(AppSpacing.md),
)
```

## 4. Selection controls и system gestures

```dart
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key, required this.value, required this.label, this.onChanged,
  });
  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;
}

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key, required this.value, required this.label, this.onChanged,
    this.tristate = false,
  });
  final bool? value;
  final String label;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
}

class AppRadioListTile<T> extends StatelessWidget {
  const AppRadioListTile({
    super.key, required this.label, required this.value,
    required this.groupValue, required this.onChanged,
    this.subtitle, this.enabled = true,
  });
  final String label;
  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final String? subtitle;
  final bool enabled;
}

class AppPopupMenuItem<T> {
  const AppPopupMenuItem({required this.value, required this.label, this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

class AppPopupMenu<T> extends StatelessWidget {
  const AppPopupMenu({
    super.key, required this.items, required this.onSelected,
    required this.tooltip, this.icon = LucideIcons.ellipsisVertical, this.enabled = true,
  });
  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final String tooltip;
  final IconData icon;
  final bool enabled;
}

class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key, required this.child, required this.onRefresh,
  });
  final Widget child;
  final RefreshCallback onRefresh;
}

class AppPinDots extends StatelessWidget {
  const AppPinDots({
    super.key, required this.length, required this.filled,
    required this.semanticsLabel, this.hasError = false,
  }) : assert(length > 0),
       assert(filled >= 0 && filled <= length);
  final int length, filled;
  final String semanticsLabel;
  final bool hasError;
}

class AppPinKeypad extends StatelessWidget {
  const AppPinKeypad({
    super.key, required this.onDigit, required this.onBackspace,
    required this.backspaceLabel, this.enabled = true,
  });
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final String backspaceLabel;
  final bool enabled;
}
```

Switch/Checkbox/Radio label кликабелен как одна target ≥48dp, disabled сохраняет readable
label. Radio group сообщает Semantics выбранное состояние через `checked` +
`inMutuallyExclusiveGroup` (плюс `enabled` для disabled) и не требует цвета для выбора;
`MergeSemantics` объединяет label/subtitle с состоянием.
Popup не содержит destructive default без AppConfirmDialog. Refresh доступен поверх
lazy list и не используется как замена первичному skeleton.

`AppPinDots` — индикатор PIN из `length` точек (`AppSpacing.pinDotSize` 14dp,
зазор `AppSpacing.xs`): заполненные точки `primary`, при `hasError` — `error`,
пустые — `onSurfaceVariant` (контраст к surface ≥3:1 в обеих темах); при
нехватке ширины точки переносятся (`Wrap`). Ошибка не передаётся только цветом:
потребитель показывает текст и передаёт готовую строку `semanticsLabel`;
`length > 0`, `filled` в `0..length` (assert + clamp).
`AppPinKeypad` — клавиатура 0–9 и стирание: клавиши
`AppSpacing.pinKeySize` (64dp ≥ 48dp) с зазором `AppSpacing.xs` (≥ 8dp) и
круглой областью нажатия/рябью; каждая клавиша — отдельная семантическая
кнопка (`semanticLabel` цифры или `backspaceLabel`), визуальные текст/иконка
исключены через `ExcludeSemantics`. При `enabled: false` callback не
вызываются, клавиши приглушены и semantics disabled. Логика PIN, lockout,
биометрия и длина кода остаются в приложении.

```dart
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    AppPinDots(
      length: 4,
      filled: pin.length,
      hasError: hasError,
      semanticsLabel: 'Введено ${pin.length} из 4',
    ),
    const SizedBox(height: AppSpacing.lg),
    AppPinKeypad(
      onDigit: (digit) => setState(() => pin += digit),
      onBackspace: () => setState(() => pin = pin.substring(0, pin.length - 1)),
      backspaceLabel: 'Стереть',
    ),
  ],
)
```

## 5. Цвет сущностей

```dart
Color? parseEntityHexColor(String? colorKey);
Color resolveEntityColor(BuildContext context, String? colorKey);
Color resolveCategoryColor(BuildContext context, String? colorKey);
Color contrastOnEntityColor(Color background);
Color resolveCategoryPaletteColor(
  BuildContext context, String? colorKey, int index,
);

class AppColorPicker extends StatelessWidget {
  const AppColorPicker({
    super.key, required this.label, required this.value,
    required this.onChanged, this.enabled = true,
  });
  final String label;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;
}
```

`colorKey` сущности (категория/банк/брокер) — hex `#RRGGBB` (регистр hex не
важен, пробелы по краям игнорируются) или legacy allowlist-ключ
(`primary|secondary|tertiary|surfaceContainerHighest`). Неизвестный/пустой key —
нейтральный `onSurfaceVariant`, не exception. `resolveCategoryColor` — алиас
`resolveEntityColor` для категорий. `contrastOnEntityColor` выбирает чёрный или
белый контент поверх заливки по порогу luminance 0.179 (равный контраст чёрного и
белого по WCAG). `resolveCategoryPaletteColor(context, colorKey, index)` возвращает
цвет по явному `colorKey` (hex/legacy), а при его отсутствии — элемент
`ChartSeriesColors.categoryPalette(context)` с циклическим индексом `index % length`.
`AppColorPicker` показывает текущий цвет
свотчем и hex (`colorToHex`), открывает `AppDialog` с shadcn `ColorPicker`
(`showAlpha: false`, без history), подтверждение возвращает `#RRGGBB`; отмена
не меняет значение. Новые hex в feature-коде не пишутся: цвет приходит из
`colorKey` через резолвер.

## 6. Обязательные primitive tests

- Каждый wrapper рендерится без сырых виджетов дизайн-систем в feature fixture,
  tap/focus/disabled/pending callbacks проходят ровно один раз.
- Dialog/sheet/тост открываются/закрываются, title/action Semantics доступны.
- NavigationBar отражает selection и вызывает callback; только иконки без подписей,
  tooltip/Semantics с названием, blur-фон и полупрозрачная «пилюля»; шесть пунктов
  при 320dp и 1.3 не overflow; на всех ширинах (включая >=600dp) bar снизу, без rail;
  floatingFooter, контент под баром, FAB над баром.
- AppListTile и Card onTap имеют 48dp, keyboard activation и label.
- AppListTile центрирует leading/trailing по вертикали на ось текста
  (не дефолтный topCenter shadcn Basic, 22.12); группы пунктов меню
  («Ещё», Настройки) собираются через `AppListCard` (одна
  `AppCard(padding: zero)` + `Column(stretch)` + `AppDivider` с одинаковым
  `dividerIndent`), потому что в тёмной теме голые строки сливались с фоном.
- AppListCard: пустой список — `SizedBox.shrink` без карточки; один ребёнок —
  без разделителя; разделители только между соседними детьми с отступом
  `dividerIndent` слева и справа; семантика строк в порядке `children`.
- AppSkeletonList: дефолты `itemCount: 4`, `itemHeight: 56`, `spacing: sm`,
  `padding: md`; количество/высота/зазор/отступы; `itemCount: 0` —
  `SizedBox.shrink` без отступа и детей; `itemCount < 0` — assert; заглушки
  исключены из Semantics; 320dp/1.3 без overflow; светлая/тёмная темы.
- AppRevisionList: пустой список с/без `emptyText`, один/несколько элементов,
  разделители только между элементами, `MergeSemantics` читает
  заголовок/подзаголовок/строки без дублей, длинные строки 320dp/1.3 без
  overflow, светлая/тёмная темы.
- AppPinDots: `length` точек, `filled` цветом `primary`, `hasError` — `error`,
  пустые — `onSurfaceVariant` (контраст ≥3:1 в обеих темах),
  `Semantics(label: semanticsLabel)`, assert на `length <= 0`/`filled` вне
  диапазона, перенос на 320dp/1.3, светлая/тёмная темы.
- AppPinKeypad: все цифры 0–9 и backspace вызывают callbacks ровно один раз,
  `enabled: false` блокирует callbacks и отдаёт Semantics disabled, каждая
  клавиша — отдельная семантическая кнопка без дублирования текста/иконки,
  клавиши ≥48dp с зазором ≥8dp, 320dp/1.3 без overflow, светлая/тёмная темы.
- Light/dark screenshots для filled/tonal/destructive, Card, Dialog, Switch/Checkbox/Radio;
  расходный AppButton destructive в тестах специально запрещён по semantics variant.
- Radio selection по label и клавиатуре, disabled state, target ≥48dp и Semantics selected value
  проверяются отдельно. `AppChip(onDeleted != null, deleteTooltip == null)` падает assert;
  доступный deleteTooltip проходит в Semantics.
- `parseEntityHexColor`: `#RRGGBB` (любой регистр, trim), отклонение невалидных
  значений и legacy-ключей; `resolveEntityColor`: hex, allowlist, fallback
  onSurfaceVariant; `resolveCategoryColor` — алиас; `contrastOnEntityColor`:
  чёрный/белый по luminance; `resolveCategoryPaletteColor`: явный key или палитра
  с `index % length`; `AppColorPicker` показывает текущий hex, открывает палитру и
  возвращает выбранный цвет.
