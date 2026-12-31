# Foundations и theme contracts

## 1. Цвет

Темы ставит `ShadcnApp`: пресеты Zinc пакета shadcn (`AppShadcnTheme.light()` /
`dark()` — `lightZinc`/`darkZinc`) с `primary` = переданный `seedColor` (по
умолчанию `AppTheme.defaultSeedColor`, `Color(0xFF2E7D32)`). Приложение задаёт
свой seed при вызове `AppShadcnTheme.light/dark(seedColor: ...)` и передаёт его
же в `AppShadcnThemeScope`/`AppShadcnLocalTheme`. Полные hex/OKLCH палитры не
копировать и не записывать вручную.

`AppThemePalette` задаёт готовую палитру темы: `classic` (по умолчанию) и
`cheerful` (тёплые кремовые поверхности, оранжевый primary, бирюзовый secondary,
ягодный tertiary; обе яркости проходят WCAG AA). Потребитель выбирает её в
`AppShadcnTheme.light/dark(palette: ...)` и оборачивает дерево в
`AppThemePaletteScope(palette: ...)` (или использует `AppShadcnThemeScope`,
который наследует палитру из внешнего scope, если `palette` не передан), чтобы
`AppThemeTokens.of`/`AppTheme.of` собрали те же роли. Scope и тема `ShadcnApp`
должны использовать одну палитру; иначе акценты `AppTheme.of` падают в `classic`
при cheerful-поверхностях. При `palette: cheerful` без явного `seedColor`
primary берётся из палитры (оранжевый); явный `seedColor` переопределяет его в
обеих палитрах (как и в `classic`), а цвет контента на primary выбирается по
контрасту. `AppShadcnLocalTheme(palette:)` применяет палитру только когда сам
ставит shadcn-тему (выше нет `Theme`).
Единая точка чтения темы — `AppTheme.of(context)` → `AppThemeTokens`:
`AppColorScheme` (нейтрали — из shadcn `ColorScheme`, акценты — палитра приложения
в `app_color_scheme.dart`) и `AppTextTheme` (роли прежних M3-имён поверх shadcn
`Typography`). Имена ролей (`.colorScheme.*`, `.textTheme.*`) сохранены со времён
Material-темы, поэтому call-site'ы не менялись при переходе ядра на `ShadcnApp` (22.6).

```dart
enum AppMoneyTone { neutral, income, expense, transfer }
enum AppStatusTone { neutral, success, warning, error, archived }

final class AppSemanticColors {
  const AppSemanticColors({
    required this.income,
    required this.onIncome,
    required this.incomeContainer,
    required this.onIncomeContainer,
    required this.expense,
    required this.onExpense,
    required this.expenseContainer,
    required this.onExpenseContainer,
    required this.transfer,
    required this.onTransfer,
    required this.success,
    required this.onSuccess,
    required this.archived,
    required this.onArchived,
  });
  final Color income, onIncome, incomeContainer, onIncomeContainer;
  final Color expense, onExpense, expenseContainer, onExpenseContainer;
  final Color transfer, onTransfer;
  final Color success, onSuccess;
  final Color archived, onArchived;

  AppSemanticColors copyWith(/* те же nullable поля */);
  AppSemanticColors lerp(AppSemanticColors? other, double t);
}
```

`copyWith`/`lerp` — обычные методы (класс больше не `ThemeExtension`). Доступ —
`AppSemanticColors.of(context)`: сначала `AppSemanticColorsScope` (InheritedWidget),
иначе сборка из схемы темы (`fromScheme`).

Semantic colors выбираются из существующих ролей `AppColorScheme` в
`app_semantic_colors.dart`: income — primary, expense — tertiary (не error),
transfer — secondary, success — primary, archived —
onSurfaceVariant/surfaceContainerHighest. Error всегда `colorScheme.error` и только
для ошибки/destructive action. Это сопоставление — контракт, новые hex не нужны.

Проверка WCAG вычисляется тестом для фактических pairs light/dark: обычный текст ≥4.5:1,
large text/icons/boundaries ≥3:1. Если фактическая пара ролей не проходит, меняется
mapping на роль `AppColorScheme`, а не добавляется произвольный оттенок.

## 2. Spacing, sizing, shapes

```dart
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double minTouchTarget = 48;
  static const double controlHeight = 36;
  static const double listTileVertical = 6;
  static const double compactButtonHeight = 36;
  static const double buttonMinWidth = 160;
  static const double contentMaxWidth = 1200;
  static const double formMaxWidth = 640;
  static const double pinDotSize = 14;
  static const double pinKeySize = 64;
  static const double dividerThickness = 1;
}

abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}
```

- Screen padding compact 16dp, expanded 24dp; section header top 12/bottom 4 (24.2);
  секции Главной: gap между блоками 12 compact / 16 expanded; form field gap 12dp; item gap 8/12dp.
- Card radius 16, default padding 12dp; list tile minHeight 48dp (vertical 6dp),
  operation tile vertical 6dp (24.2); inputs/buttons 12 (радиусы shadcn-компонентов —
  дефолты пакета, триггерный хром селектов задаётся `SelectTheme`), sheets 24 top
  corners.
- Компактные фильтры/поля/сегменты — высота 36dp (`AppSpacing.controlHeight`, 24.2 → 36dp в 26.2;
  было 40dp в 23.5): `AppSegmentedControl`, `AppTextField` (single-line),
  `AppSearchField`, `AppSelect`, `AppMultiSelect`, `AppFilterField`,
  `AppFilterChip`, `AppFilterBar`, `AppDatePickerField`.
  Исключение из 48dp только для этих контролов; standalone иконки, FAB, primary CTA,
  `AppSwitch`, list actions и очистка поиска (ширина) остаются ≥48dp. `AppButton`:
  визуальная высота 36dp (`compactButtonHeight`) в хит-зоне 48dp — тап по полосе
  хит-зоны срабатывает; вертикальный padding компактный (0dp), чтобы подписи
  не обрезались при AdaptiveScaling mobile 1.25 (25.2); action-варианты (кроме
  `text`) — не уже 160dp (`buttonMinWidth`, 24.1.1).
- Нижний отступ над плавающим баром — единый `AppBottomInset` (25.5): высота
  бара + SafeArea + запас под FAB текущей страницы + 24dp; `AppListView`
  применяет автоматически, `SingleChildScrollView`/футеры — виджетом.
- PIN-примитивы: точка индикатора `pinDotSize` 14dp, круглая клавиша
  `pinKeySize` 64dp (≥48dp) с зазором 8dp (`AppSpacing.xs`).
- Elevation преимущественно 0; иерархия через surfaceContainer roles и 1dp outlineVariant
  (толщина/ширина разделителей — `AppSpacing.dividerThickness`).
- FAB — композиция shadcn `PrimaryButton` внутри тела `AppScaffold`
  (`Positioned` справа внизу, отступ 16); декоративных теней нет, тени определяет
  только тема пакета.

## 3. Типографика

Роли — в именах прежнего Material type scale; компактная шкала собирается из
примитивов shadcn `Typography` (`AppTextTheme.compactTypography` +
`fromShadcn`) без самостоятельного font family. Минимум 11sp, максимум 26sp
(согласовано с владельцем 2026-12-23), высоты строк заданы явно (display 1.15,
headline 1.25, title 1.3, body 1.35, meta 1.3, labels 1.2):

| Роль | Размер |
|---|---|
| displayLarge / Medium / Small | 26 / 26 / 24 |
| headlineLarge / Medium / Small | 24 / 20 / 24 |
| titleLarge / Medium / Small | 15 / 13 / 12 |
| bodyLarge / Medium / Small | 13 / 12 / 11 |
| labelLarge / Medium / Small | 12 / 11 / 11 |

Примитивы `compactTypography`: xSmall/метки 11, small 12, base 13, large 14,
xLarge 15, x2Large/h2 20, h3 17, x3Large/h1/headline/displaySmall 24,
x4Large/x5Large/hero 26 (x6–x9 capped 26), p/blockQuote 13, inlineCode/textSmall/
textMuted 12, lead/h4 14, textLarge 15.

| Назначение | Theme style |
|---|---|
| Page title | headlineMedium / AppTopAppBar (25.1: 20sp) |
| Section title | titleMedium |
| Card/asset title | titleSmall |
| Body, list | bodyMedium |
| Supporting/meta | bodySmall |
| Primary financial value | headlineSmall, tabular figures |
| List amount | titleSmall, tabular figures |
| Button/label | labelLarge/labelMedium |

`AppMoneyText` включает `FontFeature.tabularFigures()`, но не отключает system font scale.
Очень длинные значения переносятся в details; в list допускается maxLines 1 + semantics
полного значения. Отрицательный знак не заменяется цветом.

## 4. Layout и motion

- Breakpoints: compact `<600`, medium `600…839`, expanded `>=840`.
- Forms centered max 640; dashboards max 1200, columns 1/2 по constraints, не по platform.
- List uses lazy builder для неограниченных journals; grids имеют bounded aspect/main extent,
  не зависящий от одной строки текста.
- Motion 150–300ms (длительности shadcn-компонентов), без parallax/confetti/glass.
  Progress pending использует shadcn `CircularProgressIndicator` внутри
  AppButton/AppSpinner, а не layout shift.

## 5. Chart tokens

```dart
enum AppChartSeriesKey { netWorth, income, expense, assets, goals }

abstract final class ChartSeriesColors {
  static Color resolve(BuildContext context, AppChartSeriesKey key);
}
```

`resolve` маппит netWorth→primary, income→semantic income, expense→semantic expense,
assets→secondary, goals→tertiary. Различие series дублируется dash/marker/legend label.
Grid/axis — outlineVariant/onSurfaceVariant. Конкретные raw chart colors не разбросаны по UI.

## 6. Foundation tests

- Light/dark токены доступны на обеих темах (`AppTheme.of`, `AppSemanticColors.of`)
  и lerp семантики не возвращает null.
- Contrast test проверяет вычисленные pairs ролей, не hardcoded ожидание hex.
- 48dp constraints для button/icon/switch/list actions; компактные контролы —
  36dp (`controlHeight`), визуальная высота AppButton — 36dp при хит-зоне 48dp;
  font scale 1.3 не меняет tokens.
- Seed (в `AppTheme.defaultSeedColor` или переданный потребителем) остаётся
  единственным literal brand color в feature-коде; встроенные палитры пакета
  (`classic` в `app_color_scheme.dart`, `cheerful` в
  `app_theme_palette_tokens.dart`) — единственные места hex-литералов темы
  помимо chart/test fixtures.
