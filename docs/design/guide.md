# glfuikit — developer guide

A practical, human-oriented guide to **glfuikit**: what the package contains,
how to set it up, and how to build screens with it. For exact component
signatures and design rules see the contract files linked from
[doc/README.md](README.md).

## 1. What is glfuikit?

`glfuikit` is a reusable Flutter design system built on
[`shadcn_flutter`](https://pub.dev/packages/shadcn_flutter). It provides:

- **Theming** — `AppShadcnTheme.light()` / `.dark()` with a configurable brand
  `seedColor` and built-in `AppThemePalette`s (`classic`, `cheerful`), plus
  semantic color, spacing, shape, typography and chart tokens read through
  `AppTheme.of(context)`.
- **70+ widgets** prefixed with `App*` — layout and scaffolding, lists,
  buttons, inputs and selects, overlays, loading/empty/error states, charts
  and finance presentation widgets.
- **Localization hooks** — UI chrome strings come from `UIKitStrings` with
  Russian defaults (`RuUIKitStrings`); business strings are passed as
  parameters.
- **Accessibility** — 48dp touch targets, contrast-checked color pairs,
  semantics labels, text-scale-safe layouts and reduced-motion handling.

The package is presentation-only: it has no dependency on any application's
routes, database, domain entities or localization dictionaries. Your app
passes ready-to-render strings, values and callbacks.

## 2. Requirements and installation

- Flutter stable, Dart `^3.14.0`.
- No separate dependency on the underlying implementation package is needed:
  `package:glfuikit/glfuikit.dart` re-exports the host and theme symbols used
  by this guide (`ShadcnApp`, `ThemeMode`, `LucideIcons`, `ThemeData`,
  `ColorScheme`, `Typography`).

```yaml
dependencies:
  glfuikit: ^0.4.0
```

## 3. First run

Wrap your app in `ShadcnApp`, wire the theme and register
`UIKitStrings.delegate`:

```dart
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';

const seedColor = Color(0xFF2563EB);

ShadcnApp buildApp() => ShadcnApp(
  title: 'My App',
  theme: AppShadcnTheme.light(seedColor: seedColor),
  darkTheme: AppShadcnTheme.dark(seedColor: seedColor),
  themeMode: ThemeMode.system,
  localizationsDelegates: const [UIKitStrings.delegate],
  supportedLocales: const [Locale('ru')],
  home: const HomeScreen(),
);
```

Build a screen from the `App*` building blocks:

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Home',
      body: AppListView(
        children: [
          AppSection(
            header: 'Quick actions',
            child: AppButton(
              label: 'Save',
              icon: LucideIcons.circleCheck,
              onPressed: () => showAppSnackBar(context, message: 'Saved'),
            ),
          ),
          const AppSection(
            header: 'Summary',
            child: AppMetric(
              label: 'Balance',
              value: '12 500,00 ₽',
              tone: AppMoneyTone.neutral,
            ),
          ),
        ],
      ),
    );
  }
}
```

If your host is not `ShadcnApp` (for example a widget test or an isolated
subtree), wrap the subtree in `AppShadcnLocalTheme(child: ...)`; it installs
the shadcn theme and shadcn localizations only when they are missing above.

## 4. Core concepts

### 4.1 Theming and tokens

Theme colors come from shadcn's Zinc presets with `primary` set to the seed
you pass. Read theme roles through a single entry point — never hard-code
colors, radii, spacing or text styles in widgets:

```dart
final tokens = AppTheme.of(context);
final scheme = tokens.colorScheme; // AppColorScheme
final text = tokens.textTheme;     // AppTextTheme
```

#### Palettes

- `AppThemePalette.classic` (default) — restrained green accents with Zinc
  neutrals.
- `AppThemePalette.cheerful` — warm palette: cream surfaces, orange primary,
  teal secondary, berry tertiary; light and dark variants pass WCAG AA.

Pass the palette to the theme builders and put `AppThemePaletteScope` above
`ShadcnApp` (or use `AppShadcnThemeScope`, which installs both together).
Without a matching scope, `AppTheme.of(context)` falls back to `classic`
semantic accents while shadcn widgets use the supplied `cheerful` theme,
mixing roles:

```dart
AppThemePaletteScope(
  palette: AppThemePalette.cheerful,
  child: ShadcnApp(
    theme: AppShadcnTheme.light(palette: AppThemePalette.cheerful),
    darkTheme: AppShadcnTheme.dark(palette: AppThemePalette.cheerful),
    // localizationsDelegates, supportedLocales, home ...
  ),
)
```

An explicit `seedColor` overrides the palette's `primary` (the foreground is
chosen for contrast). `AppShadcnLocalTheme` for isolated subtrees accepts an
optional `palette:` argument; it applies only when that widget installs the
theme (no shadcn `Theme` above).

- `AppColorScheme` — semantic roles in familiar names (`primary`,
  `onSurface`, `surfaceContainerHighest`, `error`, `outline`, ...).
- `AppSemanticColors` — money/status roles via `AppSemanticColors.of(context)`:
  `income`, `expense`, `transfer`, `success`, `archived`; `income` and `expense`
  also have `*Container`/`on*Container` roles, while `transfer`, `success` and
  `archived` are flat pairs (`transfer`/`onTransfer`, `success`/`onSuccess`,
  `archived`/`onArchived`). Helpers `resolveMoneyToneColor` /
  `resolveStatusToneColor` resolve tone colors. Expenses use the tertiary role,
  not `error`.
- `AppSpacing` — 4/8/12/16/24/32/48 scale plus layout constants
  (`minTouchTarget = 48`, `controlHeight = 36`, `contentMaxWidth`, ...).
- `AppRadii` and `AppShapes` — corner radii and `RoundedRectangleBorder`
  helpers (`card`, `input`, `sheetTop`).
- `ChartSeriesColors` — series colors (`resolve`, `categoryPalette`).

Both light and dark themes are first-class: every component must remain
legible in both.

### 4.2 Layout and responsive screens

- `AppScaffold` — screen shell: optional `title`/`appBar`, `body`,
  `floatingActionButton`, universal `bottomNavigationBar`, optional
  `breadcrumbs`. It exposes `AppScaffold.bottomContentInsetOf(context)` so
  scrolling content clears a floating nav bar / FAB.
- `AppListView` — list with consistent bottom inset handling; `AppListView.builder`
  for long lists.
- `AppAdaptiveGrid` — responsive 1/2-column grid (breakpoint 600dp).
- `AppGridView.builder` — lazy grid with your delegate.
- `AppEqualHeightRow` — row whose children get the same height.
- `AppSection` / `AppSectionHeader` — titled section rhythm.
- `AppCard`, `AppListTile`, `AppInkWell`, `AppBox`, `AppDivider` — surfaces,
  rows and helpers.

### 4.3 Universal bottom navigation

`AppNavigationBar` knows nothing about routes or app icons — pass arbitrary
destinations, icons and a callback:

```dart
AppNavigationBar(
  destinations: const [
    AppNavigationDestination(
      label: 'Home',
      icon: LucideIcons.house,
      selectedIcon: LucideIcons.star,
    ),
    AppNavigationDestination(label: 'Search', icon: LucideIcons.search),
    AppNavigationDestination(label: 'Settings', icon: LucideIcons.settings),
  ],
  selectedIndex: selectedIndex,
  onDestinationSelected: (index) => setState(() => selectedIndex = index),
)
```

It floats above content as a pill, has no labels under icons (the label is
exposed through tooltip and semantics), and highlights the selected icon.
`selectedIndex` is validated by an assert. Pass the bar to
`AppScaffold.bottomNavigationBar` to reserve the content inset automatically.

If a shell branch needs a back button without a route to pop, wrap the
subtree in `AppNavigationBackScope(onBack: ...)` and read it via
`AppNavigationBackScope.maybeOf(context)`.

### 4.4 Localization

- Strings the component renders by itself (back tooltip, dialog barrier
  label, cancel/done, default color name, period labels, and the manual-rate
  semantic label `manualRate`) come from `UIKitStrings.of(context)`. Defaults
  are Russian (`RuUIKitStrings`). `AppExchangeRateText.manualLabel` can
  override the manual-rate label for a single widget.
- Override by registering a custom `UIKitStrings` subclass and a
  `LocalizationsDelegate<UIKitStrings>` in your app.
- All business strings (`label`, `title`, `placeholder`, `semanticLabel`,
  chart labels, ...) are explicit parameters supplied by your app. The
  package never imports an app's ARB files or `AppLocalizations`.

### 4.5 Accessibility

- Touch targets are at least 48dp; icon-only actions require a tooltip or
  `semanticLabel`.
- Semantic state is not encoded by color alone (icons/labels/shape reinforce
  it).
- Contrast is verified in tests for light and dark themes.
- Layouts are tested at 320dp width and text scale 1.3; do not clamp text
  scaling or rely on `FittedBox`/ellipsis to hide overflow in components.
- Reduced motion (`MediaQuery.disableAnimationsOf`) removes/short-circuits
  animations.

## 5. Component catalog

All public APIs are exported from `package:glfuikit/glfuikit.dart`.

### 5.1 Layout, structure and content

| Component | Purpose |
|---|---|
| `AppScaffold`, `AppTopAppBar`, `AppBreadcrumbs`, `AppBottomInset` | Screen shell, top app bar, breadcrumb trail, bottom inset helpers |
| `AppListView`, `AppGridView.builder`, `AppAdaptiveGrid`, `AppEqualHeightRow`, `AppInfoGrid` | Lists, lazy grids, responsive 1/2-column grid, equal-height rows, info card grid |
| `AppSection`, `AppSectionHeader`, `AppCard`, `AppListCard`, `AppRevisionList`, `AppDivider`, `AppBox` | Content grouping, cards, grouped list rows, revision history lists and small layout helpers |
| `AppScrollAwareArea`/`Header`/`Section`, `AppScrollAwareController` | Hide-on-scroll headers with measured content inset and focus hold |
| `AppCollapsibleFilterPanel` | Collapsible filter panel with active-filter count and height-limited inner scroll |
| `AppText`, `AppIcon`, `AppImage` | Themed text/icon/image wrappers (semantic labels handled) |

### 5.2 Buttons, selections and inputs

| Component | Purpose |
|---|---|
| `AppButton` (`AppButtonVariant.filled/tonal/outlined/text/destructive`), `AppIconButton`, `AppFloatingActionButton`, `AppTapRegion` | Actions with pending/disabled/semantic states |
| `AppSwitch`, `AppCheckbox`, `AppRadioListTile`, `AppSegmentedControl` | Toggles and single-choice controls |
| `AppChip`, `AppFilterChip`, `AppCategoryChip`, `AppTooltip` | Chips, removable/selectable chips, category chip, tooltips |
| `AppTextField`, `AppSearchField`, `AppAmountField`, `AppDatePickerField`, `AppPeriodField` | Text, search, amount, date and period-range inputs (label/helper/error) |
| `AppPinDots`, `AppPinKeypad` | PIN dots indicator and digits/backspace keypad |
| `AppSelect`, `AppMultiSelect`, `AppSelectField`, `AppSelectControl` | Anchored single/multi selects, searchable popups |
| `AppFormSection` | Labeled form section with subtitle/error |
| `AppFilterBar`, `AppFilterField` | Collapsible filter chips and filter popover field |
| `AppColorPicker` + `resolveEntityColor` / `parseEntityHexColor` | Color swatch picker and entity color resolution |
| `AppCurrencySelect`, `AppCategorySelect`, `AppAssetSelect` | Finance presentation selects (disabled/archived rules) |
| `AppAmountBlur`, `AppMoneyVisibility`, `AppMoneyText`, `AppMoneyDelta`, `AppExchangeRateText` | Hidden-amount mask, money display and delta/rate rows |

### 5.3 Overlays and feedback

| Component | Purpose |
|---|---|
| `AppDialog`, `showAppDialog` | Modal dialog with title/content/actions |
| `AppConfirmDialog` | Destructive/normal confirmation dialog |
| `AppBottomSheet`, `showAppBottomSheet` | Swipeable modal bottom sheet |
| `AppPopupMenu`, `showAppAnchoredPopup`, `showAppPopupMenuFrom` | Anchored menus/popups |
| `showAppSnackBar` | Floating toast above navigation bar/FAB |
| `AppSkeleton`, `AppSkeletonList`, `AppProgress`, `AppSpinner` | Loading placeholders (skeletons excluded from semantics) |
| `AppEmptyState`, `AppErrorState`, `AppWarningBanner`, `AppInlineMessage` | Empty, error/retry, warning and inline status states |

### 5.4 Charts and finance cards

| Component | Purpose |
|---|---|
| `AppChartFrame`, `AppChartLegend`, `AppChartTooltip` | Chart shell, legend and tooltip |
| `AppLineChart`, `AppCashflowChart`, `AppPieChart` | Line/bar/pie charts with accessible summaries |
| `AppChartPoint`, `AppLineChartSeries`, `AppCashflowBarGroup`, `AppChartLegendItem`, `AppPieSlice` | Presentation models |
| `AppSummaryCard`, `AppCashflowSummary`, `AppMetric`, `AppGoalCard` | Summary and metric cards |
| `AppAssetListTile`, `AppOperationListTile`, `AppDateHeader` | Finance list rows and date group headers |
| `AppBreakdownSection`, `AppBreakdownGroup`, `AppBreakdownItem` | Category breakdown section with pie chart and rows |

## 6. Common recipes

### 6.1 Confirm destructive action

```dart
Future<void> removeOperation(BuildContext context) async {
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AppConfirmDialog(
      title: 'Delete operation?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      destructive: true,
      onConfirm: () => Navigator.of(dialogContext).pop(true),
      onCancel: () => Navigator.of(dialogContext).pop(false),
    ),
  );
  if (confirmed == true) {
    // perform deletion; show showAppSnackBar on success/error
  }
}
```

Use `showAppBottomSheet(context: ..., builder: ...)` for modal forms/pickers
and `showAppSnackBar(context, message: ..., actionLabel: ..., onAction: ...)`
for lightweight feedback.

### 6.2 Select with archived/disabled options

```dart
AppCategorySelect(
  label: 'Category',
  items: const [
    AppCategoryOption(id: 1, name: 'Groceries', colorKey: 'primary'),
    AppCategoryOption(
      id: 2,
      name: 'Old category',
      archived: true,
    ),
  ],
  valueId: selectedId,
  archivedLabel: 'Archived',
  kindLabel: 'Expense',
  errorText: error,
  onChanged: (id) => setState(() => selectedId = id),
)
```

Archived items remain visible as the current historical value but cannot be
selected. `AppCurrencySelect` shows a `disabledReason` when locked;
`AppAssetSelect` offers search and archived-item handling: archived options stay
visible but disabled and show `archivedLabel`.

### 6.3 Loading → empty → data → error

```dart
switch (state) {
  case Loading():
    return const Column(
      children: [
        AppSkeleton(width: 200, height: 20),
        AppSkeleton(width: 120, height: 16),
      ],
    );
  case Empty():
    return AppEmptyState(
      title: 'Nothing here yet',
      message: 'Create your first entry.',
      actionLabel: 'Create',
      onAction: onCreate,
    );
  case Error(:final message):
    return AppErrorState(
      title: 'Could not load data',
      message: message,
      retryLabel: 'Retry',
      onRetry: reload,
    );
  case Data(:final items):
    return AppListView(
      children: [for (final item in items) AppText(item)],
    );
}
```

### 6.4 Chart with an accessible alternative

```dart
AppChartFrame(
  title: 'Cash flow',
  accessibleSummary: 'Income 120 000 ₽, expenses 80 500 ₽, net 39 500 ₽',
  child: AppCashflowChart(
    groups: [
      AppCashflowBarGroup(
        label: 'Nov',
        income: 120000,
        expense: 80500,
        incomeText: '120 000,00 ₽',
        expenseText: '80 500,00 ₽',
        netText: '39 500,00 ₽',
      ),
    ],
    accessibleSummary: 'Income 120 000 ₽, expenses 80 500 ₽',
  ),
)
```

Charts consume presentation models with pre-formatted exact strings; raw
`double` values are never shown as labels.

### 6.5 Hidden balances

Wrap the relevant subtree with `AppMoneyVisibility` (or use
`AppMoneyVisibility.of(context)`) and use `AppMoneyText` / `AppAmountBlur` so
amounts mask consistently in light and dark themes and semantics hides the
hidden value. `AppMoneyDelta` and `AppGoalCard` keep their height when hidden.

### 6.6 Period filter with presets and custom range

`AppPeriodField` shows the current date range and opens a dialog with
Month/Year/All-time presets plus a custom start–end range (bounded by
`earliest ?? 1900-01-01` through `today`). Dates are formatted by the app
through `formatDate`, and `onSelected` reports both the `AppDateRange` and
which `AppPeriodPreset` was chosen; `onChanged` and `onSelected` are
interchangeable, pass one of them.

```dart
AppPeriodSelection period = AppPeriodSelection(
  range: AppDateRange(
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 31),
  ),
  preset: AppPeriodPreset.month,
);

AppPeriodField(
  label: 'Period',
  value: period.range,
  today: DateTime.now(),
  earliest: DateTime(2020, 1, 1),
  formatDate: (date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}',
  onSelected: (selection) => setState(() => period = selection),
)
```

Use `onChanged` alone when only the range matters; `showAppPeriodDialog` can be
called directly to open the picker and await an `AppPeriodSelection?`.

### 6.7 Collapsible filters in a scroll-aware header

Use `AppCollapsibleFilterPanel` inside `AppScrollAwareSection.header` to show a
toggle with an active-filter count and expandable filter fields. Pass
`forceVisible: expanded` so a list scroll cannot hide the open panel; the
header also stays visible while focus is inside it.

```dart
bool expanded = false;

AppScrollAwareSection(
  forceVisible: expanded,
  header: AppCollapsibleFilterPanel(
    expanded: expanded,
    onExpandedChanged: (value) => setState(() => expanded = value),
    showLabel: 'Show all filters',
    hideLabel: 'Hide filters',
    activeCount: activeFilters,
    countLabelBuilder: (count) => 'Show all filters ($count)',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchField(
          controller: searchController,
          label: 'Search',
          onChanged: setQuery,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppPeriodField(
          label: 'Period',
          value: period.range,
          today: DateTime.now(),
          formatDate: formatDate,
          onChanged: (_) {},
          onSelected: (selection) => setState(() => period = selection),
        ),
      ],
    ),
  ),
  child: AppListView(children: rows),
)
```

The expanded panel is capped to the available height minus `minContentExtent`
(default 120dp) and scrolls internally; in unbounded parents it grows to its
content. When placing it inside `AppSection`, pass `panelPadding:
EdgeInsets.zero` to avoid doubled horizontal padding.

### 6.8 Info card grid

`AppInfoGrid` groups read-only info cells in a single `AppCard` with dividers.
It adapts to the width of its container: one column below
`AppSpacing.twoColumnBreakpoint` (600dp), two equal-height columns with a
vertical divider at or above it, and an odd last cell spans the full row.

```dart
AppInfoGrid(
  children: [
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AppText('Capital'),
          AppMoneyText('1 250 000,00 ₽'),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [AppText('Income'), AppMoneyText('120 000,00 ₽')],
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [AppText('Expense'), AppMoneyText('80 500,00 ₽')],
      ),
    ),
  ],
)
```

An empty list renders nothing (no card); cells provide their own inner padding.

### 6.9 Grouped list rows in a card

`AppListCard` wraps list rows in one `AppCard(padding: EdgeInsets.zero)` with
dividers only between adjacent children, each indented by `dividerIndent`
(default `AppSpacing.md`) on both sides. An empty list renders nothing; a single
row has no divider.

```dart
AppListCard(
  children: [
    AppListTile(
      title: 'Profile',
      leading: const AppIcon(LucideIcons.user),
      onTap: () {},
    ),
    AppListTile(
      title: 'Security',
      leading: const AppIcon(LucideIcons.shield),
      onTap: () {},
    ),
  ],
)
```

### 6.10 PIN dots and keypad

`AppPinDots` renders `length` dots with `filled` filled (`primary`, or `error`
when `hasError`) and exposes the consumer's `semanticsLabel`. `AppPinKeypad`
renders digits 0–9 and backspace as 64dp semantic buttons with 8dp gaps;
`backspaceLabel` names the backspace button. Both are presentation-only: PIN
logic, lockout and biometrics stay in the app.

```dart
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    AppPinDots(
      length: 4,
      filled: pin.length,
      semanticsLabel: 'Entered ${pin.length} of 4',
    ),
    const SizedBox(height: AppSpacing.lg),
    AppPinKeypad(
      onDigit: (digit) => setState(() => pin += digit),
      onBackspace: () => setState(() => pin = pin.substring(0, pin.length - 1)),
      backspaceLabel: 'Delete',
      enabled: !busy,
    ),
  ],
)
```

### 6.11 Revision history list

`AppRevisionList` renders an append-only list of revisions with a title,
optional subtitle and diff lines per item, dividers only between items, and a
single semantic node per item. Pass ready-formatted strings; the package does
not format dates, money or diffs.

```dart
AppRevisionList(
  emptyText: 'No revisions yet',
  items: const [
    AppRevisionItem(
      title: 'Revision 2 · Edited',
      subtitle: '31.12.2026 · 10:15',
      lines: ['Amount: 100.00 ₽ → 120.00 ₽'],
    ),
    AppRevisionItem(
      title: 'Revision 1 · Created',
      subtitle: '30.12.2026 · 09:00',
    ),
  ],
)
```

### 6.12 Loading skeleton list

`AppSkeletonList` renders a standard list loading placeholder: `itemCount`
(default 4) full-width `AppSkeleton` blocks of `itemHeight` (default 56) with
`spacing` (default `AppSpacing.sm`) and outer `padding` (default
`EdgeInsets.all(AppSpacing.md)`). Blocks are static and excluded from
semantics; `itemCount: 0` renders nothing. Use `AppSkeleton` directly for
custom summary/chart structures.

```dart
const AppSkeletonList(
  itemCount: 4,
  itemHeight: 56,
  spacing: AppSpacing.sm,
  padding: EdgeInsets.all(AppSpacing.md),
)
```

Inside `AppSection` (which already applies horizontal 16dp padding), pass
`padding: EdgeInsets.zero` to avoid a doubled inset.

### 6.13 Inline status message

`AppInlineMessage` renders a compact inline status/error/hint line without a
banner container, for use inside forms and sections. Text and icon use
`resolveStatusToneColor`; without an explicit `icon`, `error` and `warning`
show a leading default icon so meaning never relies on color alone. Action
label and callback are passed as a pair and render as a text `AppButton` with a
≥48dp target; set `liveRegion: true` for dynamic statuses. Use
`AppWarningBanner` for a bordered banner or `AppErrorState` for a full error
state with retry.

```dart
AppInlineMessage(
  message: 'Could not save the backup',
  tone: AppStatusTone.error,
  liveRegion: true,
  actionLabel: 'Retry',
  onAction: retryBackup,
)
```

### 6.14 Category breakdown section

`AppBreakdownSection` renders a titled section of breakdown groups. Each group
can show a donut `AppPieChart` (with `centerLabel`, accessible summary and
reduced-motion support) and rows with a colored badge/icon, label with percent,
optional `badgeLabel` chip, and right-aligned `AppMoneyText` with `tone`.
Grouping, sorting and formatting stay in the app; pass ready strings and a
`share` for slice geometry. Empty groups render nothing unless `emptyText` is
provided.

```dart
AppBreakdownSection(
  title: 'Cashflow breakdown',
  groups: [
    AppBreakdownGroup(
      id: 'expense',
      title: 'Expenses',
      centerLabel: 'Expenses',
      items: const [
        AppBreakdownItem(
          id: 1,
          label: 'Transport',
          amountText: '3 000,00 ₽',
          share: 0.75,
          percentText: '75%',
          icon: LucideIcons.car,
          tone: AppMoneyTone.expense,
        ),
        AppBreakdownItem(
          id: 2,
          label: 'Groceries',
          amountText: '1 000,00 ₽',
          share: 0.25,
          percentText: '25%',
          icon: LucideIcons.shoppingCart,
          tone: AppMoneyTone.expense,
        ),
      ],
    ),
  ],
)
```

## 7. Documentation map

- [doc/README.md](README.md) — contract index and shared rules.
- [foundations.md](foundations.md) — colors, semantic tokens, spacing, shapes,
  typography, contrast and theme tests.
- [primitives.md](primitives.md) — wrappers, layout, buttons, navigation,
  overlays, states and mandatory primitive tests.
- [inputs.md](inputs.md) — inputs, selects, filters and form sections.
- [finance.md](finance.md) — money, assets, operations, goals and summaries.
- [charts.md](charts.md) — chart models, frames, legends and accessibility.
- [patterns.md](patterns.md) — empty/error/confirm patterns and the widget-test
  matrix for new screens.

## 8. Example app

The `example/` directory contains a runnable gallery demonstrating theming,
primitives, inputs, lists, finance widgets and the universal navigation bar:

```sh
cd example
flutter pub get
flutter create --platforms=linux .   # add the platform runner if it is missing
flutter run -d linux
```

Replace `linux` with another platform (for example `android`, `ios`, `macos`,
`windows`, `web`) if needed.

`example/test/` contains a smoke test of the gallery app.

## 9. Development, testing and publishing

From the repository root:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --fatal-infos
(cd example && flutter pub get && flutter analyze --fatal-infos && flutter test)
flutter test
dart pub publish --dry-run
```

- Public API changes update `lib/glfuikit.dart` exports, `doc/*.md`,
  `example/` and `CHANGELOG.md` in the same change.
- Breaking changes follow semantic versioning; public APIs are documented with
  `///`.
- CI runs formatting, analysis for package and example, example tests, package
  tests and `dart pub publish --dry-run`.

## 10. License

MIT — see [LICENSE](../LICENSE).
