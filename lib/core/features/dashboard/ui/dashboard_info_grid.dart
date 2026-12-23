import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_equal_height_row.dart';
import 'package:flutter/widgets.dart';

/// Группа информационных блоков Главной (24.13): снаружи — одна карточка
/// как одиночный блок, внутри — ячейки с разделителями.
///
/// На широких экранах (`>=600dp`) — таблица в две колонки; высота ячеек в
/// строке равна максимальной высоте блока в этой строке. На узких — одна
/// колонка с переносом второй вниз без пустых ячеек.
class DashboardInfoGrid extends StatelessWidget {
  const DashboardInfoGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final scheme = AppTheme.of(context).colorScheme;
    final twoColumns =
        MediaQuery.sizeOf(context).width >= AppSpacing.twoColumnBreakpoint;
    if (!twoColumns) {
      return AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const AppDivider(),
              _cell(children[i]),
            ],
          ],
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i += 2) ...[
            if (i > 0) const AppDivider(),
            AppEqualHeightRow(
              gap: 1,
              divider: SizedBox(
                width: 1,
                child: ColoredBox(color: scheme.outlineVariant),
              ),
              first: _cell(children[i]),
              second: i + 1 < children.length ? _cell(children[i + 1]) : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(Widget child) =>
      Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: child);
}
