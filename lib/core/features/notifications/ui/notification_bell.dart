import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Колокольчик уведомлений на Главной с бейджем непрочитанных (23.11).
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, required this.repository});

  final NotificationRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    return StreamBuilder<int>(
      stream: repository.watchUnreadCount(),
      initialData: 0,
      builder: (context, snapshot) {
        final unread = snapshot.data ?? 0;
        final tooltip = unread > 0
            ? l10n.notificationsTooltipUnread(unread)
            : l10n.notificationsTooltip;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            AppIconButton(
              icon: shadcn.LucideIcons.bell,
              tooltip: tooltip,
              onPressed: () => context.push(AppRoutes.notifications),
            ),
            if (unread > 0)
              Positioned(
                top: 2,
                right: 2,
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        child: AppText(
                          unread > 9 ? '9+' : '$unread',
                          style: theme.textTheme.labelSmall.copyWith(
                            color: scheme.onPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
