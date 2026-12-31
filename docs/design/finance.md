# Finance components

Все денежные строки уже округлены и локализованы feature presentation layer. Компоненты
не выполняют exchange, forecast, sum или goal progress calculations.

## 1. Деньги и метрики

```dart
class AppMoneyText extends StatelessWidget {
  const AppMoneyText(
    this.formattedAmount, {
    super.key, this.tone = AppMoneyTone.neutral, this.style,
    this.textAlign, this.maxLines, this.semanticsLabel,
  });
  final String formattedAmount;
  final AppMoneyTone tone;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final String? semanticsLabel;
}

class AppAmountBlur extends StatelessWidget {
  const AppAmountBlur({
    super.key, required this.child, this.blurSigma = 4,
    this.mask = AppAmountMask.dots, this.textAlign,
  });
  final Widget child;
  final double blurSigma;
  final AppAmountMask mask;
  final TextAlign? textAlign;
}

class AppMoneyDelta extends StatelessWidget {
  const AppMoneyDelta({
    super.key, required this.formattedDelta, required this.directionLabel,
    this.tone = AppMoneyTone.neutral, this.showIcon = true,
  });
  final String formattedDelta;
  final String directionLabel; // «увеличение», «уменьшение», «без изменений»
  final AppMoneyTone tone;
  final bool showIcon;
}

class AppExchangeRateText extends StatelessWidget {
  const AppExchangeRateText({
    super.key, required this.formattedRate, required this.sourceLabel,
    required this.dateText, this.manual = false, this.manualLabel,
  });
  final String formattedRate, sourceLabel, dateText;
  final bool manual;
  final String? manualLabel;
}
```

Ручной курс (`manual: true`) показывает иконку карандаша и добавляет в Semantics
подпись `manualLabel` (по умолчанию `UIKitStrings.manualRate` → «Вручную»), чтобы
пометка ручного курса была доступна TalkBack; визуальный текст при этом не
дублируется в Semantics.

class AppMetric extends StatelessWidget {
  const AppMetric({
    super.key, required this.label, required this.value,
    this.caption, this.icon, this.tone = AppMoneyTone.neutral,
  });
  final String label, value;
  final String? caption;
  final IconData? icon;
  final AppMoneyTone tone;
}

class AppSummaryCard extends StatelessWidget {
  const AppSummaryCard({
    super.key, required this.title, required this.value,
    this.subtitle, this.leading, this.trailing, this.footer, this.onTap,
    this.tone = AppMoneyTone.neutral,
  });
  final String title, value;
  final String? subtitle;
  final Widget? leading, trailing, footer;
  final VoidCallback? onTap;
  final AppMoneyTone tone;
}

class AppCashflowSummary extends StatelessWidget {
  const AppCashflowSummary({
    super.key, required this.incomeText, required this.expenseText,
    required this.netText, required this.periodLabel,
    this.showIncome = true, this.showExpense = true, this.showNet = true,
  }) : assert(showIncome || showExpense || showNet);
  final String incomeText, expenseText, netText, periodLabel;
  final bool showIncome, showExpense, showNet;
}
```

Знак `−` и directionLabel обязательны при уменьшении, цвет не единственный канал. Expense
использует tertiary, error не выбирается. Summary на compact — вертикальные metrics;
expanded — равные column видимых metrics, значения не обрезаются. В журнале
Операций при фильтре вида (24.7) показывается только выбранная метрика
(«Доход» — доход, «Расход» — расход), при «Все» — все три; скрытые метрики и
нули не рисуются.

При скрытых суммах (`AppMoneyVisibility`) `AppMoneyText`/`AppAmountBlur`
рисуют ряд точек `AppAmountBlur.hiddenDots` в области исходной суммы той же
ширины/высоты; маска повторяет её выравнивание `TextAlign.start/end/left/
right/center` с учётом `Directionality` (физические left/right не зависят от
RTL), а fallback без текстового child использует `AppAmountBlur.textAlign`.
`AppMoneyText` пробрасывает свой `textAlign` в маску; суммы, визуально
прижатые вправо в трейлинге/строке (`AppListTile`, `AppAssetListTile`,
`AppOperationListTile`, итоги, аналитика), передают `TextAlign.end`.

## 2. Активы и операции

```dart
class AppAssetListTile extends StatelessWidget {
  const AppAssetListTile({
    super.key, required this.name, required this.kindLabel,
    required this.amountText, this.subtitle, this.baseAmountText,
    this.icon, this.iconColor, this.archived = false, this.archivedLabel,
    this.onTap,
  }) : assert(!archived || archivedLabel != null);
  final String name, kindLabel, amountText;
  final String? subtitle, baseAmountText;
  final IconData? icon;
  final Color? iconColor;
  final bool archived;
  final String? archivedLabel;
  final VoidCallback? onTap;
}

class AppOperationListTile extends StatelessWidget {
  const AppOperationListTile({
    super.key, required this.title, required this.typeLabel,
    required this.icon, required this.amountText,
    required this.dateText, required this.tone,
    this.iconColor,
    this.categoryLabel, this.accountLabel, this.comment,
    this.linkedLabel, this.deleted = false, this.deletedLabel, this.onTap,
  }) : assert(!deleted || deletedLabel != null);
  final String title, typeLabel;
  final IconData icon;
  final Color? iconColor;
  final String amountText, dateText;
  final AppMoneyTone tone;
  final String? categoryLabel, accountLabel, comment, linkedLabel;
  final bool deleted;
  final String? deletedLabel;
  final VoidCallback? onTap;
}

class AppDateHeader extends StatelessWidget {
  const AppDateHeader(this.text, {super.key, this.totalText});
  final String text;
  final String? totalText;
}

class AppCategoryChip extends StatelessWidget {
  const AppCategoryChip({
    super.key, required this.label, this.icon, this.colorKey,
    this.selected = false, this.onSelected, this.archived = false,
    this.archivedLabel,
  }) : assert(!archived || archivedLabel != null);
  final String label;
  final IconData? icon;
  final String? colorKey;
  final bool selected, archived;
  final String? archivedLabel;
  final ValueChanged<bool>? onSelected;
}
```

`colorKey` — hex `#RRGGBB` (26.1) или legacy allowlist semantic key
(`primary|secondary|tertiary|surfaceContainerHighest`), resolver —
`resolveEntityColor` в UIKit theme layer. Неизвестный/пустой key даёт neutral
`onSurfaceVariant`, не исключение; парсинг — `parseEntityHexColor`. `iconKey` из
domain заранее преобразован View в IconData через закрытый mapper feature
presentation; arbitrary code point запрещён.

`AppAssetListTile.iconColor` и `AppOperationListTile.iconColor` красят только
иконку (сумма сохраняет `tone`, актив — дефолтный `primary`). Вызывающий код
передаёт `iconColor` только при заданном цвете сущности (`colorKey == null` →
`iconColor: null`, прежний дефолт); `archived`/`deleted` игнорируют `iconColor` и
приглушают иконку `onSurfaceVariant`.

Operation tile обязательно содержит `typeLabel` + `icon` и включает их в Semantics;
пустые части meta-строки (`dateText`, category/account) опускаются перед `join(' · ')`:
«Доход», «Расход», «Пополнение», «Снятие», «Перевод»; знак суммы также сохраняется.
Сумма операции окрашивается тоном `AppMoneyTone` (income/expense/transfer) через
`resolveMoneyToneColor`; смысловой тон (`income`/`expense`/`transfer`) всегда
сильнее цвета `style`, поэтому стили `textTheme.*` не гасят окраску. Цвет
`style` учитывается только при `tone: neutral` — для deleted/archived приглушения
(`AppMoneyText`, §4).
Archived/deleted labels (`showDeletedBadge: false` скрывает бейдж там, где контекст
задаёт экран, — аудит удалённых) приходят из feature View и показываются визуально + в Semantics.
Linked label поясняет «Влияет на баланс»/«Связано со счётом», но не создаёт вторую сумму
в aggregate.

## 2a. Разбивка сумм по категориям

```dart
final class AppBreakdownItem {
  const AppBreakdownItem({
    required this.id,
    required this.label,
    required this.amountText,
    required this.share,
    this.percentText,
    this.icon,
    this.color,
    this.tone = AppMoneyTone.neutral,
    this.badgeLabel,
    this.semanticLabel,
  });
  final Object id;
  final String label, amountText;
  final double share;
  final String? percentText, badgeLabel, semanticLabel;
  final IconData? icon;
  final Color? color;
  final AppMoneyTone tone;
}

final class AppBreakdownGroup {
  const AppBreakdownGroup({
    required this.id,
    required this.title,
    required this.items,
    this.centerLabel,
    this.showPie = true,
    this.emptyText,
  });
  final Object id;
  final String title;
  final List<AppBreakdownItem> items;
  final String? centerLabel, emptyText;
  final bool showPie;
}

class AppBreakdownSection extends StatelessWidget {
  const AppBreakdownSection({
    super.key,
    required this.title,
    required this.groups,
    this.emptyText,
  });
  final String title;
  final List<AppBreakdownGroup> groups;
  final String? emptyText;
}
```

`AppBreakdownSection` — presentation-секция разбивки сумм по категориям
(`AppSection(header: title)` + группы). Группировка доходов/расходов, сортировка,
форматирование сумм и процентов остаются у потребителя: строки
`AppBreakdownItem` уже готовые (`label`, `amountText`, `percentText`,
`badgeLabel`), `share` используется только для геометрии диаграммы (берётся
по модулю; нулевые/нечисловые сектора скрывает `AppPieChart`). Явный `color`
строки окрашивает и круглый бейдж, и сектор; без него — детерминированная
палитра категорий по индексу (`resolveCategoryPaletteColor`), бейдж строки и
сектор всегда одного цвета. Иконка внутри бейджа опциональна и получает
`contrastOnEntityColor`. `showPie: false` оставляет только строки;
`centerLabel` — подпись в центре кольца; `AppPieChart` получает текстовую
альтернативу `appPieChartSummary('$title: $groupTitle', slices)` и уважает
`MediaQuery.disableAnimations`. Пустые `groups` при `emptyText == null`
скрывают секцию (`SizedBox.shrink`), при заданном `emptyText` показывают
сообщение; пустая группа показывает `group.emptyText` под заголовком.

Строка: `MergeSemantics` объединяет подпись (с процентом в скобках), бейдж
`AppChip` (`badgeLabel`, декоративный — без tap/focus-action), иконку и сумму
`AppMoneyText` с `tone`; `semanticLabel` переопределяет семантику суммы, по
умолчанию читается `amountText`. Цветной бейдж декоративен
(`ExcludeSemantics`). На узкой ширине
или при крупном тексте (проверяется `TextPainter` по фактической ширине
суммы) сумма переносится под подпись, выровненная вправо; на широкой — стоит
в строке справа.

```dart
AppBreakdownSection(
  title: 'Cashflow breakdown',
  emptyText: 'No data yet',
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

## 3. Цели

```dart
class AppGoalCard extends StatelessWidget {
  const AppGoalCard({
    super.key, required this.name, required this.progressText,
    required this.targetText, required this.ratio,
    this.statusLabel, this.deadlineText, this.deficitText,
    this.onTap,
  });
  final String name, progressText, targetText;
  final double ratio;
  final String? statusLabel, deadlineText, deficitText;
  final VoidCallback? onTap;
}
```

Ratio clamp 0…1 для indicator; фактический процент >100 приходит в status/progress text
и не обрезается. Статусы active/achieved/closed различаются label/icon, не только цветом.
При completed ratio=1 semantics содержит target и actual, а не только «100%».

## 4. Общие finance states

- Empty amount не заменяется автоматически на `0`: View передаёт formatted zero или `—`
  с semantics «Нет данных» осознанно.
- Base equivalent скрывается, если равен original currency и не нужен; unavailable курс
  отображается текстом «Курс недоступен», не нулём.
- Ручной курс в `AppExchangeRateText` помечается иконкой и семантической подписью
  `manualLabel` (дефолт `UIKitStrings.manualRate` → «Вручную»), чтобы отличие от
  рыночного было доступно TalkBack.
- Архивный/удалённый стиль использует onSurfaceVariant + badge; disabled != deleted.
- Touchable tile целиком ≥56dp, trailing popup имеет отдельный 48dp target и label.

## 5. Finance tests

- Income/expense/deposit/withdrawal/transfer имеют обязательные typeLabel+icon и разные
  semantics даже в monochrome; expense не error.
- `AppOperationListTile` с tone income/expense/transfer даёт три разных цвета текста
  суммы; deleted — приглушение onSurfaceVariant, а не тон.
- `iconColor` тайлов окрашивает иконку; deleted/archived игнорируют его
  (onSurfaceVariant); без `iconColor` сохраняются прежние tone/primary цвета.
- Очень большая сумма `−123 456 789 012,34 ₽` не overflow при 320dp и 1.3.
- Goal 0%, 75%, 125%, achieved/closed; ratio и semantics корректны.
- Archived asset/category и deleted operation показывают переданные labels визуально и в
  Semantics; missing label при соответствующем flag ловится constructor assertion.
- CashflowSummary stacked/expanded layouts и AppOperationListTile linked/deleted states
  проходят light/dark и длинный русский текст.
- AppBreakdownSection: пустые groups/items (с/без emptyText), группа без
  диаграммы, несколько групп сохраняют порядок, сектора и цвета бейджей
  совпадают, семантика строки включает подпись, процент, бейдж и сумму,
  длинные подписи и бейдж на 320dp/1.3 без overflow, светлая/тёмная темы,
  `disableAnimations` отключает анимацию диаграммы.
