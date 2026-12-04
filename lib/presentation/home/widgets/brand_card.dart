import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/brand.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/work_summary.dart';
import '../../../domain/entities/worker_status.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/money.dart';
import 'home_parts.dart';

/// The ink card at the top of Home: brand, greeting, name, today's date and
/// area, where the Partner stands with ops, and — once they have worked —
/// their month in three numbers.
///
/// ⚠ The numbers (earnings, jobs, rating) are the Home design's, kept by
/// decision against PRD §3's "no home dashboard" — see CLAUDE.md §7.
class BrandCard extends StatelessWidget {
  const BrandCard({
    required this.now,
    required this.name,
    required this.areaLabel,
    required this.status,
    required this.summary,
    required this.onOpenHelp,
    super.key,
  });

  final DateTime now;
  final String? name;
  final String? areaLabel;
  final WorkerStatus? status;
  final WorkSummary? summary;

  /// Null hides the help button — there is no Help screen (S-30) to open yet.
  final VoidCallback? onOpenHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final textTheme = Theme.of(context).textTheme;
    final border = BrandCardColors.border(Theme.of(context).brightness);
    final date = DateFormat.MMMEd(localeTag(context)).format(now);
    final greeting = switch (now.hour) {
      < 12 => l10n.homeGreetingMorning,
      < 17 => l10n.homeGreetingAfternoon,
      _ => l10n.homeGreetingEvening,
    };
    final muted = textTheme.bodyMedium?.copyWith(
      color: BrandCardColors.textMuted,
      fontWeight: FontWeight.w500,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: BrandCardColors.body,
        borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: BrandCardColors.line,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user,
                  size: 18,
                  color: BrandCardColors.text,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                Brand.name,
                style: textTheme.titleSmall?.copyWith(
                  color: BrandCardColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (onOpenHelp != null)
                IconButton(
                  onPressed: onOpenHelp,
                  tooltip: l10n.homeHelp,
                  style: IconButton.styleFrom(
                    backgroundColor: BrandCardColors.line,
                    foregroundColor: BrandCardColors.text,
                  ),
                  icon: const Icon(Icons.support_agent),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(greeting, style: muted),
          if (name != null)
            Semantics(
              header: true,
              child: Text(
                name!,
                style: textTheme.headlineMedium?.copyWith(
                  color: BrandCardColors.text,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: BrandCardColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  areaLabel == null
                      ? date
                      : l10n.homeDateArea(date, areaLabel!),
                  style: muted,
                ),
              ),
            ],
          ),
          if (_pill(l10n) case final pill?) ...<Widget>[
            const SizedBox(height: 16),
            pill,
          ],
          if (summary != null) ...<Widget>[
            const SizedBox(height: 18),
            _Stats(summary: summary!, now: now),
          ],
        ],
      ),
    );
  }

  /// Vetting pending, or vetted with no work yet. Nothing for any other
  /// status: an unknown one is never shown as verified.
  Widget? _pill(AppL10n l10n) {
    if (status == WorkerStatus.pendingVetting) {
      return _StatusPill(
        icon: Icons.hourglass_top,
        label: l10n.homeStatusPending,
        background: BrandCardColors.pendingPill,
        foreground: BrandCardColors.pendingPillText,
      );
    }
    if (status == WorkerStatus.active && summary == null) {
      return _StatusPill(
        icon: Icons.verified,
        label: l10n.homeStatusVerified,
        background: BrandCardColors.verifiedPill,
        foreground: BrandCardColors.verifiedPillText,
      );
    }
    return null;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: foreground),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Stats extends StatelessWidget {
  const _Stats({required this.summary, required this.now});

  final WorkSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final locale = localeTag(context);
    final month = DateFormat.MMM(locale).format(summary.month ?? now);
    final rating = summary.rating;

    final cells = <Widget>[
      _StatCell(
        value: Text(formatRupees(context, summary.monthEarnedPaise)),
        label: l10n.homeStatEarned(month),
      ),
      _StatCell(
        value: Text(
          NumberFormat.decimalPattern(locale).format(summary.jobsDone),
        ),
        label: l10n.homeStatJobsDone,
      ),
      if (rating != null)
        _StatCell(
          value: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(NumberFormat('0.0', locale).format(rating)),
              const SizedBox(width: 3),
              // Decorative; the label says what the number is.
              const ExcludeSemantics(
                child: Icon(Icons.star, size: 17, color: BrandCardColors.text),
              ),
            ],
          ),
          label: l10n.homeStatRating,
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: BrandCardColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var i = 0; i < cells.length; i++) ...<Widget>[
              if (i > 0)
                const VerticalDivider(width: 1, color: BrandCardColors.line),
              Expanded(flex: i == 0 ? 5 : 4, child: cells[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final Widget value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          DefaultTextStyle.merge(
            style: textTheme.titleLarge?.copyWith(
              color: BrandCardColors.text,
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            // A number never wraps; at large text sizes in a narrow cell it
            // scales down instead of overflowing. The label below still wraps.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: value,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: BrandCardColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
