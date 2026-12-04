import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../common/empty_state.dart';

/// The Jobs tab from the Home design: open jobs near the Partner, and the
/// ones they applied for.
///
/// ⚠ This tab is self-service browse, which BRD v2.2 §4.2 and PRD §8 list as
/// not built (`[D]`). It exists by decision — see CLAUDE.md §7 — and has no
/// backend: offers are pushed by ops and there is no list-or-apply endpoint.
/// Until there is, the tab shows its empty state.
class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);

    return AnnotatedRegion(
      value: AppTheme.systemOverlay(palette, Theme.of(context).brightness),
      child: ColoredBox(
        color: palette.bg,
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                // Centred when it fits, scrollable when Tamil or a large font
                // size makes it taller than the screen.
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: EmptyState(
                    icon: Icons.work_outline,
                    title: l10n.jobsEmptyTitle,
                    body: l10n.jobsEmptyBody,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
