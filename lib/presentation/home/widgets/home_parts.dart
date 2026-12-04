import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';

/// Small pieces the Home cards share.

/// The current locale as an `intl` tag, for date and time formats.
String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// "7:00 PM", in the current locale.
String formatTime(BuildContext context, DateTime value) =>
    DateFormat.jm(localeTag(context)).format(value);

/// A small all-caps heading above a group of cards, with optional trailing
/// content (a count, a badge). Read out as a heading.
class SectionLabel extends StatelessWidget {
  const SectionLabel({required this.text, this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: <Widget>[
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                // Upper-casing is a Latin habit; Tamil has no case, so this is
                // a no-op there rather than a distortion.
                text.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.textMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// A count in a red pill — offers waiting for a reply. [AppPalette.danger],
/// never [AppPalette.sos]: it asks for attention, it is not an emergency.
class CountBadge extends StatelessWidget {
  const CountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.danger,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Text(
        NumberFormat.decimalPattern(localeTag(context)).format(count),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: palette.bg,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// The square icon well beside a role on a shift card. Every role gets the
/// same well: roles are server data, so the app has no per-role icon to pick.
class RoleTile extends StatelessWidget {
  const RoleTile({this.icon = Icons.work_outline, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: ShiftCardColors.chipBg,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Icon(icon, size: 24, color: ShiftCardColors.chipText),
  );
}

/// An icon and a short fact in a pill, on a shift card.
class ShiftChip extends StatelessWidget {
  const ShiftChip({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: ShiftCardColors.chipBg,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: ShiftCardColors.chipText),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ShiftCardColors.chipText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The white-body, blue-band shift card shell (PRD §9.1) — the same in both
/// themes. [band] is optional; a list card has none.
class ShiftCardFrame extends StatelessWidget {
  const ShiftCardFrame({required this.child, this.band, super.key});

  final Widget? band;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final border = ShiftCardColors.border(Theme.of(context).brightness);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ShiftCardColors.body,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (band != null)
            ColoredBox(
              color: ShiftCardColors.band,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: ShiftCardColors.bandText),
                  child: IconTheme.merge(
                    data: const IconThemeData(color: ShiftCardColors.bandText),
                    child: band!,
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Role, a second line, and the pay on the right — the top row every shift
/// card opens with. Pay is the largest, boldest figure (PRD §4.2).
class RolePayRow extends StatelessWidget {
  const RolePayRow({
    required this.role,
    required this.pay,
    required this.payUnit,
    this.overline,
    this.subtitle,
    super.key,
  });

  final String role;
  final String pay;
  final String payUnit;

  /// Small blue text above the role — "You've been picked".
  final String? overline;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const tabular = <FontFeature>[
      FontFeature.tabularFigures(),
      FontFeature.liningFigures(),
    ];

    return Row(
      children: <Widget>[
        const RoleTile(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (overline != null)
                Text(
                  overline!,
                  style: textTheme.labelLarge?.copyWith(
                    color: ShiftCardColors.chipText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              Text(
                role,
                style: textTheme.titleMedium?.copyWith(
                  color: ShiftCardColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: ShiftCardColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              pay,
              style: textTheme.titleLarge?.copyWith(
                color: ShiftCardColors.text,
                fontWeight: FontWeight.w800,
                fontFeatures: tabular,
              ),
            ),
            Text(
              payUnit,
              style: textTheme.labelMedium?.copyWith(
                color: ShiftCardColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
