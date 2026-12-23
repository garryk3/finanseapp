# PLAN.md — FinanseApp

Живой трекер разработки. Завершённые этапы архивирует `release-manager` после релиза;
нумерация задач и ссылки на бизнес-правила сохраняются.

## Как выполнять задачу

1. Найти только свою секцию (`grep -n -E '^### NN\.' PLAN.md`), прочитать указанные
   архитектурные документы и `Files`. Не переписывать чужие контракты.
2. Сначала написать перечисленный failing test и убедиться в причине падения, затем
   реализовать минимальный объём до pass. Не менять ожидание под ошибочную реализацию.
3. `Files: Create/Modify/Test` — исчерпывающий expected diff, кроме generated l10n/Drift,
   schema dump и обязательной регистрации в DI/router. Не создавать пустые заглушки.
4. Все UI-строки — `lib/l10n/app_ru.arb`, raw Material wrappers — только `lib/uikit/`.
   Domain не импортирует Flutter/Drift/signals; ViewModel получает зависимости конструктором.
5. Общий DoD: format; `flutter analyze --fatal-infos`; `dart analyze lib --fatal-infos`;
   `flutter test`; `flutter build apk --release`; generated файлы проверены; `git diff --check`;
   статус задачи `[x]` + дата до PR. Ревью — **один раз на релиз** по диффу
   `origin/main...release/<version>` (перед слиянием в `main`): `task-reviewer`, при UI — также
   `design-reviewer`; DO NOT SHIP/REDESIGN REQUIRED блокирует, не закрытые `High` из
   APPROVE WITH FIXES обязательны до слияния в `main`. Короткий `android-tester`
   (append-only `TEST_PLAN.md`) — пачкой на этап перед релизным ревью.
6. Каждая задача — ветка `task/<NN.NN>-<slug>` **из `release/<version>`** (PR в `release/<version>`),
   sync только `git merge origin/release/<version>`. Слияние `release/<version>` → `main` — после
   релизного ревью и `plan-review`. Commit message ниже — предложение, не разрешение на commit.
   **Перед PR исполнитель обязан отдельно спросить владельца, запускать ли
   `flutter test integration_test -d linux`.**
7. Если контракт невозможно выполнить, остановиться и зафиксировать blocker; не заменять
   архитектуру молча и не уменьшать тестовое покрытие.

## Индекс этапов

| Этап | Название | Задачи | Статус | Дата |
|---|---|---|---|---|
| 1 | Базовый каркас приложения | 1.1–1.3 | ✅ | 2026-11-15 |
| 2 | Архитектурный комплект и контракты | 2.1–2.5 | ✅ | 2026-11-16 |
| 3 | Ядро, БД, UIKit и навигация | 3.1–3.6 | ✅ | 2026-11-18 |
| 4 | Справочники и курсы валют | 4.1–4.3 | ✅ | 2026-11-18 |
| 5 | Активы и оценки | 5.1–5.4 | ✅ | 2026-11-19 |
| 6 | Транзакции, переводы и аудит | 6.1–6.3 | ✅ | 2026-11-18 |
| 7 | Доходы, расходы и связь со счетами | 7.1–7.4 | ✅ | 2026-11-19 |
| 8 | Финансовые цели | 8.1–8.2 | ✅ | 2026-11-19 |
| 9 | Аналитика и графики | 9.1–9.4 | ✅ | 2026-11-19 |
| 10 | Dashboard, настройки, backup и updates | 10.1–10.6 | ✅ | 2026-11-20 |
| 11 | Сквозное качество и release readiness | 11.1–11.11 | ✅ | 2026-11-20: 11.9 — ручные проверки, не блокировали v1 |
| 12 | Расширения после v1 | 12.1–12.7 | ✅ | 2026-11-21 |
| 13 | Исправления по полному QA-прогону v1 | 13.1–13.9 | ✅ | 2026-11-21 |
| 14 | Инфраструктура релиза | 14.1 | ✅ | 2026-11-21 |
| 15 | Регулярные платежи и капитализация вкладов | 15.1–15.5 | ✅ | 2026-11-22: QA recheck TC-143…145 PASS; короткий QA 10 SKIP, полный QA v0.1.2 не проводился (решение владельца) |
| 16 | Видео-заставка при запуске | 16.1 | ✅ | 2026-11-22 |
| 17 | Числовые поля форм без стартового нуля | 17.1–17.2 | ✅ | 2026-11-22 |
| 18 | Мультивалютные инвестиции, заблокированные активы, аналитика (v0.9.0) | 18.1–18.9 | ✅ | 2026-11-23 |
| 19 | Главная: отступы, подушка безопасности, просроченные счета, разбивка капитала | 19.1–19.4 | ✅ | 2026-11-23 |
| 20 | Исправления по полному QA release candidate v0.9.0 | 20.1–20.2 | ✅ | 2026-11-23 |
| 21 | Смешанные цели, переводы с инвестициями, курсы, приватность сумм, налог, биометрия | 21.1–21.8 | ✅ | 2026-11-27 |
| 22 | Миграция дизайн-системы на shadcn_flutter + доработки по TASKS.md | 22.1–22.82 | ✅ | 2026-12-12…2026-12-21: все 22.1–22.82 закрыты (`[x]`+дата в секциях), PR #98–#184 влиты в `release/0.11.0` |
| 23 | Компактность UI, фильтры, списки и уведомления по TASKS.md | 23.1–23.11 | ✅ | 2026-12-22: все 23.1–23.11 закрыты (`[x]`+дата), PR #186–#196 влиты в `release/0.12.0` |
| 24 | Навигация, компактность, фильтры и перекомпоновка Главной по TASKS.md | 24.1–24.16 | ✅ | 2026-12-23: все 24.1–24.16 закрыты (`[x]`+дата), PR #198–#215 влиты в `release/0.13.0` |

## Текущий этап — этап 24: Навигация, компактность, фильтры и перекомпоновка Главной по TASKS.md

Источник — 10 задач владельца в `TASKS.md` (2026-12-23), два скриншота
(референс нижнего бара и светлая страница «Операции») и последующие UI-фиксы
по скриншотам владельца (24.14–24.15) и релизным ревью (24.16). Всего 16
задач; нумерация продолжает этап 23. Рекомендуемый порядок исполнения с учётом
зависимостей: 24.2 → 24.3 → 24.1 → 24.4 → 24.5 → 24.6 → 24.7 → 24.9 →
24.10 → 24.12 → 24.13 → 24.11 → 24.8 → 24.14 → 24.15 → 24.16 (независимые
задачи можно вести параллельно в отдельных ветках). Попутные QA-хотфиксы
этапа: PR #202 (переходы уведомлений через `go`/`push`), PR #203
(навигация/табы/кнопки и учёт плавающего бара в `AppListView`) и PR #215
(исправления релизных ревью 24.16). Завершённые этапы 1–23 — `PLAN_ARCHIVE.md`.

### 24.1 Навигация: всегда нижний бар, плавающий и полупрозрачный, без подписей — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Для широких экранов убрать
  размещение навбара слева, всегда внизу. Сделать редизайн, как на
  приложенном скриншоте: бар узкий, без надписей (подпись на тач действие в
  тултипе), фон бара с прозрачностью, контент под ним просвечивает, но иконки
  читабельны.»
- **Приоритет/зависимости:** P1; после 24.2 (компактные размеры). Затрагивает
  shell и общий каркас экранов.
- **Диагноз:** `ShellScreen` при ширине `<600dp` ставит `AppNavigationBar` в
  `bottomNavigationBar`, а при `>=600dp` — `AppNavigationRail` слева в `Row`.
  `AppNavigationBar` — shadcn `NavigationBar` с `NavigationLabelType.all`,
  подписями в `FittedBox`, непрозрачным фоном; `AppScaffold` кладёт
  `bottomNavigationBar` в обычные `footers` (резервирует место под бар), а FAB
  позиционирует `Positioned(right: 16, bottom: 16)` без учёта бара.
  `AppNavigationDestination` не содержит поля badge (бейдж непрочитанных — у
  `NotificationBell` в шапке Главной). shadcn `Scaffold` поддерживает
  `floatingFooter: true` — футер поверх контента без резерва высоты.
- **Суть:**
  1. `ShellScreen`: всегда `AppScaffold(body: navigationShell,
     bottomNavigationBar: AppNavigationBar(...))` на любой ширине; удалить
     ветку rail и `lib/uikit/app_navigation_rail.dart` (экспорт в `uikit.dart`,
     упоминания в `primitives.md`/`README.md`), обновить тесты shell/uikit.
  2. `AppNavigationBar`: только иконки, без подписей (`NavigationLabelType.none`
     или `NavigationItem` без label); подпись пункта — в `AppTooltip` и
     семантике (`Semantics(label, selected, button)`), активный пункт —
     primary-цвет/иконка. Бар — узкая плавающая скруглённая «пилюля» с
     горизонтальными отступами от краёв (без растягивания на всю ширину),
     полупрозрачный фон с blur (`BackdropFilter`/`ImageFiltered` + surface-
     токен с alpha, тонкая border/тень); контент просвечивает под баром, иконки
     читабельны на светлой/тёмной теме (контраст проверить). Без градиентов,
     токены темы через `AppTheme`.
  3. `AppScaffold`: при наличии `bottomNavigationBar` включать
     `floatingFooter: true`, чтобы контент уходил под бар; добавить нижний
     отступ контента/списков и подъём FAB над баром с учётом высоты бара и
     `SafeArea`, чтобы последняя строка и FAB не перекрывались (проверить
     текущие `padding bottom: 88` у списков и экраны без FAB). Не ломать
     экраны без нижнего бара.
  4. Бейджи на иконках бара (как на референсе) — вне объёма этой задачи: в
     `AppNavigationDestination` нет badge, бейдж уведомлений остаётся в шапке
     Главной; при необходимости оформить отдельной задачей. Зафиксировать в
     отчёте по задаче.
  5. Тесты: `shell_screen_test.dart` — бар на широкой и узкой ширине, rail
     отсутствует; `primitives_test.dart`/`layout_test.dart` — иконки без
     подписей, tooltip/семантика, полупрозрачный фон/blur, 5 пунктов без
     overflow на 360×640 и масштабе 1.3, FAB не перекрыт баром; обновить
     `primitives.md`/`README.md`, `DESIGN.md` §4 (навигация).
- **Files:** Modify: `lib/app/shell_screen.dart`,
  `lib/uikit/app_navigation_bar.dart`, `lib/uikit/app_scaffold.dart`,
  `lib/uikit/uikit.dart`, `lib/uikit/design/primitives.md`,
  `lib/uikit/design/README.md`, `DESIGN.md`. Delete:
  `lib/uikit/app_navigation_rail.dart`. Test:
  `test/app/shell_screen_test.dart`, `test/uikit/primitives_test.dart`,
  `test/uikit/layout_test.dart`, `test/accessibility/app_accessibility_test.dart`,
  layout-тесты экранов с FAB/списками на 360×640/1.3.
- **DoD:** общий DoD; бар всегда снизу на всех ширинах, `AppNavigationRail`
  удалён; подписей под иконками нет, подписи доступны в tooltip/TalkBack;
  бар плавающий, полупрозрачный с blur, контент виден под ним, иконки
  читабельны; контент и FAB не перекрываются баром; тесты и анализ зелёные.

### 24.2 Компактность: высота контролов 40 → 32 и уменьшение шрифтов/кнопок — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Также давай ещё уменьшим
  размеры кнопок, табов (посмотри реализацию и уточни у меня насколько), если
  сейчас высота 40 - сделать 32. Также соответственно нужно уменьшить еще
  размеры шрифтов, слишком мало информации помещается на экране из-за
  большого шрифта. Оставь большой только там, где это действительно нужно,
  какая-то важная информация.»
- **Приоритет/зависимости:** P0; первая в этапе — от неё зависят 24.1, 24.3,
  24.5–24.7, 24.12, 24.13 (визуальные замеры). Решение владельца по высоте
  зафиксировано: 40dp → 32dp; по шрифтам — «большой только там, где это
  действительно нужно» (крупными оставить заголовок экрана/hero-итог, остальное
  уменьшить).
- **Согласовано с владельцем (2026-12-23):** максимум 26sp. Итоговая шкала:
  метки/xSmall 11, small 12, base/body 13, large 14, xLarge/titleLarge 15,
  h3 17, x2Large/h2 20, x3Large/headline/displaySmall 24, h1 24, x4Large/
  x5Large/display/hero 26 (x6–x9 и h2+ capped 26); p/blockQuote 13,
  inlineCode/textSmall/textMuted 12, lead 14, h4 14, textLarge 15.
- **Диагноз:** `AppSpacing.controlHeight = 40` (23.5) используется в
  `AppSegmentedControl`, `AppTextField`, `AppSearchField`, `AppPeriodField`,
  `AppSelect`/`AppSelectControl`/`AppMultiSelect`, `AppSelectField`,
  `AppFilterField`, `AppFilterBar`/`AppFilterChip` и `AppDatePickerField`.
  `AppSpacing.minTouchTarget = 48` задаёт standalone-кнопки/FAB/primary CTA;
  `AppButton` — `minHeight: 48`. `compactTypography` (23.2) уже уменьшена на
  шаг (xSmall 11, small 13, base 14, large 16, xLarge 17, x2Large 20, x3Large
  24, h1 30, h2 24, p 14). Шкала ставится в shadcn-тему, поэтому контролы
  наследуют размеры.
- **Суть:**
  1. `AppSpacing.controlHeight` 40 → 32; все компактные контролы (табы,
     сегменты, селекты, поля, поиск, период, фильтры, чипы) получают высоту
     32dp; проверить отсутствие обрезки текста/иконок и сохранение минимальных
     зон нажатия (для плотных фильтров допустимо решение владельца 32dp,
     standalone `AppIconButton`/FAB/primary CTA оставить ≥48dp). Для
     `AppButton` (48dp): уменьшить вертикальный padding/визуальную высоту
     кнопок в панелях/фильтрах/карточках до компактной (32–36dp), в формах —
     согласованно, с сохранением hit-area ≥48dp где возможно.
  2. Уменьшить типографическую шкалу ещё на шаг в `AppTextTheme.compactTypography`
     (и `AppTextTheme.fromShadcn`): предложение — xSmall/метки 11, small 12,
     base/body 13, large 14–15, titleLarge 15–16, h1/заголовок экрана 24–26,
     h2 20–21, h3 17–18, display/headline 24–28, p 13; минимальный размер
     11sp; сохранить явные `height` ролей (1.15–1.35), чтобы строки не
     обрезались. Крупными оставить только заголовок экрана/hero-итог (net
     worth) и ключевые суммы; остальное — компактное. Убрать локальные
     `copyWith(fontSize:)` там, где они дают разнобой.
  3. Поджать вертикальные отступы/высоту строк, где после уменьшения шрифтов
     остались пустоты: `AppListTile`/`AppOperationListTile`, `AppSectionHeader`,
     плотные карточки Главной (согласовать с 24.13, не ломать touch target
     списка ≥48dp). Горизонтальный padding экрана 16 не менять.
  4. Обновить `DESIGN.md` §3–§4, `inputs.md`/`foundations.md` (32dp, шкала);
     тесты размеров/типографики (`test/app/theme/**`,
     `test/uikit/primitives_test.dart`, `inputs_test.dart`,
     `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
     `test/accessibility/app_accessibility_test.dart`) и smoke-проверки
     360×640/1.3 на отсутствие overflow на Главной, Операциях, Настройках.
- **Files:** Modify: `lib/app/theme/app_spacing.dart`,
  `lib/app/theme/app_text_theme.dart`, `lib/app/theme/app_shadcn_theme.dart`,
  `lib/uikit/app_segmented_control.dart`, `lib/uikit/app_button.dart`,
  `lib/uikit/app_text_field.dart`, `lib/uikit/app_search_field.dart`,
  `lib/uikit/app_period_field.dart`, `lib/uikit/app_select.dart`,
  `lib/uikit/app_filter_field.dart`, `lib/uikit/app_filter_bar.dart`,
  `lib/uikit/app_filter_chip.dart`, `lib/uikit/app_date_picker_field.dart`,
  `lib/uikit/app_list_tile.dart`, `lib/uikit/app_operation_list_tile.dart`,
  `lib/uikit/app_section.dart`, `DESIGN.md`,
  `lib/uikit/design/foundations.md`, `lib/uikit/design/inputs.md`.
  Test: `test/app/theme/shadcn_theme_test.dart`,
  `test/app/theme/text_theme_test.dart` (или существующие theme-тесты),
  `test/uikit/primitives_test.dart`, `test/uikit/inputs_test.dart`,
  `test/uikit/layout_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/accessibility/app_accessibility_test.dart`
  + smoke-тесты экранов на 360×640/1.3.
- **DoD:** общий DoD; зафиксированное решение 40→32 применено ко всем
  компактным контролам; шкала шрифтов согласована и записана, крупными
  остались только ключевые заголовки/суммы; нет обрезки текста и overflow на
  360×640/1.3; контраст сохранён; `DESIGN.md` актуален; тесты зелёные.

### 24.3 Светлая тема: подписи табов/сегментов не обрезаются снизу — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «На светлой теме в табах
  пропадает нижняя часть текста. См скриншот.» (скриншот светлой страницы
  «Операции»: табы «Доходы / Операции / Регулярные» и сегмент «Все / Доход /
  Расход» обрезаны снизу).
- **Приоритет/зависимости:** P0; после 24.2 (компактные размеры), до 24.5/24.6
  (табы и сегменты Операций).
- **Диагноз:** `AppSegmentedControl` задаёт фиксированную высоту
  `SizedBox(height: controlHeight)` (40 → 32), трек с padding 3, `_trackInsets
  = 8`, `_labelPadding = 8`, сегменты — `SelectedButton` в
  `ButtonGroup.horizontal`. На светлой теме содержимое сегмента/выделенной
  кнопки обрезается по нижней границе (вероятно, из-за padding/высоты
  `SelectedButton`/line-height/клиппинга контейнера); существующие
  `inputs_test.dart` проверяют высоту трека, но не границы текста.
- **Суть:**
  1. Сначала failing-тест на светлой теме: `AppSegmentedControl` с подписями
     (включая `OperationsTabs` и 5 сегментов вида операции) на ширине 360dp,
     `AppShadcnTheme.light()`; проверять, что нижняя граница `RenderParagraph`
     текста каждого сегмента (выбранного и невыбранного) внутри границ
     сегмента/контрола и текст не клиппится (сравнение `tester.getRect`,
     `textPainter`/painter bounds). Проверить также масштаб шрифта 1.3.
  2. Исправить геометрию `AppSegmentedControl`: не фиксировать высоту жёстким
     `SizedBox` (использовать `ConstrainedBox(minHeight: controlHeight)` и
     авто-высоту по содержимому / вертикальный padding так, чтобы строка
     помещалась), пересмотреть padding `SelectedButton`/`AppText`
     `height`/`textHeightBehavior` и отступы трека; сохранить полную ширину
     (22.71), центрирование, отсутствие wrap/overflow и marquee-поведение
     (22.72). Проверить обе темы и `AppSegmentedControl(height: ...)`.
  3. Обновить/добавить тесты `test/uikit/inputs_test.dart`,
     `test/uikit/primitives_test.dart`,
     `test/core/features/cashflow/ui/operations_tabs_test.dart`,
     layout-тест 360×640/1.3; при необходимости обновить `inputs.md`
     (геометрия сегментов).
- **Files:** Modify: `lib/uikit/app_segmented_control.dart` (при необходимости
  `lib/uikit/app_text.dart`, `lib/uikit/design/inputs.md`). Test:
  `test/uikit/inputs_test.dart`, `test/uikit/primitives_test.dart`,
  `test/core/features/cashflow/ui/operations_tabs_test.dart`,
  `test/uikit/layout_test.dart`.
- **DoD:** общий DoD; на светлой и тёмной темах подписи сегментов/табов видны
  целиком (нижняя часть не обрезается), включая выбранный сегмент, 5 пунктов и
  масштаб 1.3; тест-first и тесты зелёные.

### 24.4 Модалка «Все фильтры» на Операциях: селекты кликабельны — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Вкладка операции - не
  работает фильтр все фильтры. После нажатия на фильтр, открывается модалка с
  другими фильтрами, но при клике на них ничего не происходит.»
- **Приоритет/зависимости:** P0; независимая (после 24.2).
- **Диагноз:** `CashflowScreen._openAdvancedFilters()` открывает
  `showAppDialog` с `SignalBuilder` и четырьмя `AppSelect` (категория/свойство/
  счёт — `int`, валюта — `String`). `AppSelectControl` построен на shadcn
  `Select` + попапе (`PopoverConfiguration`, строка ~412 `app_select.dart`);
  из модального диалога клик по селекту не открывает выбор/выбор не применяется
  (вероятно, попап уходит в overlay маршрута под barrier диалога или
  перехватывается hit-test/overlay-слоем). Нужно воспроизвести тестом и
  исправить.
- **Суть:**
  1. Failing widget-тест: открыть `CashflowScreen` (с категориями, валютами),
     нажать «Все фильтры» → модалка; тап по `AppSelect<int>` категории →
     виден попап над диалогом → выбрать категорию → `vm.categoryId` изменился
     и/или чип появился в `AppFilterField`; аналогично валюта (`String`) и
     searchable-селекты свойств/счетов; проверить «Готово» и закрытие.
  2. Исправить хост/порядок overlay: попап селекта должен открываться в
     overlay над диалогом и получать тапы — привести `OverlayConfiguration`/
     `PopoverConfiguration` (`rootOverlay`, `modal`, `overlayBarrier`,
     `barrierDismissable`), `Overlay.of` или локальный overlay диалога в
     согласованное состояние; тап вне попапа закрывает только попап, а не
     диалог; значение применяется немедленно (как `vm.setCategory` и т.д.).
     Не ломать `AppSelect` в обычных формах/фильтрах и `AppMultiSelect`.
  3. Тесты: `test/core/features/cashflow/ui/cashflow_journal_test.dart`
     (сценарий выбора в модалке), `test/uikit/overlays_test.dart` (попап
     селекта поверх диалога/hit-test), `test/uikit/inputs_test.dart` при
     изменении `AppSelect`. Обновить `inputs.md`/`overlays`-контракт при
     изменении поведения.
- **Files:** Modify: `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/uikit/app_select.dart`, при необходимости `lib/uikit/app_dialog.dart`,
  `lib/uikit/app_popup_menu.dart`, `lib/uikit/design/inputs.md`/`README.md`.
  Test: `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/uikit/overlays_test.dart`, `test/uikit/inputs_test.dart`.
- **DoD:** общий DoD; в модалке «Все фильтры» все селекты открываются поверх
  диалога, выбор применяется и отражается в фильтрах/чипах, тап вне закрывает
  попап, «Готово» закрывает модалку; тесты зелёные.

### 24.5 Операции (Доходы и расходы): вид операции — селект в блоке фильтров — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Операции табы
  все/доход/расход заменить на селект и переместить в блок с остальными
  фильтрами.»
- **Приоритет/зависимости:** P1; после 24.2, 24.3; структурно до 24.9.
- **Диагноз:** `CashflowScreen` под `OperationsTabs` всегда показывает
  `AppSegmentedControl<CashflowKind?>` (Все/Доход/Расход) и кнопку
  «Показать все фильтры»; остальные фильтры — в раскрываемой панели
  (`_filtersExpanded`). `CashflowViewModel.additionalFiltersCount` сейчас
  считает query/period/assets и не учитывает `kind`; под табами после
  переноса должно остаться только управление фильтрами (кнопка-переключатель).
- **Суть:**
  1. Заменить сегмент вида операции на `AppSelect` (Все/Доход/Расход) и
     переместить его внутрь блока фильтров (раскрываемая панель с поиском,
     периодом и `AppFilterField`); убрать сегмент из-под `OperationsTabs`.
     Обработать пункт «Все» с `null`-значением: либо явный sentinel/enum
     фильтра с маппингом на `CashflowKind?`, либо поддержать nullable-опцию в
     `AppSelect`/`AppSelectControl`; проверить, что выбор «Все» сбрасывает
     фильтр, а не игнорируется.
  2. Учитывать `kind != null` в счётчике активных фильтров/тексте кнопки
     «Показать все фильтры (N)» и в `filtersActive`/пустых состояниях;
     сброс фильтров (`resetFilters`) сбрасывает и вид операции; состояние
     раскрытия панели не сбрасывает выбранный вид. Под табами остаётся
     переключатель фильтров (и, при необходимости, счётчик).
  3. Строки — существующие ключи `cashflowFilterAll`/`cashflowIncome`/
     `cashflowExpense` или новые в `lib/l10n/app_ru.arb`; удалить
     неиспользуемые ключи/подписи. Обновить
     `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
     `operations_tabs_test.dart`; добавить тесты: по умолчанию вид операции
     скрыт до раскрытия панели, выбор «Доход»/«Расход»/«Все» фильтрует
     список, счётчик учитывает вид, сброс работает, 360×640/1.3 без overflow.
- **Files:** Modify: `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/cashflow/ui/cashflow_view_model.dart`,
  `lib/uikit/app_select.dart` (при необходимости nullable-опция),
  `lib/l10n/app_ru.arb`, `lib/uikit/design/inputs.md`.
  Test: `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/cashflow/ui/operations_tabs_test.dart`,
  `test/uikit/inputs_test.dart` (при изменении `AppSelect`).
- **DoD:** общий DoD; вид операции — селект в блоке фильтров, под табами
  только переключатель фильтров; выбор/сброс/счётчик работают; тесты зелёные.

### 24.6 Операции по активам: вид операции — селект в блоке фильтров — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Операции по активам -
  сделать тоже самое для табов все/пополнения/снятия/...»
- **Приоритет/зависимости:** P1; после 24.5 (общий подход), 24.2/24.3;
  структурно до 24.9.
- **Диагноз:** `TransactionsScreen` под `OperationsTabs` всегда показывает
  `AppSegmentedControl<AssetTransactionKind?>` с 5 пунктами
  (Все/Пополнение/Снятие/Перевод исх./Перевод вх.) и кнопку «Показать все
  фильтры»; `TransactionsViewModel.additionalFiltersCount` считает query/
  period/assets и не включает `kind`. Остальные фильтры — в раскрываемой
  панели с `AppMultiSelect`, `AppPeriodField`, `AppSearchField`.
- **Суть:**
  1. Заменить сегмент вида операции на `AppSelect` в блоке фильтров
     (раскрываемая панель), убрать сегмент из-под табов; пункты «Все» (null),
     Пополнение, Снятие, Перевод исх., Перевод вх. — через существующие
     `transactionsFilterAll`/`Deposit`/`Withdrawal`/`TransferOut`/
     `TransferIn` и l10n; nullable «Все» обработать так же, как в 24.5.
  2. Включить `kind` в счётчик активных фильтров/`filtersActive`/пустые
     состояния/сброс; сохранить состояние раскрытия и выбранные фильтры при
     переключении вкладок. Удалить неиспользуемые ключи l10n.
  3. Обновить `transactions_journal_test.dart`; тесты: вид операции в панели
     фильтров, выбор/сброс/счётчик, 5 опций в селекте, 360×640/1.3 без
     overflow, переключение вкладок сохраняет состояние.
- **Files:** Modify:
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/transactions/ui/transactions_view_model.dart`,
  `lib/l10n/app_ru.arb` (при необходимости `app_select.dart`/`inputs.md`).
  Test:
  `test/core/features/transactions/ui/transactions_journal_test.dart`,
  `test/core/features/transactions/ui/transactions_view_model_test.dart`.
- **DoD:** общий DoD; вид операции — селект в блоке фильтров, под табами
  только переключатель; все 5 вариантов работают и учитываются в счётчике;
  тесты зелёные.

### 24.7 Итоги в ₽: при фильтре вида показывать только выбранную метрику — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Операции. Блок итоги в р.
  При переключении фильтра доходы и расходы нужно оставлять только информацию
  о выборе. То есть когда фильтр в статусе все, то отображается как сейчас.
  Если просматриваем доходы, то отображается только поел доходы (нет расходов
  и итого), иначе получается неверная информация у пользователя есть расходы,
  но при переключении на таб доходы, он видит в этом поле ноль.»
- **Приоритет/зависимости:** P1; после 24.5 (вид операции как селект), может
  вестись параллельно 24.6.
- **Диагноз:** `CashflowScreen._journal` считает
  `CashflowCalculator.totals(entries)` по уже отфильтрованным записям и всегда
  передаёт в `AppCashflowSummary` три метрики (`incomeText`, `expenseText`,
  `netText`) с подписью «Итоги в ₽ · период». При `vm.kind == income` entries
  содержат только доходы, поэтому расход показывается нулём, а итог равен
  доходам — вводит в заблуждение; при `expense` симметрично.
- **Суть:**
  1. В `AppCashflowSummary` добавить возможность показывать подмножество
     метрик (например, `showIncome/showExpense/showNet` или список метрик/
     параметр `metrics`), сохранив текущий вид по умолчанию (все три) и
     адаптивную раскладку (вертикально на узких, колонки на широких).
  2. В `CashflowScreen._journal`: при `vm.kind.value == null` — все три
     метрики как сейчас; при `CashflowKind.income` — только доход (без
     расхода и итога); при `CashflowKind.expense` — только расход (без дохода
     и итога). Подпись периода «Итоги в ₽ · …» сохраняется; маскировка сумм
     (`AppMoneyVisibility`/`AppAmountBlur`) и семантика — без изменений.
  3. Обновить `test/core/features/cashflow/ui/cashflow_journal_test.dart`
     (все три режима, отсутствие лишних метрик/нулей), при изменении
     контракта — `test/uikit/finance_test.dart`; проверить пустой список и
     масштаб 1.3 на 360×640.
- **Files:** Modify: `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/uikit/app_cashflow_summary.dart`, `lib/uikit/design/finance.md` (при
  изменении контракта), `lib/l10n/app_ru.arb` (если нужны новые подписи).
  Test: `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/uikit/finance_test.dart`.
- **DoD:** общий DoD; при «Все» видны три метрики, при «Доход» — только
  доход, при «Расход» — только расход; скрытые суммы не раскрываются; тесты
  зелёные.

### 24.8 Анализ трёх табов «Операций» и предложение по объединению — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Вкладка операции.
  Проанализировать нужность там трёх табов. Доходы и расходы и операции по
  активам - почти не отличаются. Предложи вариант их объединения, или не стоит
  этого делать, проанализируй их отличия. Возможно стоит оставить только два
  таба с операциями и регулярными платежами.»
- **Приоритет/зависимости:** P2; аналитическая, после 24.5–24.7 (актуальная
  структура фильтров). Не блокирует остальные задачи; код по умолчанию не
  меняется.
- **Диагноз:** `/operations` — хост с `OperationsTabs` (3 вкладки:
  `cashflow` — «Доходы и расходы», `transactions` — «Операции по активам»,
  `recurring` — «Регулярные»), переключение через `?tab=`. У вкладок разные
  доменные модели, ViewModel и формы: `CashflowEntry` (доход/расход, категория,
  счёт, свойство, валюта, комментарий; период/поиск/вид/модалка фильтров) vs
  `AssetTransaction` (пополнение/снятие/переводы исх./вх., актив, количество/
  сумма, валюта, комментарий; поиск/вид/активы/период) vs `RecurringRule`
  (шаблоны, расписание, pending). Пересечение — только визуальная оболочка
  журнала и часть фильтров; объединение требует либо общей модели/адаптера
  записей, либо единого UI-журнала с секциями/типами и универсальными
  фильтрами/формами, а также миграции deep-link'ов, аналитики и тестов.
- **Суть:**
  1. Подготовить краткий анализ отличий и пересечений трёх вкладок (таблица:
     модель, операции, фильтры, формы, навигация, deep-link, тесты) и оценить
     варианты: (A) оставить три таба как есть; (B) объединить две вкладки
     операций в одну «Операции» с единым списком/фильтром типа и формами по
     типу, оставив «Регулярные»; (C) оставить 3 домена, но переименовать/
     уточнить подписи и, при необходимости, добавить общий фильтр/переход.
     Учесть трудоёмкость, риски и влияние на 24.5–24.7/аналитику.
  2. Зафиксировать вывод и рекомендацию в `PLAN.md` (этап 24/25) и передать
     владельцу на решение; без явного «объединить» код не менять. При
     согласовании объединения — оформить отдельную задачу с планом и тестами
     (не расширять молча 24.5–24.7).
  3. DoD: анализ с фактами по коду и вариантами, рекомендация и запись
     решения владельца в `PLAN.md`; лишних изменений кода нет.
- **Files:** Modify: `PLAN.md` (итог анализа и решение). Код/тесты — только
  после решения владельца и отдельной задачи (ориентир:
  `lib/core/features/cashflow/ui/operations_tabs.dart`,
  `lib/app/router.dart`, `lib/l10n/app_ru.arb`,
  `test/core/features/cashflow/ui/operations_tabs_test.dart`).
- **DoD:** анализ выполнен и зафиксирован; владелец получил варианты и
  рекомендацию; дальнейшие действия не начаты без его решения.
- **Итог анализа (2026-12-23):**
  - **Общее:** только оболочка — `OperationsTabs`/хост `/operations?tab=`,
    журнальный `AppListView`, паттерн фильтров-панели и FAB добавления.
  - **«Доходы и расходы» (`CashflowEntry`):** категория, доход/расход,
    счёт/недвижимость, `affectsBalance`, связь с `AssetTransaction`
    (`assetTransactionId`) и правилом; фильтры: вид (селект в панели 24.5),
    поиск по комментарию, период, категория/недвижимость/счёт/валюта в модалке;
    итоги в ₽ с адаптацией метрик к виду (24.7); без пагинации.
  - **«Операции по активам» (`AssetTransaction`):** пополнение/снятие/переводы
    (пары `transferOut`/`transferIn`), актив, классификация; фильтры: вид
    (5 опций, селект в панели 24.6), мультиселект активов, период, поиск по
    комментарию; пагинация по 200, без категорий и итогов в ₽.
  - **«Регулярные» (`RecurringRule`):** шаблоны fixed/depositInterest,
    расписание, `lastGeneratedPeriod`, next payment, pending; фильтров и
    итогов нет; создание/редактирование и автогенерация операций.
  - **Формы и маршруты:** разные (`CashflowFormScreen`, `TransactionFormScreen`
    + `TransferFormScreen`, `RecurringRuleFormScreen`; детали/редактирование
    `/cashflow/:id`, `/transactions/:id`, `/transactions/transfer/...`,
    `/recurring/:id`); deep-link с карточки актива ведёт
    `?tab=transactions&assetId=`, уведомления и аудит завязаны на типы записей.
  - **Варианты:** (A) оставить 3 таба — код и маршруты не меняются, риск
    минимальный; (B) объединить `CashflowEntry` и `AssetTransaction` в один
    журнал — нужны общая модель/дедупликация связанных пар (иначе дубли
    `CashflowEntry↔AssetTransaction`), общий фильтр 7 видов, ветвление форм/
    деталей по типу, миграция маршрутов/deep-link/уведомлений/тестов — высокая
    трудоёмкость и риск; (C) оставить 3 домена, но отдельной задачей уточнить
    подписи/подсказки табов, если пользователям неочевидна разница.
  - **Рекомендация:** вариант A (при желании C отдельной задачей).
  - **Решение владельца (2026-12-23):** вариант A — оставить три таба без
    объединения; код и тесты 24.8 не менять.

### 24.9 Общий uikit-механизм: фильтры/табы скрываются вниз и возвращаются на скролле вверх — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Также пересмотреть логику
  фиксации всех фильтров на страницах. Например страница операции. При скролле
  сейчас фиксируется название страницы со стрелкой назад и фильтры. Оставляем
  фиксацию на названии со стрелкой. А фильтры (табы и все фильтры) фиксируем
  только на скролле вверх (распространенный подход, найди похожую реализацию).
  То есть когда пользователь скроллит вниз он не видит фильтры, они уезжают
  наверх. Но когда начинает скроллить наверх, появляются зафиксированные
  фильтры. Это необходимо сделать для всех страниц, где есть фиксированные
  элементы. Оставляем фиксацию только названия и стрелки навигации.»
- **Приоритет/зависимости:** P1; после 24.1 (каркас/FAB/бар), 24.5/24.6
  (финальная структура фильтров Операций); общий primitive — до 24.10.
- **Диагноз:** `AppTopAppBar` (`_CenteredTitleBar`, 48dp) всегда фиксирует
  заголовок и стрелку «назад» — это остаётся. Ниже шапки вне скролла сейчас
  зафиксированы: `CashflowScreen` (табы `OperationsTabs` + переключатель/
  панель фильтров), `TransactionsScreen` (табы + переключатель/панель),
  `RecurringRulesScreen` (табы), `AssetsScreen` (поиск + вид + switch «Только
  активные»), `CategoriesScreen` (сегмент доходы/расходы), `CurrenciesScreen`
  (кнопки «Базовая валюта»/«История курсов»), `SubgroupsScreen` (сегмент
  банки/брокеры). Они занимают постоянную высоту и не дают списку скроллиться
  на весь экран. Внутри списков уже скользят: `NotificationsScreen` (кнопка
  «Отметить все прочитанными»), `ExchangeRateHistoryScreen` (пояснение).
- **Суть:**
  1. Создать в `lib/uikit/` общий primitive (например,
     `AppScrollAwareHeader`/`AppCollapsibleFilterHeader`) — обёртку для
     фиксированного блока под шапкой, который слушает вертикальный скролл
     (`NotificationListener<ScrollNotification>`/`UserScrollNotification`,
     порог направления ~4–8px, без реакции на горизонтальный скролл и
     overscroll): при скролле вниз блок плавно уезжает/сворачивается (место не
     резервируется, список занимает освободившуюся высоту), при скролле вверх
     — закрепляется/появляется; у самого верха списка, при фокусе в поле
     фильтра, раскрытой панели фильтров или открытом поиске всегда видим.
     `AppTopAppBar` не трогать — заголовок и стрелка остаются зафиксированы
     всегда. Учесть `MediaQuery.disableAnimations`/семантику скрытого блока.
  2. Применить primitive к зафиксированным блокам перечисленных экранов:
     `CashflowScreen`, `TransactionsScreen`, `RecurringRulesScreen`,
     `AssetsScreen`, `CategoriesScreen`, `CurrenciesScreen`, `SubgroupsScreen`.
     `AppListView`/скролл-контейнеры сохраняют доступ к элементам; нижний
     padding под FAB/бар (24.1) не ломается. Для табов `OperationsTabs`
     скрывается весь блок табов+переключатель фильтров, а не заголовок.
  3. Обновить контракт в `lib/uikit/design/` (`patterns.md`/`primitives.md`,
     `README.md`), экспорт в `uikit.dart`; тесты primitive: скролл вниз
     скрывает, скролл вверх показывает/закрепляет, у верха/фокусе/раскрытой
     панели видим, горизонтальный скролл не влияет, семантика/анимация,
     360×640/1.3. Тесты экранов: блок фильтров скрывается/возвращается,
     заголовок и стрелка всегда на месте; обновить
     `cashflow_journal_test.dart`, `transactions_journal_test.dart`,
     `assets_screen_test`/`assets_catalog_screen_test`,
     `recurring_rules_test`, тесты категорий/валют/подгрупп.
- **Files:** Create: `lib/uikit/app_scroll_aware_header.dart` (имя по
  результатам проектирования). Modify: `lib/uikit/uikit.dart`,
  `lib/uikit/design/patterns.md`/`primitives.md`/`README.md`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/recurring/ui/recurring_rules_screen.dart`,
  `lib/core/features/assets/ui/assets_screen.dart`,
  `lib/core/features/categories/ui/categories_screen.dart`,
  `lib/core/features/currencies/ui/currencies_screen.dart`,
  `lib/core/features/references/ui/subgroups_screen.dart`.
  Test: новый `test/uikit/scroll_aware_header_test.dart` (или в
  `layout_test.dart`), `test/core/features/cashflow/ui/cashflow_journal_test.dart`,
  `test/core/features/transactions/ui/transactions_journal_test.dart`,
  `test/core/features/assets/ui/*_test.dart`,
  `test/core/features/recurring/**`, тесты категорий/валют/подгрупп.
- **DoD:** общий DoD; заголовок и стрелка зафиксированы всегда; фильтры/табы
  скрываются при скролле вниз и возвращаются/закрепляются при скролле вверх;
  у верха/фокуса/раскрытой панели видимы; primitive переиспользуем и покрыт
  тестами; тесты всех затронутых экранов зелёные.

### 24.10 Распространение scroll-hide/reveal на остальные страницы — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Это необходимо сделать для
  всех страниц, где есть фиксированные элементы. Оставляем фиксацию только
  названия и стрелки навигации.»
- **Приоритет/зависимости:** P1; после 24.9 (primitive).
- **Диагноз:** вне 24.9 остаются: `NotificationsScreen` (кнопка «Отметить все
  прочитанными» над списком, если есть непрочитанные),
  `ExchangeRateHistoryScreen` (пояснение над списком), а также блоки внутри
  скролла: `AnalyticsScreen` (фильтры первым элементом `AppListView`),
  `AssetComparisonScreen` (секция выбора/сегмент/период), `AuditScreen`
  (`_tabs` первым элементом `AppListView`) — они скроллятся с контентом, но
  при скролле вверх должны возвращаться закреплёнными, а не просто уезжать за
  пределы экрана.
- **Суть:**
  1. Применить primitive 24.9 к `NotificationsScreen` и
     `ExchangeRateHistoryScreen` (кнопка/пояснение над списком).
  2. Применить scroll-hide/reveal к блокам фильтров/табов внутри списков
     (`AnalyticsScreen`, `AssetComparisonScreen`, `AuditScreen`): вынести
     header-часть в `AppScrollAwareHeader`/закрепляемый слот так, чтобы при
     скролле вниз она уезжала, а при скролле вверх возвращалась и
     закреплялась под `AppTopAppBar`; сохранить `AppTopAppBar` всегда видимым,
     не ломать пагинацию/`AppListView`, тултипы графиков и выбор элементов.
  3. Тесты: скрытие/показ на каждом экране, поведение у верха, отсутствие
     влияния горизонтального скролла/карусели, 360×640/1.3;
     обновить `analytics_screen_test.dart`, `asset_comparison_*_test`s,
     `audit_screen_test` (или соответствующие), `notifications_screen_test`,
     `exchange_rate_history_test`.
- **Files:** Modify:
  `lib/core/features/notifications/ui/notifications_screen.dart`,
  `lib/core/features/currencies/ui/exchange_rate_history_screen.dart`,
  `lib/core/features/analytics/ui/analytics_screen.dart`,
  `lib/core/features/analytics/ui/asset_comparison_screen.dart`,
  `lib/core/features/audit/ui/audit_screen.dart`,
  при необходимости `lib/uikit/design/patterns.md`.
  Test: `test/core/features/notifications/**`,
  `test/core/features/currencies/**`,
  `test/core/features/analytics/ui/analytics_screen_test.dart`,
  `test/core/features/analytics/ui/asset_comparison_view_model_test.dart`
  и/или widget-тест `asset_comparison_screen`, `test/core/features/audit/**`.
- **DoD:** общий DoD; на всех перечисленных страницах фиксированы только
  заголовок и стрелка; фильтры/табы/кнопки скрываются вниз и возвращаются
  вверх; тесты зелёные.

### 24.11 Главная: убрать строку про увеличение доходов и выровнять иконку подушки — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «блок: доходы и расходы за
  три месяца - убрать текст : надо увеличит доходы для выхода в 0.»; «Также у
  блока подушка безопасности иконку с тултипом выровнять по аналогии с блоками
  налога и активов (у нее отличается отступ сверху)».
- **Приоритет/зависимости:** P1; независимая (после 24.12/24.13 — чтобы
  встраивание в группу «Информация» не переделывать дважды; можно делать
  параллельно).
- **Диагноз:** `DashboardCashflowDifference` в отрицательной ветке рисует
  строку с `l10n.dashboardCashflowDifferenceIncreaseIncome` («Надо увеличить
  доходы для выхода в 0»); ключ используется только там и в тестах.
  `DashboardSafetyCushion` размещает иконку `info` в `Stack`/`Positioned(top:
  -AppSpacing.md, right: -AppSpacing.md)` с резервом `48×48` в `Column`, из-за
  чего верхний отступ иконки отличается от `DashboardTaxEstimate` и
  `DashboardLockedAssets`, где `AppIconButton(info)` стоит в `Row` рядом с
  контентом (`crossAxisAlignment: start`).
- **Суть:**
  1. В `DashboardCashflowDifference` удалить строку
     `dashboardCashflowDifferenceIncreaseIncome` из отрицательной ветки;
     удалить неиспользуемый ключ и его описание из `lib/l10n/app_ru.arb`
     (перегенерировать l10n), обновить
     `dashboard_cashflow_difference_test.dart` (строка отсутствует, остальная
     информация сохраняется).
  2. В `DashboardSafetyCushion` убрать `Stack`/`Positioned`/резерв `48×48`;
     встроить `AppIconButton(info)` в строку заголовка/контента
     `crossAxisAlignment: start` по той же схеме и с теми же отступами, что у
     `DashboardTaxEstimate` и `DashboardLockedAssets`; сохранить tooltip,
     диалог формулы, семантику и скрытие сумм. Если блок встраивается в
     группу 24.13 — согласовать `embedded`-режим без двойной карточки, но
     положение иконки одинаково во всех режимах.
  3. Обновить `test/core/features/dashboard/ui/dashboard_safety_cushion_test.dart`,
     `dashboard_cashflow_difference_test.dart`, `dashboard_screen_test.dart`,
     `test/accessibility/app_accessibility_test.dart` (иконка доступна,
     тултип/диалог работают; нет overflow на 360×640/1.3).
- **Files:** Modify:
  `lib/core/features/dashboard/ui/dashboard_cashflow_difference.dart`,
  `lib/core/features/dashboard/ui/dashboard_safety_cushion.dart`,
  `lib/core/features/dashboard/ui/dashboard_tax_estimate.dart` (только если
  общая обёртка/выравнивание), `lib/l10n/app_ru.arb` и generated l10n.
  Test: `test/core/features/dashboard/ui/dashboard_cashflow_difference_test.dart`,
  `test/core/features/dashboard/ui/dashboard_safety_cushion_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/accessibility/app_accessibility_test.dart`.
- **DoD:** общий DoD; строки «Надо увеличить доходы…» и её l10n-ключа больше
  нет; иконка подушки выровнена как у налога/активов, тултип/диалог работают;
  тесты зелёные.

### 24.12 Главная: график помесячно за год на 100% ширины — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «3 график (по неделям) -
  график также переделать (выводить статистику по месяцам за год, а не
  ределям . сто процентов ширины.»
- **Приоритет/зависимости:** P1; после 24.2 (шрифты/высоты), до 24.13
  (компоновка); можно параллельно 24.11.
- **Диагноз:** `DashboardViewModel._reloadCashflow` подписан на
  `cashflowRepository.watch(CashflowFilter(period: _monthRange))` и считает
  `queries.cashflowSeries` за месяц; `DashboardCashflow` группирует точки
  месяца в недели (`_weeklyGroups`: `(day - 1) ~/ 7`, подпись `dd–dd.mm`,
  `AppChartFrame(title: l10n.dashboardCashflowDynamics «По неделям», height:
  140)`). Заголовок/пустое состояние/периоды привязаны к месяцу. Нужен годовой
  помесячный график (январь–сегодня; 12 месячных слотов при необходимости) во
  всю ширину; `analyticsRange(period: AnalyticsPeriod.year, today: ...)` уже
  даёт диапазон с 1 января по сегодня; `AppCashflowChart` принимает
  `List<AppCashflowBarGroup>`.
- **Суть:**
  1. В `DashboardViewModel` загружать данные графика за год:
     `cashflowSeries(CashflowFilter(period: yearRange))` (январь–сегодня) и
     сводку за тот же период через `queries.cashflow(CashflowFilter(period:
     yearRange))`; пересчёт при изменении операций/курсов/базовой валюты,
     обработка `DomainErrorCode.rateUnavailable`/ошибок как у месячного
     блока. Проверить, что аналитика (`analyticsRange`) и период года
     консистентны.
  2. `DashboardCashflow`: заменить недельную группировку на помесячную
     (`январь…текущий месяц`, до 12 баров; пустые месяцы — нулевые группы/
     по контракту `AppCashflowChart`), подписи/тултипы — месяцы и суммы;
     график на 100% ширины контента (без ограничений ширины секции), высота
     кадра согласована с 140dp/compact; обновить заголовок/подписи l10n
     (`dashboardCashflowDynamics` → «По месяцам»/год, `dashboardCashflowEmpty`
     и т.д.), подпись периода — год (январь–сегодня); при открытии аналитики —
     `?period=year` (или согласованный переход). Сохранить `AppAmountBlur`,
     `accessibleSummary`, скрытие сумм и семантику.
  3. Тесты: `test/core/features/dashboard/ui/dashboard_cashflow_test.dart`
     (помесячные группы, 12 месяцев/январь–сегодня, подписи, 100% ширины,
     пустой год, ошибка курса), VM-тест загрузки года (если есть), обновить
     `dashboard_screen_test.dart` (тексты/график, суммарная ширина); проверить
     360×640/1.3 и широкий экран.
- **Files:** Modify:
  `lib/core/features/dashboard/ui/dashboard_cashflow.dart`,
  `lib/core/features/dashboard/ui/dashboard_view_model.dart`,
  `lib/core/features/dashboard/ui/dashboard_screen.dart` (пропсы/переход),
  `lib/core/features/analytics/logic/analytics_periods.dart` (helper года при
  необходимости), `lib/l10n/app_ru.arb` и generated l10n,
  `lib/uikit/design/charts.md` (если меняется контракт графика).
  Test: `test/core/features/dashboard/ui/dashboard_cashflow_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/core/features/dashboard/ui/dashboard_view_model_test.dart` (или
  аналогичный), `test/uikit/charts_test.dart` (при необходимости).
- **DoD:** общий DoD; на Главной график показывает статистику помесячно за
  год (январь–сегодня) на 100% ширины; подписи/заголовок/период соответствуют
  году; ошибки курса и скрытые суммы обработаны; тесты зелёные.

### 24.13 Главная: компоновка без masonry, группа «Информация» 2×2, цели в 2 колонки, FAB быстрых действий — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (`TASKS.md`): «Перекомпановка главной
  страницы. - Убираем масонри раскладку для широких экранов. - быстрые
  действия выносим в фиксированную кнопку (иконку с плюсом), по аналогии
  страницы добавления актива на странице активы. - Порядок блоков и ширина:
  - 1 обзор (чистый капитал) - сто процентов - 2 денежный поток 100 процентов
  - 3 график ... сто процентов ширины. - 4 создать группу из 4х блоков, в
  которые нужно поместить блоки - доходы и расходы за три месяца,
  заблокированные активы, предполагаемый налог, подушка безопасности. Этот
  блок должен реализовать двухколоночную раскладку, высота каждого блока равна
  максимальной высоте самого высокого блока. Группа визуально снаружи имеет
  такие же стили, как и сейчас одиночный блок (закругления, border и тд).
  Внутри разделяет ячейки тоже стилями с границей. То есть такая таблица из
  4х ячеек 2 на 2. Сделай красиво, ровно и читабельно. Новый блок назвать
  Информация. - 5 Цели, сгруппировать в блок из двух колонок, то есть каждая
  цель на широких экранах занимает пол экрана, на узких весь экран. - 6
  Операции - сто процентов. ... На узких экранах во всех блоках всегда одна
  колонка, там где на широких вторая, переносим ее вниз.»
- **Приоритет/зависимости:** P1; после 24.1 (FAB/бар), 24.2 (компактность),
  24.11/24.12 (финальный контент блоков); основная компоновочная задача.
- **Диагноз:** `DashboardScreen` — `SingleChildScrollView` с `AppMasonryGrid`
  (2 колонки на `>=600dp`), порядок: stale banner → overview →
  `_quickActions` (Wrap из 3 `AppButton` в `AppSection`) → cashflow →
  `DashboardCashflowDifference` → `DashboardLockedAssets` →
  `DashboardOverdueAccounts` → `DashboardSafetyCushion` →
  `DashboardTaxEstimate` → `DashboardGoals` → `DashboardRecentOperations`.
  `DashboardGoals` — вертикальный `Column` карточек. Каждый из 4 блоков
  информации сам оборачивается в `AppSection`+`AppCard`; при встраивании в
  общую группу нужны «embedded»-режимы без двойной рамки/заголовка. Группа
  должна иметь общий внешний вид `AppCard` (радиус/бордер), ячейки 2×2 с
  разделителями и равной высотой в строке; на узких — 1 колонка с переносом
  вниз. `AppMasonryGrid` после удаления с Главной больше нигде не используется
  (проверить grep) — удалить/выпилить из uikit и тестов/доки либо явно
  оставить только если появится другой use-case.
- **Суть:**
  1. Заменить `AppMasonryGrid` на линейную раскладку (скролл-контейнер +
     `Column`, контент ограничен `AppSpacing.contentMaxWidth` и
     `screenPadding`): stale banner (если есть) → 1 «Обзор»
     (`DashboardNetWorth`, 100%) → 2 «Денежный поток» (итоги, 100%) → 3
     «График» (месячный год, 100% ширины; при необходимости разделить
     `DashboardCashflow` на две секции/блока по списку владельца) → 4 группа
     «Информация» → 5 «Цели» → 6 «Операции» (`DashboardRecentOperations`,
     100%). Просроченные счета сохранить в потоке (если показываются) на
     месте блока/рядом с информацией, не теряя условную видимость.
  2. Создать группу «Информация» (новый виджет/`AppInfoGrid` в uikit или
     feature-контейнер на `AppCard`): заголовок секции `l10n.dashboardInfoTitle`
     («Информация»), снаружи — как одиночный `AppCard` (радиус `lg`,
     border, padding); внутри — таблица 2×2 из ячеек
     `DashboardCashflowDifference`, `DashboardLockedAssets`,
     `DashboardTaxEstimate`, `DashboardSafetyCushion` (только присутствующие
     по данным, как сейчас), разделённых тонкими `AppDivider`/границами;
     высота ячеек в строке = максимальной высоте блока в этой строке (в т.ч.
     при скрытых суммах), содержимое без собственных `AppSection`/`AppCard`
     (добавить `embedded`/`borderless`-режим четырём блокам); на `<600dp` —
     одна колонка, вторая переносится вниз без пустых ячеек; читаемо и без
     overflow на 360×640/1.3.
  3. `DashboardGoals`: на `>=600dp` две колонки (каждая цель занимает
     полэкрана/половину контейнера), на `<600dp` — одна колонка; высоты в
     строке выровнять (при необходимости `IntrinsicHeight`/ряд с `Expanded`),
     сохранить лимит 3 цели, кнопки «Все цели»/«Добавить цель»,
     пустое состояние и доступность.
  4. Быстрые действия: удалить `_quickActions`/`Wrap` кнопок и
     `AppSection(dashboardQuickActions)` из потока; в `DashboardScreen` (уже
     `StatefulWidget`) добавить `GlobalKey _fabKey`, `AppScaffold(
     floatingActionButton: AppFloatingActionButton(key: _fabKey, icon:
     LucideIcons.plus, tooltip: l10n.dashboardQuickActions, onPressed:
     _openQuickActions))`; `_openQuickActions` вызывает
     `showAppPopupMenuFrom<String>` с якорём `_fabKey` и пунктами «Доход»
     (`/cashflow/new?kind=income`), «Расход» (`...kind=expense`), «Перевести»
     (`AppRoutes.transferNew`) с иконками как раньше. FAB не перекрывает
     контент/бар (нижний padding с учётом 24.1); ключи l10n
     переиспользовать/удалить неиспользуемые (`dashboardQuickActions` оставить
     для tooltip, если используется).
  5. Если `AppMasonryGrid` больше не используется — удалить
     `lib/uikit/app_masonry_grid.dart`, экспорт `uikit.dart`, упоминания в
     `primitives.md`/`README.md`/`DESIGN.md` §2.3/§4 и тесты в
     `layout_test.dart`; обновить `DESIGN.md` (порядок блоков, группа
     «Информация», FAB, адаптив 1/2 колонки).
  6. Тесты: `dashboard_screen_test.dart` (порядок и 100%-ширина блоков,
     отсутствие masonry/старых кнопок, FAB открывает меню и ведёт на формы,
     группа «Информация» 2×2 с равными высотами в строке/1 колонка на узких,
     цели 2/1 колонки, скрытые суммы, пустые состояния, 360×640/1.3 и
     широкий экран); обновить тесты 4 блоков информации на embedded-режим,
     `test/uikit/layout_test.dart` (удаление masonry/при необходимости тест
     info-grid), `test/accessibility/app_accessibility_test.dart` (порядок
     TalkBack соответствует визуальному).
- **Files (фактические):** Modify:
  `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `dashboard_goals.dart`, `dashboard_cashflow_difference.dart`,
  `dashboard_locked_assets.dart`, `dashboard_tax_estimate.dart`,
  `dashboard_safety_cushion.dart`, `dashboard_cashflow.dart`,
  `lib/uikit/uikit.dart`, `lib/l10n/app_ru.arb` (+ generated l10n),
  `DESIGN.md`, `lib/uikit/design/primitives.md`,
  `docs/architecture/navigation_and_screens.md`; Create:
  `lib/core/features/dashboard/ui/dashboard_info_grid.dart` (feature-контейнер
  на `AppCard`), `lib/uikit/app_equal_height_row.dart` (uikit-примитив равной
  высоты строк, без `IntrinsicHeight`); Delete:
  `lib/uikit/app_masonry_grid.dart` и экспорт.
  Test: `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `dashboard_cashflow_test.dart`, `dashboard_cashflow_difference_test.dart`,
  `dashboard_locked_assets_test.dart`,
  `dashboard_tax_estimate_test.dart`,
  `dashboard_safety_cushion_test.dart`, `test/uikit/layout_test.dart`.
- **DoD:** общий DoD; masonry на Главной нет; порядок 6 блоков соблюдён
  (обзор, денежный поток, график, «Информация», цели, операции) и все на 100%
  ширины; группа «Информация» — карточка 2×2 с разделителями и равной
  высотой ячеек в строке, на узких 1 колонка; цели 2 колонки на широких и 1
  на узких; быстрые действия — FAB с плюсом и меню; FAB/контент не перекрыты
  баром; нет overflow на 360×640/1.3; тесты зелёные.

### 24.14 UI-фиксы после 24.13: иконки/тултип «Заблокированных активов», кнопки резервной копии, базовая валюта над баром — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (скриншоты): иконки тултипов
  информационных блоков должны быть центрированы по вертикали; hover
  «Заблокированных активов» должен покрывать всю активную ячейку и обрезаться
  по радиусу контейнера; тултип должен объяснять, что такое заблокированные
  активы; кнопки резервной копии в Настройках — по центру с нормальным
  отступом (без «дыр» от Expanded); на экране базовой валюты навигационный бар
  не должен перекрывать кнопку сохранения.
- **Приоритет/зависимости:** P1; после 24.13.
- **Суть:**
  1. В embedded-режиме `DashboardLockedAssets`, `DashboardTaxEstimate`,
     `DashboardSafetyCushion` (и в обычной карточке) иконка «i» центрируется
     по вертикали относительно всего содержимого блока; семантика/тултип/диалог
     сохранены.
  2. `DashboardInfoGrid` передаёт внутренние отступы ячеек самим блокам:
     `AppInkWell` у `DashboardLockedAssets` покрывает всю ячейку (включая
     padding), а внешний `AppCard` обрезает hover по `AppRadii.card`.
  3. Тултип `dashboardLockedTooltip`: определение заблокированных активов
     (часть стоимости инвестиций, недоступная по внешним причинам), сумма по
     всем неархивным инвестициям в базовой валюте, процент от инвестиций и
     неизменность стоимости/net worth.
  4. `BackupSection`: на широком экране кнопки «Поделиться / Сохранить файл /
     Импортировать» собраны по центру через `Wrap` с `AppSpacing.sm` между
     ними (без растягивания `Expanded` и больших дыр); на узком — прежняя
     вертикальная раскладка.
  5. `BaseCurrencyScreen`: нижний блок с подсказкой и кнопкой «Сохранить
     базовую валюту» резервирует `AppScaffold.bottomNavigationBarInsetOf`,
     чтобы плавающий навигационный бар его не перекрывал.
  6. Тесты: вертикальное центрирование иконок, геометрия/размер hover-ячейки,
     текст тултипа; центрирование и отступ кнопок backup; кнопка сохранения
     базовой валюты выше навигационного бара.
- **Диагноз:** `DashboardLockedAssets`/`DashboardTaxEstimate`/
  `DashboardSafetyCushion` в embedded-режиме держали иконку в `Row` с
  `CrossAxisAlignment.start`, а `DashboardInfoGrid` добавлял padding снаружи
  ячейки, поэтому `AppInkWell` у `DashboardLockedAssets` не покрывал padding
  ячейки и hover обрезался не по области ячейки. `BackupSection` растягивал
  `AppButton` через `Expanded` в равные трети, а intrinsic-визуал кнопки
  центрировался в каждой трети, образуя большие «дыры». `BaseCurrencyScreen`
  не учитывал `bottomNavigationBarInsetOf` у нижней панели сохранения.
- **Files:** Modify:
  `lib/core/features/dashboard/ui/dashboard_info_grid.dart`,
  `dashboard_cashflow_difference.dart`, `dashboard_locked_assets.dart`,
  `dashboard_safety_cushion.dart`, `dashboard_tax_estimate.dart`,
  `lib/core/features/settings/ui/widgets/backup_section.dart`,
  `lib/core/features/currencies/ui/base_currency_screen.dart`,
  `lib/l10n/app_ru.arb` (+ generated l10n).
  Test: `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `dashboard_safety_cushion_test.dart`, `dashboard_locked_assets_test.dart`,
  `test/core/features/settings/ui/backup_section_test.dart`,
  `test/core/features/currencies/ui/currencies_screen_test.dart`.
- **DoD:** иконки по центру, hover ячейки покрывает её целиком и обрезан
  радиусом карточки, тултип описывает заблокированные активы, кнопки backup
  по центру с нормальным отступом, кнопка сохранения базовой валюты не
  перекрыта баром; тесты зелёные.

### 24.15 UI-фиксы по скриншотам: подписи блоков Главной, списки/кнопки в деталях, возврат со страницы активов — [x] 2026-12-23

- **Источник:** владелец 2026-12-23 (скриншоты): на Главной увеличить шрифт
  подписей блоков («Обзор», «Информация» и т.д.); в деталях операции
  («Доход или расход») верстка списка ревизий и кнопок действий съехала —
  всё сгруппировалось по центру; при переходе на «Активы» с другой страницы
  (например, из списков Операций) нельзя вернуться — нет стрелки «назад».
- **Приоритет/зависимости:** P1; после 24.14 (стек).
- **Суть:**
  1. `AppSectionHeader`/`AppSection` — опциональный `emphasized` (роль
     `titleLarge` 15sp, по умолчанию `titleMedium` 13sp); включить для
     заголовков блоков Главной: «Обзор», «Денежный поток», «Информация»,
     «Цели», «Операции по активам», «Просроченные счета».
  2. `AppButton`: восстановить заполнение ширины в tight-контекстах
     (`Column stretch`/`Expanded`/`ListView`), сохранив intrinsic-минимум
     160dp в свободных (`Row`/`Wrap`) и визуальную высоту 32dp в хит-зоне
     48dp; обновить тест контракта и добавить тест stretch-ширины.
  3. Вынести общий `CashflowRevisionList` (как `AssetRevisionList`): строки
     ревизий выровнены влево с внутренним vertical padding и разделителями;
     использовать в `CashflowDetailsScreen` и `AuditCashflowScreen`.
  4. `ShellScreen` хранит историю переходов между ветками и отдаёт её через
     uikit `AppNavigationBackScope`; `AppTopAppBar` показывает стрелку «назад»
     на корне ветки, если есть предыдущая ветка/экран, и возвращает в неё
     (`goBranch(..., initialLocation: false)`), сохраняя состояние вкладки
     (например, Операции → Активы → назад в Операции).
  5. Тесты: размер заголовков Главной, ширина кнопок в stretch/intrinsic,
     геометрия списка ревизий (левый край + padding), возврат со страницы
     активов на предыдущую ветку, прогон всех гейтов.
- **Диагноз:** `AppSectionHeader` всегда использовал `titleMedium` (13sp).
  `AppButton` после 24.2 оборачивал визуал в `Center(widthFactor: 1)`, из-за
  чего в `Column(stretch)`/`Expanded`/`ListView` кнопки перестали заполнять
  ширину и центрировались узкими; `CashflowDetailsScreen` и
  `AuditCashflowScreen` строили список ревизий в `Column(children: ...)` без
  `crossAxisAlignment: stretch/start` и padding — строки центрировались.
  `AppTopAppBar` показывал стрелку только при `!route.isFirst`, поэтому корень
  ветки shell (например, `/assets` после `context.go` из Операций) не имел
  возврата к предыдущей ветке/экрану и крошек; история переходов shell не
  хранилась.
- **Files:** Modify: `lib/uikit/app_section.dart`, `app_button.dart`,
  `app_top_app_bar.dart`, `uikit.dart`, `lib/uikit/design/primitives.md`,
  `lib/app/shell_screen.dart`, `DESIGN.md`,
  `lib/core/features/cashflow/ui/cashflow_details_screen.dart`,
  `lib/core/features/audit/ui/audit_cashflow_screen.dart`,
  `lib/core/features/dashboard/ui/dashboard_screen.dart`,
  `dashboard_cashflow.dart`, `dashboard_goals.dart`,
  `dashboard_overdue_accounts.dart`, `dashboard_recent_operations.dart`;
  Create: `lib/uikit/app_navigation_back_scope.dart`,
  `lib/core/features/audit/ui/cashflow_revision_list.dart`.
  Test: `test/uikit/primitives_test.dart`,
  `test/core/features/cashflow/ui/cashflow_details_test.dart`,
  `test/core/features/dashboard/ui/dashboard_screen_test.dart`,
  `test/app/router_test.dart`.
- **DoD:** подписи блоков Главной крупнее; кнопки и ревизии в деталях
  выровнены по левому краю/ширине секции, без «кучи» по центру; со страницы
  активов можно вернуться стрелкой «назад»; тесты зелёные.

### 24.16 Исправления по релизным ревью 0.13.0: история shell, inset истории курсов, forceVisible scroll-aware, скрытые суммы/график/сравнение/Back — [x] 2026-12-23

- **Источник:** релизные ревью `task-reviewer` (DO NOT SHIP) и `design-reviewer` (APPROVE WITH FIXES, 7 High) этапа 24 (2026-12-23).
- **Приоритет/зависимости:** P1; блокирует слияние `release/0.13.0` → `main`.
- **Диагноз/Суть:**
  1. `ShellScreen._currentIndex` инициализировался лениво в `didUpdateWidget`
     и терял первый переход ветки: инициализировать в `initState()`; тест
     «Главная → Активы → назад на Главную».
  2. `ExchangeRateHistoryScreen` кнопка «Загрузить ещё» без
     `bottomNavigationBarInsetOf` перекрывалась плавающим баром:
     зарезервировать inset в нижнем padding; тест с shell-баром.
  3. `AppScrollAwareController/Area`: при `forceVisible` (раскрытая панель
     фильтров) игнорировать scroll-уведомления и сохранять visible=true,
     чтобы после сворачивания панели у верха шапка не оставалась скрытой;
     передать `forceVisible` в `AppScrollAwareArea` из экранов/секции, тест.
  4. `AppScaffold`: `floatingFooter: floatingNav` (не `hasBottomNav`), чтобы
     онбординг-футер не получал двойной нижний отступ; `AssetsScreen`
     `forceVisible` только фокус/активный поиск, не все фильтры;
     `AppEqualHeightRow` — зафиксировать контракт relayout в doc-комментарии.
  5. `docs/architecture/navigation_and_screens.md` — актуальное описание shell
     без `AppNavigationRail` (бар всегда нижний, 24.1/24.15).
  6. `DashboardSafetyCushion`: при скрытых суммах тултип/диалог получает
     маску `AppAmountBlur.hiddenDots` вместо реальных сумм; тест.
  7. `DashboardCashflow`: под графиком добавлены `AppChartLegend` (доход/расход)
     и ссылка «Детализация» (`analyticsDetailsPath(period: 'year')`), callback
     `onOpenDetails`; тесты.
  8. `AssetComparisonScreen`: шапка выбора активов ограничена 55% высоты
     экрана и скроллится (вложенные уведомления не прячут шапку), CTA «Перейти
     к активам» — `context.go` вместо `push`; тесты overflow и перехода.
  9. `ShellScreen`: `PopScope` связывает системный Android Back с историей
     веток; тест `handlePopRoute`. `AppTopAppBar` — заголовок страницы
     `headlineSmall` (иерархия над `titleLarge` секций Главной).
  10. `AuditCashflowScreen`/`AuditAssetTransactionScreen`: кнопка «Восстановить»
      и ошибка восстановления получили горизонтальные отступы/error-цвет;
      `primitives.md` (дубль абзаца), `DESIGN.md` (адаптивные сетки) поправлены.
- **Files:** Modify: `lib/app/shell_screen.dart`,
  `lib/core/features/currencies/ui/exchange_rate_history_screen.dart`,
  `lib/uikit/app_scroll_aware_header.dart`,
  `lib/core/features/cashflow/ui/cashflow_screen.dart`,
  `lib/core/features/transactions/ui/transactions_screen.dart`,
  `lib/core/features/assets/ui/assets_screen.dart`,
  `lib/uikit/app_scaffold.dart`, `lib/uikit/app_equal_height_row.dart`,
  `lib/uikit/app_top_app_bar.dart`, `lib/core/features/dashboard/ui/dashboard_safety_cushion.dart`,
  `dashboard_cashflow.dart`, `dashboard_screen.dart`,
  `lib/core/features/analytics/ui/asset_comparison_screen.dart`,
  `lib/core/features/audit/ui/audit_cashflow_screen.dart`,
  `audit_asset_transaction_screen.dart`,
  `lib/uikit/design/primitives.md`, `DESIGN.md`,
  `docs/architecture/navigation_and_screens.md`.
  Test: `test/app/router_test.dart`,
  `test/core/features/currencies/ui/exchange_rate_history_screen_test.dart`,
  `test/uikit/scroll_aware_header_test.dart`,
  `test/core/features/dashboard/ui/dashboard_safety_cushion_test.dart`,
  `dashboard_cashflow_test.dart`, `dashboard_screen_test.dart`,
  `test/core/features/analytics/ui/asset_comparison_view_model_test.dart`.
- **DoD:** все WILL BREAK находки ревью закрыты тестами; гейты зелёные.

Завершённые этапы 1–23 — `PLAN_ARCHIVE.md`.
