// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Валюта как presentation-опция select (код, название, дробные знаки).
class AppCurrencyOption {
  const AppCurrencyOption({
    required this.code,
    required this.name,
    this.fractionDigits = 2,
    this.enabled = true,
  });

  final String code, name;
  final int fractionDigits;
  final bool enabled;
}

/// Выбор валюты. Currency lock (disabled) объясняется текстом
/// [disabledReason] — визуально и в Semantics (inputs.md §3).
///
/// Экраны: AccountForm, InvestmentForm, PropertyForm (валюта актива),
/// ValuationForm (валюта оценки), CurrencyForm, BaseCurrencyScreen.
class AppCurrencySelect extends StatelessWidget {
  const AppCurrencySelect({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.valueCode,
    this.errorText,
    this.enabled = true,
    this.disabledReason,
  });

  final String label;
  final List<AppCurrencyOption> items;
  final ValueChanged<String> onChanged;
  final String? valueCode, errorText, disabledReason;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final locked = !enabled && disabledReason != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(label, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.labelGap),
        AppSelectControl<String>(
          items: <AppSelectItem<String>>[
            for (final item in items)
              AppSelectItem<String>(
                value: item.code,
                label: item.name,
                subtitle: item.code,
                enabled: item.enabled,
              ),
          ],
          value: valueCode,
          enabled: enabled,
          onChanged: onChanged,
          placeholder: '—',
          errorText: errorText,
          triggerLabel: (item) => '${item.label} (${item.value})',
        ),
        if (locked) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            label: disabledReason,
            child: AppText(
              disabledReason!,
              style: textTheme.bodySmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
