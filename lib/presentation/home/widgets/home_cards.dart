import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Nothing booked and nothing offered: one way forward, to Jobs.
///
/// The Home design draws a sample job card here as an illustration. It is left
/// out: PRD §4.2 says never pad with fake shifts, and a ₹ figure on a card a
/// Partner cannot tap reads as one.
class NoWorkCard extends StatelessWidget {
  const NoWorkCard({required this.onSeeJobs, super.key});

  final VoidCallback onSeeJobs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _Tile(
                icon: Icons.event_available_outlined,
                background: palette.sky,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.homeNoWorkTitle,
                style: textTheme.titleLarge?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeNoWorkBody,
              style: textTheme.bodyLarge?.copyWith(color: palette.textMuted),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onSeeJobs,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 58)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(l10n.homeSeeJobs, textAlign: TextAlign.center),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Applications still waiting on ops — a row into the Jobs tab.
class AppliedStrip extends StatelessWidget {
  const AppliedStrip({required this.count, required this.onTap, super.key});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: <Widget>[
                _Tile(icon: Icons.hourglass_top, background: palette.sky),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.homeAppliedCount(count),
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.homeAppliedWaiting,
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: palette.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shifts in a row checked in on time.
///
/// ⚠ A streak is gamification, which BRD §4.2 lists as not built; it is here
/// because the Home design draws it — see CLAUDE.md §7. The server counts the
/// streak; the client only draws it.
class StreakCard extends StatelessWidget {
  const StreakCard({required this.streak, super.key});

  final int streak;

  /// One bar per shift, up to a week's worth.
  static const int _bars = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);
    final filled = streak.clamp(0, _bars);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: palette.warningSurface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.local_fire_department, color: palette.warning),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.homeStreak(streak),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  // Decorative: the sentence above carries the number.
                  ExcludeSemantics(
                    child: Row(
                      children: <Widget>[
                        for (var i = 0; i < _bars; i++) ...<Widget>[
                          if (i > 0) const SizedBox(width: 5),
                          Container(
                            width: 22,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i < filled
                                  ? palette.warning
                                  : palette.divider,
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusPill,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.background});

  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, size: 21, color: AppPalette.of(context).primaryPressed),
  );
}
