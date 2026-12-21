import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/money_math.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/features/assets/ui/account_form_view_model.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_view_model.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_field.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_category_select.dart';
import 'package:finanseapp/uikit/app_checkbox.dart';
import 'package:finanseapp/uikit/app_currency_select.dart';
import 'package:finanseapp/uikit/app_date_picker_field.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_form_section.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_switch.dart';
import 'package:finanseapp/uikit/app_spinner.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_text_field.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Форма дохода/расхода без влияния на баланс (7.1).
class CashflowFormScreen extends StatefulWidget {
  const CashflowFormScreen({
    super.key,
    required this.viewModel,
    this.propertyId,
  });

  final CashflowFormViewModel viewModel;
  final int? propertyId;

  @override
  State<CashflowFormScreen> createState() => _CashflowFormScreenState();
}

class _CashflowFormScreenState extends State<CashflowFormScreen> {
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  final _comment = TextEditingController();
  CashflowKind _kind = CashflowKind.expense;
  int? _categoryId;
  int? _accountId;
  bool _affectsBalance = false;
  bool _recurring = false;
  LocalDate? _recurringEndDate;
  String _currencyCode = 'RUB';
  LocalDate? _date;
  String? _amountError;
  String? _categoryError;
  String? _rateError;
  String? _accountError;
  String? _endDateError;
  String? _formError;
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _kind = widget.viewModel.initialKind;
    widget.viewModel.load(kind: _kind).then((_) {
      if (!mounted) return;
      final entry = widget.viewModel.entry.value;
      setState(() {
        _date = widget.viewModel.today;
        _kind = widget.viewModel.initialKind;
        if (entry != null) {
          _kind = entry.kind;
          _categoryId = entry.categoryId;
          _accountId = entry.accountId;
          _affectsBalance = entry.affectsBalance;
          _currencyCode = entry.amount.currencyCode;
          _amount.text = MoneyMath.toDecimal(
            entry.amount,
            widget.viewModel.currencyOf(entry.amount.currencyCode),
          ).toString();
          _date = entry.occurredOn;
          _comment.text = entry.comment ?? '';
        }
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _comment.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _setKind(CashflowKind kind) async {
    setState(() {
      _kind = kind;
      _categoryId = null;
      _categoryError = null;
    });
    await widget.viewModel.loadCategories(kind);
  }

  Future<void> _save() async {
    if (_saving || widget.viewModel.busy.value) return;
    final l10n = AppLocalizations.of(context);
    final currency = widget.viewModel.currencyOf(_currencyCode);
    final amount = parseOpeningAmount(_amount.text, currency);
    final amountError = amount == null || amount.minorUnits <= 0
        ? l10n.cashflowErrorAmount
        : null;
    final categoryError = _categoryId == null
        ? l10n.cashflowErrorCategory
        : null;
    final accountError = _affectsBalance && _accountId == null
        ? l10n.cashflowErrorAccount
        : null;
    final dateError =
        _recurring &&
            _recurringEndDate != null &&
            _recurringEndDate!.compareTo(_date!) < 0
        ? l10n.recurringErrorDates
        : null;
    final rawRate = widget.viewModel.isEditing && _currencyCode == 'RUB'
        ? ''
        : _rate.text.trim().replaceAll(',', '.');
    Decimal? manualRate;
    if (!_recurring && _currencyCode != 'RUB' && rawRate.isNotEmpty) {
      manualRate = Decimal.tryParse(rawRate);
      if (manualRate == null || manualRate <= Decimal.zero) {
        setState(() => _rateError = l10n.valuationErrorRate);
        return;
      }
    }
    if (amountError != null ||
        categoryError != null ||
        accountError != null ||
        dateError != null) {
      setState(() {
        _amountError = amountError;
        _categoryError = categoryError;
        _accountError = accountError;
        _endDateError = dateError;
      });
      return;
    }
    setState(() {
      _amountError = null;
      _categoryError = null;
      _accountError = null;
      _endDateError = null;
      _rateError = null;
      _formError = null;
      _saving = true;
    });
    final result = _recurring
        ? await widget.viewModel.saveRecurring(
            kind: _kind,
            categoryId: _categoryId!,
            amount: Money(
              minorUnits: amount!.minorUnits,
              currencyCode: _currencyCode,
            ),
            currencyCode: _currencyCode,
            startDate: _date!,
            endDate: _recurringEndDate,
            comment: _comment.text,
            propertyId: widget.propertyId,
            accountId: _accountId,
            affectsBalance: _affectsBalance,
          )
        : await widget.viewModel.save(
            kind: _kind,
            categoryId: _categoryId!,
            amount: Money(
              minorUnits: amount!.minorUnits,
              currencyCode: _currencyCode,
            ),
            occurredOn: _date!,
            manualRate: manualRate,
            comment: _comment.text,
            propertyId: widget.propertyId,
            accountId: _accountId,
            affectsBalance: _affectsBalance,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result is Failure<int>) {
      final key = result.error.fieldErrors.values.isEmpty
          ? ''
          : result.error.fieldErrors.values.first;
      final message = switch (key) {
        'validationAmountPositive' => l10n.cashflowErrorAmount,
        'validationCategoryKindMismatch' => l10n.cashflowErrorKindMismatch,
        'validationCategoryArchived' => l10n.cashflowErrorCategoryArchived,
        'validationCurrencyMismatch' => l10n.cashflowErrorCurrencyMismatch,
        'validationPropertyAndAccountExclusive' => l10n.cashflowErrorAccount,
        'validationDateInFuture' => l10n.transactionErrorDate,
        'validationRecurringDates' => l10n.recurringErrorDates,
        _ when result.error.code == DomainErrorCode.negativeBalance =>
          l10n.transactionErrorNegativeBalance,
        _ when result.error.code == DomainErrorCode.rateUnavailable =>
          l10n.valuationErrorRate,
        _ => l10n.errorStateMessage,
      };
      setState(() {
        if (result.error.code == DomainErrorCode.negativeBalance) {
          _formError = message;
          return;
        }
        switch (key) {
          case 'validationAmountPositive':
            _amountError = message;
          case 'validationCategoryKindMismatch':
          case 'validationCategoryArchived':
            _categoryError = message;
          default:
            _formError = message;
        }
      });
      return;
    }
    final navigator = Navigator.maybeOf(context);
    if (navigator?.canPop() ?? false) navigator!.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = widget.viewModel;
    return AppScaffold(
      title: vm.isEditing ? l10n.cashflowFormEdit : l10n.cashflowFormNew,
      // Редактирование — L3 под деталями записи: крошки (22.46).
      breadcrumbs: vm.isEditing
          ? [
              AppBreadcrumbItem(
                label: l10n.navOperations,
                onTap: () => context.go(AppRoutes.operations),
              ),
              AppBreadcrumbItem(
                label: l10n.cashflowDetailsTitle,
                onTap: () =>
                    context.go(AppRoutes.cashflowDetailsPath(vm.editingId!)),
              ),
              AppBreadcrumbItem(label: l10n.cashflowFormEdit),
            ]
          : null,
      body: SignalBuilder(
        builder: (context) {
          if (vm.state.value case ViewError(
            errorCode: DomainErrorCode.notFound,
          )) {
            return AppListView(
              children: [
                AppEmptyState(
                  icon: shadcn.LucideIcons.searchX,
                  title: l10n.notFoundTitle,
                  message: l10n.notFoundMessage,
                  actionLabel: l10n.notFoundHome,
                  onAction: () => context.go(AppRoutes.dashboard),
                ),
              ],
            );
          }
          if (vm.state.value is ViewError) {
            return AppErrorState(
              title: l10n.errorStateTitle,
              message: l10n.errorStateMessage,
              errorLabel: l10n.errorLabel,
              retryLabel: l10n.retry,
              onRetry: vm.load,
            );
          }
          if (!_loaded || _date == null) {
            return Center(child: AppSpinner(semanticLabel: l10n.commonLoading));
          }
          final currency = vm.currencyOf(_currencyCode);
          final isRub = currency.code == 'RUB';
          final options = [
            for (final category in vm.categories.value)
              AppCategoryOption(
                id: category.id,
                name: category.name,
                colorKey: category.colorKey,
                archived: category.archivedAt != null,
              ),
          ];
          return AppListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppFormSection(
                title: l10n.cashflowSectionTitle,
                errorText: _formError,
                children: [
                  if (vm.property.value != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          l10n.cashflowPropertyContext(vm.property.value!.name),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        AppText(
                          l10n.cashflowPropertyNoAccount,
                          style: AppTheme.of(context).textTheme.bodySmall
                              .copyWith(
                                color: AppTheme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  AppSegmentedControl<CashflowKind>(
                    segments: [
                      AppSegment(
                        value: CashflowKind.expense,
                        label: l10n.cashflowExpense,
                      ),
                      AppSegment(
                        value: CashflowKind.income,
                        label: l10n.cashflowIncome,
                      ),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (selection) =>
                        _setKind(selection.single),
                  ),
                  if (widget.propertyId == null &&
                      widget.viewModel.entry.value?.propertyId == null)
                    AppSwitch(
                      value: _affectsBalance,
                      label: l10n.cashflowAffectsBalance,
                      onChanged: vm.accounts.value.isEmpty
                          ? null
                          : (value) => setState(() {
                              _affectsBalance = value;
                              _accountError = null;
                              if (!value) {
                                _accountId = null;
                              } else if (_accountId != null) {
                                final account = vm.accounts.value
                                    .where((item) => item.id == _accountId)
                                    .firstOrNull;
                                if (account != null &&
                                    account.currencyCode != _currencyCode) {
                                  _currencyCode = account.currencyCode;
                                  _amount.clear();
                                  _amountError = null;
                                  _rate.clear();
                                  _rateError = null;
                                }
                              }
                            }),
                    ),
                  if (widget.propertyId == null &&
                      vm.accounts.value.isEmpty) ...[
                    AppText(
                      l10n.cashflowNoAccounts,
                      style: AppTheme.of(context).textTheme.bodySmall.copyWith(
                        color: AppTheme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                    AppButton(
                      label: l10n.assetsAddAccount,
                      variant: AppButtonVariant.text,
                      onPressed: () async {
                        await context.push(AppRoutes.accountNew);
                        if (!mounted) return;
                        await vm.load(kind: _kind);
                      },
                    ),
                  ],
                  if (_affectsBalance)
                    AppSelect<int>(
                      label: l10n.cashflowAccountLabel,
                      value: _accountId,
                      hint: l10n.cashflowAccountHint,
                      items: [
                        for (final account in vm.accounts.value)
                          AppSelectItem(
                            value: account.id,
                            label: account.name,
                            subtitle: account.currencyCode,
                          ),
                      ],
                      errorText: _accountError,
                      enabled: _affectsBalance,
                      onChanged: (value) => setState(() {
                        _accountId = value;
                        _accountError = null;
                        final account = vm.accounts.value
                            .where((item) => item.id == value)
                            .firstOrNull;
                        if (account != null &&
                            account.currencyCode != _currencyCode) {
                          _currencyCode = account.currencyCode;
                          _amount.clear();
                          _amountError = null;
                          _rate.clear();
                          _rateError = null;
                        }
                      }),
                    ),
                  AppAmountField(
                    controller: _amount,
                    label: l10n.cashflowAmountLabel,
                    currencySuffix: _currencyCode,
                    maxFractionDigits: currency.fractionDigits,
                    errorText: _amountError,
                    onChanged: (_) => setState(() => _amountError = null),
                  ),
                  AppCurrencySelect(
                    label: l10n.cashflowCurrencyLabel,
                    valueCode: _currencyCode,
                    enabled: !(_affectsBalance && _accountId != null),
                    disabledReason: l10n.cashflowCurrencyFromAccount,
                    items: [
                      for (final item in vm.currencies.value.values)
                        AppCurrencyOption(
                          code: item.code,
                          name: item.name,
                          fractionDigits: item.fractionDigits,
                          enabled: item.isEnabled,
                        ),
                    ],
                    onChanged: (code) => setState(() {
                      _currencyCode = code;
                      _rate.clear();
                      _rateError = null;
                    }),
                  ),
                  AppCategorySelect(
                    label: l10n.cashflowCategoryLabel,
                    valueId: _categoryId,
                    items: options,
                    errorText: _categoryError,
                    onChanged: (id) => setState(() {
                      _categoryId = id;
                      _categoryError = null;
                    }),
                  ),
                  if (options.isEmpty) AppText(l10n.cashflowNoCategories),
                  if (vm.canRepeat)
                    AppCheckbox(
                      value: _recurring,
                      label: l10n.recurringMonthly,
                      onChanged: (value) => setState(() {
                        _recurring = value ?? false;
                        _formError = null;
                        if (!_recurring) {
                          _recurringEndDate = null;
                          _endDateError = null;
                          if (_date!.compareTo(vm.today) > 0) {
                            _date = vm.today;
                          }
                        }
                      }),
                    ),
                  AppDatePickerField(
                    label: _recurring
                        ? l10n.recurringStartDate
                        : l10n.transactionDateLabel,
                    valueText: const DateFormatter().format(_date!),
                    firstDate: DateTime(2000),
                    lastDate: _recurring
                        ? DateTime(2100)
                        : DateTime(vm.today.year, vm.today.month, vm.today.day),
                    onChanged: (value) => setState(() {
                      _date = LocalDate.fromDateTime(value);
                      _formError = null;
                      _endDateError = null;
                    }),
                  ),
                  if (_recurring) ...[
                    AppDatePickerField(
                      label: l10n.recurringEndDateOptional,
                      valueText: _recurringEndDate == null
                          ? l10n.recurringEndNotSet
                          : const DateFormatter().format(_recurringEndDate!),
                      firstDate: DateTime(
                        _date!.year,
                        _date!.month,
                        _date!.day,
                      ),
                      lastDate: DateTime(2100),
                      errorText: _endDateError,
                      onChanged: (value) => setState(() {
                        _recurringEndDate = LocalDate.fromDateTime(value);
                        _endDateError = null;
                      }),
                    ),
                    if (_recurringEndDate != null)
                      AppButton(
                        label: l10n.recurringEndClear,
                        variant: AppButtonVariant.text,
                        onPressed: () =>
                            setState(() => _recurringEndDate = null),
                      ),
                    if (!isRub)
                      AppText(
                        l10n.recurringRateHint,
                        style: AppTheme.of(context).textTheme.bodySmall
                            .copyWith(
                              color: AppTheme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                  ],
                  if (!isRub && !_recurring)
                    AppTextField(
                      label: l10n.valuationRateLabel,
                      controller: _rate,
                      errorText: _rateError,
                      helperText: l10n.valuationRateOptional,
                      onChanged: (_) => setState(() => _rateError = null),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  AppTextField(
                    label: l10n.transactionCommentLabel,
                    controller: _comment,
                  ),
                  AppButton(
                    label: l10n.commonSave,
                    pending: vm.busy.value || _saving,
                    onPressed: vm.busy.value || _saving ? null : _save,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
