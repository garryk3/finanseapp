import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/settings/ui/about_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// О приложении: назначение, возможности, ограничения и
/// дисклеймер о примерном характере вычислений (10.3, 22.54).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, required this.viewModel});

  final AboutViewModel viewModel;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  void didUpdateWidget(covariant AboutScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
    }
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.aboutTitle,
      body: SignalBuilder(
        builder: (context) => AppListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            AppSection(
              header: l10n.appTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [AppText(l10n.aboutDescription)],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppSection(
              header: l10n.aboutFeaturesTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [AppText(l10n.aboutFeatures)],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppSection(
              header: l10n.aboutLimitationsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [AppText(l10n.aboutLimitations)],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppSection(
              header: l10n.aboutDisclaimerTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [AppText(l10n.aboutDisclaimer)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
