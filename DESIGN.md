# DESIGN.md — FinanseApp

Единый визуальный контракт Android/Linux Flutter-приложения на дизайн-системе
shadcn_flutter (ядро `ShadcnApp`), русская локаль.
Исполнимые API и тесты компонентов находятся в `lib/uikit/design/`. Продуктовый контекст —
`PRODUCT.md`.

## 1. Визуальные принципы

1. **Сначала понятность чисел.** Главное на экране — сумма, период, валюта и источник
   значения. Декор не конкурирует с данными.
2. **Спокойный финансовый инструмент.** Surface hierarchy, тонкие boundaries, умеренный
   accent; никаких градиентных CTA, glassmorphism, glow, confetti и декоративных shadows.
3. **Смысл не только цветом.** Доход/расход/перевод имеют знак, подпись и/или icon;
   статусы имеют текст; графики — legend, markers и text alternative.
4. **Один источник токенов.** Feature UI читает тему только через `AppTheme.of`
   (роли `AppColorScheme`/`AppTextTheme` поверх shadcn-темы), семантику — через
   `AppSemanticColors.of`, пространство — `AppSpacing`/`AppRadii`. Новые hex и
   одноразовые размеры запрещены.
5. **Постепенное раскрытие.** Частые действия доступны сразу, курс/аудит/связи раскрываются
   в details и advanced sections без перегрузки списка.

## 2. Цветовая система

Provisional seed `#2E7D32` сохраняется до отдельного решения владельца; единственный
brand literal — `AppTheme.seedColor` в `lib/app/theme/app_theme.dart`. Light/dark темы —
пресеты Zinc пакета shadcn (`lightZinc`/`darkZinc` в `AppShadcnTheme`) с
`primary` = seed. Роли приложения (`AppColorScheme`, M3-имена): нейтрали берутся из
shadcn `ColorScheme`, акценты (primary/secondary/tertiary/error и контейнеры) —
утверждённая палитра приложения в `lib/app/theme/app_color_scheme.dart`; полную палитру
не угадывать и не копировать вручную.

Semantic mapping:

| Значение | Роль | Обязательное дополнение |
|---|---|---|
| Доход/прирост | primary / AppSemanticColors.income | `+`, icon или «Доход» |
| Расход/уменьшение | tertiary / expense, **не error** | `−`, icon или «Расход» |
| Перевод | secondary / transfer | arrows icon + «Перевод» |
| Успех/достигнуто | primary/success | check + status text |
| Архив/удалено | onSurfaceVariant/surfaceContainerHighest | badge «Архив»/«Удалено» |
| Ошибка/destructive | error/errorContainer | error icon + конкретное сообщение |

`noReleases`, недоступный курс, отрицательный баланс в аналитике и обычный расход не являются
destructive и не окрашиваются error. Контраст текст ≥4.5:1, крупный текст/UI ≥3:1;
проверяется на вычисленных light/dark roles. См. `uikit/design/foundations.md`.

## 3. Типографика и числа

Компактная типографика shadcn (этап 23.2, углублена в 24.2, максимум 26sp,
согласовано с владельцем 2026-12-23): `AppTextTheme.compactTypography`
уменьшает шкалу `Typography` пакета и ставит её в shadcn-тему, поэтому сырые
контролы (табы, селекты, кнопки, поля) берут те же размеры; роли собираются в
`AppTextTheme` под прежними M3-именами (`headlineSmall`, `bodyMedium`, … — см.
`foundations.md` §3).
Шкала примитивов: xSmall/метки 11, small 12, base/body 13, large 14,
xLarge/titleLarge 15, h3 17, h2/x2Large 20, h1/x3Large/headline/displaySmall 24,
x4Large/x5Large/display/hero 26 (x6–x9 capped 26); p/blockQuote 13,
inlineCode/textSmall/textMuted 12, lead 14, h4 14, textLarge 15; минимум 11sp.
Роли: display 26/26/24, headline 24/20/24, title 15/13/12, body 13/12/11,
labels 12/11/11. Явные высоты строк: display 1.15, headline 1.25, title 1.3,
body 1.35, meta 1.3, labels 1.2. Системный масштаб шрифта сохраняется.
Заголовок страницы — headlineSmall top bar (24sp), секции — titleMedium,
основной текст — bodyMedium, meta — bodySmall. Главная сумма headlineSmall с
tabular figures, сумма списка titleSmall. Локальные `copyWith(fontSize:)` не
используются — только роли темы.

- Русские labels не сокращаются до непонятных аббревиатур. Валюта и знак не отрываются от
  суммы; тысячи и decimal separator форматирует presentation layer.
- При 1.3 текст переносится. В details суммы доступны полностью; ellipsis в списке имеет
  полный semanticsLabel и раскрытие по tap.
- Не использовать uppercase для длинных русских labels, letter spacing самостоятельно не
  увеличивается.

## 4. Размеры, сетка и поверхности

- Spacing scale 4/8/12/16/24/32/48. Compact screen 16, expanded 24; form max width 640,
  content max 1200.
- Card radius 16, default padding 12 (компактные карточки этапа 23.2), border
  outlineVariant, elevation 0. Заголовок секции: сверху 12, снизу 4 (24.2);
  masonry/секции Главной: 12 compact / 16 expanded; поля формы разделяются 12dp;
  связанные элементы 8/12dp.
- Bottom NavigationBar на всех ширинах (боковой rail удалён в 24.1): плавающая
  «пилюля» max 480dp с отступами 16dp от краёв и нижним зазором 8dp поверх SafeArea,
  полупрозрачный blur-фон (`surface` 78% + рамка `outlineVariant`, без градиентов),
  только иконки с tooltip/Semantics, по центру пунктов; активный пункт —
  primary-иконка, невыбранный — `onSurfaceVariant`; фон/hover/selected-подсветки
  контейнера нет. Пять destinations в фиксированном порядке. Контент уходит под бар;
  `AppListView` автоматически добавляет высоту бара + SafeArea к нижнему padding
  (последние поля/кнопки форм и списков не перекрываются), FAB поднят над баром.
- Dashboard на expanded использует две колонки, forms остаются одной колонкой. Единая
  точка входа сетки — `AppAdaptiveGrid` (uikit): `<600dp` одна колонка, `>=600dp` две
  (fold/планшет), центрирование contentMaxWidth/formMaxWidth. Приложение зафиксировано
  в вертикальной ориентации (`screenOrientation="portrait"`); адаптивность — по ширине,
  не по повороту.
- Touch targets ≥48×48dp и gaps ≥8dp. List tiles ≥48dp (вертикальный padding 6dp у
  `AppListTile`, 8dp у `AppOperationListTile`); standalone иконки, FAB и primary CTA —
  ≥48dp; иконка в trailing имеет собственный target и tooltip.
- Компактные контролы фильтров и форм — единая высота 32dp (`AppSpacing.controlHeight`,
  24.2, снижено с 40dp): табы/сегменты, селекты и мультиселекты, текстовые поля и поиск,
  период, поле фильтров, чипсы фильтров и поле даты. Это осознанное исключение из 48dp
  по решению владельца; кнопка очистки поиска сохраняет ширину ≥48dp,
  standalone-действия — ≥48dp. `AppButton` — визуальная высота 32dp
  (`compactButtonHeight`) внутри хит-зоны 48dp (`minTouchTarget`); action-кнопки
  (`filled`/`tonal`/`outlined`/`destructive`) — не уже 160dp (`buttonMinWidth`,
  24.1.1), `text` — по содержимому.

## 5. Компонентные правила

- **Buttons:** primary filled AppButton только для главного Save/Create; tonal для
  вторичных/backup/update; text для навигационных действий; destructive только delete/
  replace. Pending spinner сохраняет ширину и блокирует повтор.
- **Cards/lists:** AppCard/AppListTile, один primary tap на tile, overflow menu для редких
  действий. Summary value визуально важнее metadata, но не за счёт микроскопического meta.
- **Forms:** AppFormSection и labels над inputs. Errors inline и сохраняются до исправления.
  Currency lock объясняется текстом. Date/amount/currency имеют специализированные inputs.
- **Dialogs/sheets:** конкретный title, последствие и named action. Import/destructive delete
  нельзя подтвердить случайным tap по barrier. Blocking restore не закрывается.
- **Feedback:** первичный loading skeleton, локальный error+retry, пустое состояние с одним
  CTA. Тост (`showAppSnackBar` на shadcn `showToast`) — только дополнительное
  подтверждение, не единственная ошибка.

Полные сигнатуры — `primitives.md`, `inputs.md`, `finance.md`, `patterns.md`.

## 6. Финансовые экраны

### Dashboard

Порядок: баннер устаревших курсов (если есть; с действием обновления) → Net worth +
базовая валюта/дата → колокольчик уведомлений с бейджем непрочитанных (ведёт в ленту
событий; после просмотра лента очищается) → quick add → cashflow года с помесячным графиком (недоступный курс — inline-состояние
вместо блока) → разница доходов и расходов за 3 месяца → заблокированные активы (если есть отметки; сумма и доля от инвестиций
с тултипом) → просроченные счета (если есть) → подушка безопасности (если есть) →
предполагаемый налог (если есть неархивные счета и ненулевая база процентов по вкладам
за текущий год: read-only сумма налога по ставке из Настроек и база под ней; инфо-кнопка
открывает формулу, недоступный курс — inline-состояние вместо блока) → цели →
последние операции. На широкой компоновке (masonry, ≥600dp) блоки визуально
распределяются по колонкам по высоте; порядок выше — логический порядок списка,
в нём же блоки обходит TalkBack (см. принятое отступление в §8). Нули при
пустой БД честны и не заменяются декоративной демо-статистикой. Cards ведут к уже
отфильтрованным данным. Тумблер скрытия сумм в шапке: иконка показывает действие
(eyeOff — «скрыть», eye — «показать», как у остальных тумблеров), тултип ему соответствует;
состояние сессионное и не персистится.

### Активы

Единый список/segments счетов, инвестиций, недвижимости. Tile: icon, name, subgroup/kind,
исходная стоимость; base equivalent secondary. Details объясняет состав стоимости и даёт
операции/оценки. Прогноз вклада визуально отделён от фактического баланса словом «Прогноз».

### Операции

Переключатель «Доходы и расходы / Операции по активам / Регулярные» внутри раздела;
на узких экранах сегменты делят ширину поровну без горизонтального скролла, подписи
центрируются и обрезаются с ellipsis (по наведению — `OverflowMarquee`, 22.71–22.72/22.80).
Под табами по умолчанию виден только переключатель «Показать все фильтры»; фильтры
свёрнуты в панели под кнопкой со счётчиком активных: вид операции — селект
«Все / Доход / Расход» в «Доходы и расходы» (24.5) и «Все / Пополнение / Снятие /
Перевод исх. / Перевод вх.» в «Операции по активам» (24.6), плюс активы, период,
поиск и чипы. Группировка по датам,
amount alignment по цифрам. Связанная операция имеет badge, но один
журнал не превращается в двойной итог другого. Transfer использует двунаправленную icon.

### Цели

Progress bar + exact current/target/status. При >100% bar полон, текст показывает фактический
процент/surplus. Closed/achieved отличаются labels; archived linked assets явно отмечены.

### Уведомления

Лента событий открывается колокольчиком с бейджем непрочитанных на Главной.
Непрочитанные выделены фоном, прочитанные — приглушены; действия «Прочитать все»
и переход к связанной сущности (счёт, операция, правило, цель). После ухода с
экрана лента очищается (`clearedAt`), dedupe-ключи сохраняются, чтобы повторный
sync не воскрешал просмотренные события. Тексты локализуются в UI из payload.

### Настройки

Секции «Отчёты», «Отображение», «Резервная копия», «О приложении». «Отображение» —
переключатель «Скрывать суммы при входе»: начальное состояние блюра сумм на Главной
(D21.4). Backup actions — три равноправные
кнопки с upload/save/download icons, при узком экране vertical/full width. Предупреждение
о незашифрованном финансовом файле и замене данных видно до действия. Версия и статус
проверки обновления не имеют ложного зелёного success до ответа.

## 7. Графики

Line chart для net worth, grouped bars для income/expense. ChartSeriesColors из theme;
series различаются labels/dash/markers. Tooltip показывает exact formatted values, axes не
перегружены. Для net worth под графиком доступен expandable text list тех же точек; для
cashflow текстовая альтернатива — отдельная страница «Детализация» (ссылка под графиком).
Empty/single/zero range обрабатываются без бесконечных coordinates. Подробнее — `charts.md`.

## 8. Accessibility и platform

- WCAG 2.2 AA, Semantics labels/values, keyboard focus и activation, TalkBack порядок совпадает
  с визуальным. Единственное принятое отступление — `AppMasonryGrid` на Главной при ≥600dp:
  блоки визуально распределяются по колонкам по высоте, а обход TalkBack остаётся логическим
  порядком списка (§6); при <600dp — одна колонка, порядки совпадают. Icon-only actions имеют tooltip; плашка — нейтральная
  `inverseSurface`, компактная, над целью у FAB и без визуальной плашки у кнопки
  «назад» (только семантика); errors связаны с полем.
- Обязательные проверки light/dark, 320dp, font scale 1.3, длинный русский текст, keyboard,
  system insets, Android Back и Remove animations.
- Charts/import warning/destructive confirmations/form errors дополнительно проходят manual
  TalkBack сценарии. Offline не лишает доступа к локальным данным.

## 9. Definition of Done дизайна

- Использованы существующие UIKit contracts; новый primitive добавлен через отдельный
  контракт и тест, а не скопирован локально.
- Нет сырых виджетов дизайн-систем (`package:flutter/`, `package:shadcn_flutter/`)
  вне `lib/uikit` и theme-зон, нет hex/gradient/glass в feature UI, нет
  error-color для обычного расхода.
- Все states и accessibility matrix из `patterns.md` проверены; design-reviewer получил
  только diff UI/docs: вердикт не `REDESIGN REQUIRED`, а не закрытые `High` из
  `APPROVE WITH FIXES` исправлены до слияния в `main`.
