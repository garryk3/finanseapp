import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:flutter/widgets.dart';

/// Переключатель вкладок журнала операций (`/operations?tab=`).
class OperationsTabs extends StatelessWidget {
  const OperationsTabs({
    super.key,
    required this.current,
    required this.onChanged,
  });

  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSegmentedControl<String>(
      segments: [
        AppSegment(value: 'cashflow', label: l10n.operationsCashflowTab),
        AppSegment(
          value: 'transactions',
          label: l10n.operationsTransactionsTab,
        ),
        AppSegment(value: 'recurring', label: l10n.operationsRecurringTab),
      ],
      // Высотой с полями поиска/селектов (22.60); ширина — на всю
      // ширину контейнера всегда (22.71).
      height: AppSpacing.minTouchTarget,
      selected: {current},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}
