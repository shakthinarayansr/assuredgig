import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/worker_status.dart';
import '../../l10n/app_localizations.dart';
import 'bloc/partner_header_cubit.dart';
import 'home_feed.dart';
import 'widgets/brand_card.dart';
import 'widgets/home_cards.dart';
import 'widgets/home_parts.dart';
import 'widgets/shift_cards.dart';
import 'widgets/vetting_card.dart';

/// The Home tab — where the app lands after login.
///
/// ⚠ Built to the Home design (Home / Jobs / Profile), which departs from PRD
/// v2.2 §3 ("no home dashboard") by decision — see CLAUDE.md §7.
///
/// The order is fixed by urgency, as the design states it: today's shift and
/// its check-in, then offers with a reply deadline, then what is booked, then
/// the record. A Partner still being vetted sees what happens next instead of
/// an empty list.
///
/// Who the Partner is comes from [PartnerHeaderCubit], which the shell
/// provides; everything else comes in as [feed].
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.feed,
    required this.onOpenJobs,
    this.onOpenApplied,
    this.onOpenHelp,
    this.onCallUs,
    this.onCheckIn,
    this.onAcceptOffer,
    this.onDeclineOffer,
    this.clock = DateTime.now,
    super.key,
  });

  final HomeFeed feed;
  final VoidCallback onOpenJobs;

  /// The callbacks below are null until the screen behind them exists; each
  /// widget hides or disables its control rather than offering a dead end.
  final VoidCallback? onOpenApplied;
  final VoidCallback? onOpenHelp;
  final VoidCallback? onCallUs;
  final VoidCallback? onCheckIn;
  final ValueChanged<String>? onAcceptOffer;
  final ValueChanged<String>? onDeclineOffer;

  /// Injectable for tests; the greeting and countdowns read it.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);
    final header = context.watch<PartnerHeaderCubit>().state;
    final now = clock();
    final vetting = header.status == WorkerStatus.pendingVetting;
    final today = feed.today;
    final summary = feed.summary;

    final sections = <Widget>[
      BrandCard(
        now: now,
        name: header.name,
        areaLabel: header.areaLabel,
        status: header.status,
        summary: summary,
        onOpenHelp: onOpenHelp,
      ),
      if (vetting) VettingCard(onPreviewJobs: onOpenJobs, onCallUs: onCallUs),
      if (today != null)
        TodayCard(booking: today, now: now, onCheckIn: onCheckIn),
      if (feed.offers.isNotEmpty)
        _Section(
          label: SectionLabel(
            text: l10n.homeNeedsReply,
            trailing: CountBadge(count: feed.offers.length),
          ),
          children: <Widget>[
            for (final offer in feed.offers)
              OfferCard(
                offer: offer,
                now: now,
                onAccept: onAcceptOffer == null
                    ? null
                    : () => onAcceptOffer!(offer.id),
                onDecline: onDeclineOffer == null
                    ? null
                    : () => onDeclineOffer!(offer.id),
              ),
          ],
        ),
      if (feed.upcoming.isNotEmpty)
        _Section(
          label: SectionLabel(
            text: l10n.homeUpcoming,
            trailing: Expanded(
              child: Text(
                l10n.homeBookedCount(feed.upcoming.length),
                textAlign: TextAlign.end,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: palette.textMuted),
              ),
            ),
          ),
          children: <Widget>[UpcomingList(bookings: feed.upcoming)],
        ),
      // Not while vetting: the vetting card already offers the way to Jobs.
      if (!vetting && feed.hasNothingBooked) NoWorkCard(onSeeJobs: onOpenJobs),
      if (!vetting && feed.appliedWaiting > 0)
        AppliedStrip(
          count: feed.appliedWaiting,
          onTap: onOpenApplied ?? onOpenJobs,
        ),
      if (summary != null && summary.onTimeStreak > 0)
        StreakCard(streak: summary.onTimeStreak),
    ];

    // No app bar on Home — the brand card is its header — so the status bar
    // is styled here, or its icons can end up dark-on-dark.
    return AnnotatedRegion(
      value: AppTheme.systemOverlay(palette, Theme.of(context).brightness),
      child: ColoredBox(
        color: palette.bg,
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, index) => sections[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [SectionLabel] and its cards, 10 dp apart.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.children});

  final Widget label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      label,
      for (final child in children) ...<Widget>[
        const SizedBox(height: 10),
        child,
      ],
    ],
  );
}
