import 'dart:async';

import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/ui/notifications_view_model.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Экран ленты уведомлений (23.11).
///
/// При просмотре непрочитанные отмечаются прочитанными (бейдж колокольчика
/// сбрасывается), а после ухода с экрана лента очищается — уведомления
/// «очищаются после просмотра пользователя».
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.viewModel});

  final NotificationsViewModel viewModel;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late NotificationsViewModel _viewModel = widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant NotificationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel..init();
    }
  }

  @override
  void dispose() {
    // После просмотра пользователем лента очищается.
    unawaited(_viewModel.clearAll());
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _open(AppNotification notification) async {
    await _viewModel.markRead(notification.id);
    if (!mounted) return;
    // Уведомления — root-route поверх shell (открывается колокольчиком
    // через push). `push` в route ветки shell (`/assets/:id`, `/goals/:id`,
    // `/operations?...`) создаёт второй экземпляр StatefulShellRoute с теми
    // же navigator key и роняет переход пустым экраном; `go` переключает
    // существующий shell на нужную ветку/экран (24.1.1). Вложенные
    // root-маршруты (детали операции, правило) остаются push поверх ленты.
    switch (notification.type) {
      case AppNotificationType.accountOverdue:
      case AppNotificationType.accountEndingSoon:
        final id = notification.intPayload('accountId');
        if (id != null) {
          context.go(AppRoutes.assetDetailsPath(id));
        }
      case AppNotificationType.autoOperation:
        final entryId = notification.intPayload('cashflowEntryId');
        if (entryId != null) {
          await context.push(AppRoutes.cashflowDetailsPath(entryId));
        } else {
          context.go(AppRoutes.operationsTab(tab: 'cashflow'));
        }
      case AppNotificationType.autoOperationPending:
        final ruleId = notification.intPayload('ruleId');
        if (ruleId != null && ruleId > 0) {
          await context.push(AppRoutes.recurringEditPath(ruleId));
        } else {
          await context.push(AppRoutes.ratesHistory);
        }
      case AppNotificationType.goalReached:
        final id = notification.intPayload('goalId');
        if (id != null) {
          context.go(AppRoutes.goalDetailsPath(id));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.notificationsTitle,
      body: SignalBuilder(
        builder: (context) {
          final vm = _viewModel;
          if (vm.loading.value) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    const AppSkeleton(width: double.infinity, height: 56),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            );
          }
          if (vm.error.value != null) {
            return AppErrorState(
              title: l10n.errorStateTitle,
              message: l10n.errorStateMessage,
              errorLabel: l10n.errorLabel,
              retryLabel: l10n.retry,
              onRetry: vm.init,
            );
          }
          final items = vm.items.value;
          if (items.isEmpty) {
            return AppEmptyState(
              icon: shadcn.LucideIcons.bellOff,
              title: l10n.notificationsEmptyTitle,
              message: l10n.notificationsEmptyMessage,
            );
          }
          final hasUnread = items.any((item) => item.isUnread);
          return AppScrollAwareSection(
            header: hasUnread
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppButton(
                        label: l10n.notificationsMarkAllRead,
                        variant: AppButtonVariant.text,
                        onPressed: () => unawaited(vm.markAllRead()),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            child: AppListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _tile(context, l10n, vm, items[index]),
                  if (index < items.length - 1)
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations l10n,
    NotificationsViewModel vm,
    AppNotification notification,
  ) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final unread = notification.isUnread;
    final date = const DateFormatter().format(notification.occurredOn);
    final name = notification.stringPayload('name') ?? '';
    final reason = _reasonLabel(l10n, notification.stringPayload('reason'));
    final endDate = _formatIsoDate(
      notification.stringPayload('endDate'),
      fallback: date,
    );
    final title = switch (notification.type) {
      AppNotificationType.accountOverdue => l10n.notificationsAccountOverdue(
        name,
        endDate,
      ),
      AppNotificationType.accountEndingSoon =>
        l10n.notificationsAccountEndingSoon(name, endDate),
      AppNotificationType.autoOperation =>
        notification.stringPayload('strategy') == 'depositInterest'
            ? l10n.recurringAutoInterestTitle
            : l10n.notificationsAutoOperationFixed,
      AppNotificationType.autoOperationPending =>
        l10n.notificationsAutoOperationPending(reason),
      AppNotificationType.goalReached => l10n.notificationsGoalReached(name),
    };
    final amount = vm.amountText(notification);
    final icon = switch (notification.type) {
      AppNotificationType.accountOverdue => shadcn.LucideIcons.circleAlert,
      AppNotificationType.accountEndingSoon => shadcn.LucideIcons.clock,
      AppNotificationType.autoOperation => shadcn.LucideIcons.refreshCw,
      AppNotificationType.autoOperationPending =>
        shadcn.LucideIcons.triangleAlert,
      AppNotificationType.goalReached => shadcn.LucideIcons.trophy,
    };
    return AppListTile(
      title: title,
      subtitle: notification.type == AppNotificationType.autoOperation
          ? date
          : null,
      leading: AppIcon(
        icon,
        color: unread ? scheme.primary : scheme.onSurfaceVariant,
      ),
      trailing: amount == null
          ? null
          : AppMoneyText(
              amount,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              textAlign: TextAlign.end,
            ),
      selected: unread,
      onTap: () => unawaited(_open(notification)),
    );
  }

  static String _formatIsoDate(String? iso, {required String fallback}) {
    if (iso == null) return fallback;
    final parts = iso.split('-');
    if (parts.length != 3) return fallback;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return fallback;
    return const DateFormatter().format(LocalDate(year, month, day));
  }

  static String _reasonLabel(AppLocalizations l10n, String? reason) =>
      switch (reason) {
        'rateUnavailable' => l10n.notificationsPendingRateUnavailable,
        'negativeBalance' => l10n.notificationsPendingNegativeBalance,
        'categoryUnavailable' => l10n.notificationsPendingCategoryUnavailable,
        'assetArchived' => l10n.notificationsPendingAssetArchived,
        _ => l10n.notificationsPendingValidation,
      };
}
