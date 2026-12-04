import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/booking.dart';
import '../../../domain/entities/shift_offer.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/money.dart';
import 'home_parts.dart';

/// Everything inside a shift card reads [AppPalette.light]: the card is white
/// in both themes (PRD §9.1), so a dark-theme colour on it would be a pair
/// nobody checked.
const AppPalette _onCard = AppPalette.light;

ButtonStyle _primaryOnCard({double minHeight = 56}) => FilledButton.styleFrom(
  backgroundColor: ShiftCardColors.band,
  foregroundColor: ShiftCardColors.bandText,
  minimumSize: Size(0, minHeight),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
  ),
);

String _timeRange(BuildContext context, DateTime start, DateTime end) =>
    AppL10n.of(
      context,
    ).homeTimeRange(formatTime(context, start), formatTime(context, end));

/// Today's booked shift, with the check-in entry point (S-14 → S-16).
class TodayCard extends StatelessWidget {
  const TodayCard({
    required this.booking,
    required this.now,
    required this.onCheckIn,
    super.key,
  });

  final Booking booking;
  final DateTime now;

  /// Null disables the button — attendance capture is build phase 5.
  final VoidCallback? onCheckIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final textTheme = Theme.of(context).textTheme;
    final untilStart = booking.startsAt.difference(now);
    final when = untilStart.isNegative
        ? l10n.homeOnNow
        : untilStart.inMinutes < 60
        ? l10n.homeStartsInMinutes(untilStart.inMinutes)
        : l10n.homeStartsAt(formatTime(context, booking.startsAt));
    final venue = booking.venueName;
    final checkedInAt = booking.checkedInAt;

    return ShiftCardFrame(
      band: Row(
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.homeToday.toUpperCase(),
              style: textTheme.labelLarge?.copyWith(
                color: ShiftCardColors.bandText,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              when,
              textAlign: TextAlign.end,
              style: textTheme.labelLarge?.copyWith(
                color: ShiftCardColors.bandText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            RolePayRow(
              role: booking.roleLabel,
              subtitle: venue == null
                  ? booking.areaLabel
                  : l10n.homeDateArea(venue, booking.areaLabel),
              pay: formatRupees(context, booking.payPaise),
              payUnit: l10n.homePayUnit,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                ShiftChip(
                  icon: Icons.schedule,
                  label: _timeRange(context, booking.startsAt, booking.endsAt),
                ),
                if (booking.distanceKm case final km?)
                  ShiftChip(
                    icon: Icons.near_me_outlined,
                    label: l10n.homeDistanceKm(
                      NumberFormat('0.#', localeTag(context)).format(km),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (checkedInAt == null) ...<Widget>[
              FilledButton.icon(
                onPressed: onCheckIn,
                style: _primaryOnCard(minHeight: 60),
                icon: const Icon(Icons.where_to_vote),
                label: Text(l10n.homeCheckIn),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.info_outline,
                    size: 17,
                    color: ShiftCardColors.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.homeCheckInHint,
                      style: textTheme.bodyMedium?.copyWith(
                        color: ShiftCardColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ] else
              _CheckedIn(at: checkedInAt),
          ],
        ),
      ),
    );
  }
}

class _CheckedIn extends StatelessWidget {
  const _CheckedIn({required this.at});

  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _onCard.successSurface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _onCard.success,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 22, color: _onCard.successSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeCheckedInAt(formatTime(context, at)),
                  style: textTheme.titleSmall?.copyWith(
                    color: _onCard.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homeCheckedInHint,
                  style: textTheme.bodyMedium?.copyWith(color: _onCard.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An offer waiting on a yes or no (S-11 → S-12).
///
/// Shows the area only — [ShiftOffer] has no venue to show (BR-03).
class OfferCard extends StatelessWidget {
  const OfferCard({
    required this.offer,
    required this.now,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final ShiftOffer offer;
  final DateTime now;

  /// Null disables the buttons — accept and decline ride the outbox, which is
  /// build phase 2 (CLAUDE.md §2: blocs never call the API for writes).
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final textTheme = Theme.of(context).textTheme;
    final locale = localeTag(context);
    final sameDay = DateUtils.isSameDay(offer.replyBy, now);
    final replyBy = sameDay
        ? formatTime(context, offer.replyBy)
        : l10n.homeDateTime(
            DateFormat.MMMEd(locale).format(offer.replyBy),
            formatTime(context, offer.replyBy),
          );
    final hoursLeft = offer.replyBy.difference(now).inHours.clamp(0, 999);

    return ShiftCardFrame(
      // Wrap, not Row: in Tamil at a large text size the deadline and the
      // hours-left pill do not fit on one line, so the pill drops below.
      band: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.timer_outlined, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.homeReplyBy(replyBy),
                  style: textTheme.labelLarge?.copyWith(
                    color: ShiftCardColors.bandText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: ShiftCardColors.bandText,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            ),
            child: Text(
              l10n.homeHoursLeft(hoursLeft),
              style: textTheme.labelMedium?.copyWith(
                color: ShiftCardColors.band,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            RolePayRow(
              overline: l10n.homePicked,
              role: offer.roleLabel,
              pay: formatRupees(context, offer.payPaise),
              payUnit: l10n.homePayUnit,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _onCard.surfaceAlt,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Fact(
                    icon: Icons.calendar_today_outlined,
                    text: l10n.homeDateTime(
                      DateFormat.MMMEd(locale).format(offer.startsAt),
                      _timeRange(context, offer.startsAt, offer.endsAt),
                    ),
                    strong: true,
                  ),
                  const SizedBox(height: 8),
                  _Fact(
                    icon: Icons.location_on_outlined,
                    text: offer.areaLabel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: FilledButton.icon(
                    onPressed: onAccept,
                    style: _primaryOnCard(),
                    icon: const Icon(Icons.check_circle),
                    label: Text(l10n.homeAcceptOffer),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ShiftCardColors.text,
                      side: const BorderSide(
                        color: ShiftCardColors.borderLight,
                      ),
                      minimumSize: const Size(0, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusCard,
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.homeDeclineOffer,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Icon(icon, size: 19, color: ShiftCardColors.textMuted),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: ShiftCardColors.text,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

/// Booked shifts still ahead, one row each, in a single card.
class UpcomingList extends StatelessWidget {
  const UpcomingList({required this.bookings, super.key});

  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) => ShiftCardFrame(
    child: Column(
      children: <Widget>[
        for (var i = 0; i < bookings.length; i++) ...<Widget>[
          if (i > 0)
            const Divider(height: 1, color: ShiftCardColors.borderLight),
          _UpcomingRow(booking: bookings[i]),
        ],
      ],
    ),
  );
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final textTheme = Theme.of(context).textTheme;
    final locale = localeTag(context);
    final confirmed = booking.confirmed;
    final confirmFrom = booking.confirmFrom;
    final dateBg = confirmed ? ShiftCardColors.band : ShiftCardColors.chipBg;
    final dateFg = confirmed
        ? ShiftCardColors.bandText
        : ShiftCardColors.chipText;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 78),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: dateBg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: <Widget>[
                  Text(
                    DateFormat.E(locale).format(booking.startsAt),
                    style: textTheme.labelSmall?.copyWith(
                      color: dateFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat.d(locale).format(booking.startsAt),
                    style: textTheme.titleLarge?.copyWith(
                      color: dateFg,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    booking.roleLabel,
                    style: textTheme.titleSmall?.copyWith(
                      color: ShiftCardColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.homeTimePlace(
                      formatTime(context, booking.startsAt),
                      booking.venueName ?? booking.areaLabel,
                    ),
                    style: textTheme.bodyMedium?.copyWith(
                      color: ShiftCardColors.textMuted,
                    ),
                  ),
                  // Under the details, not under the pay: the pay column
                  // sizes to its content, and a Tamil tag would push it off
                  // the card.
                  if (confirmed || confirmFrom != null) ...<Widget>[
                    const SizedBox(height: 6),
                    _Tag(
                      label: confirmed
                          ? l10n.homeConfirmed
                          : l10n.homeConfirmOn(
                              DateFormat.E(locale).format(confirmFrom!),
                            ),
                      background: confirmed
                          ? _onCard.successSurface
                          : _onCard.surfaceAlt,
                      foreground: confirmed ? _onCard.success : _onCard.text,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatRupees(context, booking.payPaise),
              style: textTheme.titleMedium?.copyWith(
                color: ShiftCardColors.text,
                fontWeight: FontWeight.w800,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
