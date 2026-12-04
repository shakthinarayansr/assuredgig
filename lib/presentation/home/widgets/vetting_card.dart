import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../l10n/app_localizations.dart';
import 'home_parts.dart';

/// S-10 on Home: what happens next while ops vets a new Partner.
///
/// PRD §4.1 calls this where the funnel most likely leaks — a Partner who
/// submits and sees nothing concludes the app is fake. So it says what is
/// happening, how long it usually takes, and how they will hear.
///
/// The in-progress step is a static mark, not a spinner: an endless animation
/// on a screen someone may leave open all day costs battery for nothing.
class VettingCard extends StatelessWidget {
  const VettingCard({
    required this.onPreviewJobs,
    required this.onCallUs,
    super.key,
  });

  final VoidCallback onPreviewJobs;

  /// Null hides the button — the ops support number is not decided yet
  /// (`ai_tools/proposals/2026-09-09-ops-support-number.md`).
  final VoidCallback? onCallUs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionLabel(text: l10n.homeVettingEyebrow),
            const SizedBox(height: 10),
            Text(
              l10n.homeVettingTitle,
              style: textTheme.titleLarge?.copyWith(
                color: palette.text,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeVettingBody,
              style: textTheme.bodyLarge?.copyWith(color: palette.textMuted),
            ),
            const SizedBox(height: 18),
            _Step(
              state: _StepState.done,
              title: l10n.homeVettingStepRegistered,
            ),
            const SizedBox(height: 16),
            _Step(
              state: _StepState.current,
              title: l10n.homeVettingStepChecking,
              subtitle: l10n.homeVettingInProgress,
            ),
            const SizedBox(height: 16),
            _Step(state: _StepState.ahead, title: l10n.homeVettingStepApply),
            const SizedBox(height: 18),
            // Wrap, not Row: two Tamil labels side by side will not fit on a
            // 360 dp phone, and a primary action must not ellipsise.
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                FilledButton.tonalIcon(
                  onPressed: onPreviewJobs,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.surfaceAlt,
                    foregroundColor: palette.text,
                    minimumSize: const Size(0, 56),
                  ),
                  icon: const Icon(Icons.work_outline),
                  label: Text(l10n.homePreviewJobs),
                ),
                if (onCallUs != null)
                  OutlinedButton.icon(
                    onPressed: onCallUs,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.text,
                      minimumSize: const Size(0, 56),
                    ),
                    icon: const Icon(Icons.call_outlined),
                    label: Text(l10n.homeCallUs),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, current, ahead }

class _Step extends StatelessWidget {
  const _Step({required this.state, required this.title, this.subtitle});

  final _StepState state;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    final marker = switch (state) {
      _StepState.done => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: palette.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check, size: 18, color: palette.onPrimary),
      ),
      _StepState.current => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: palette.sky,
          shape: BoxShape.circle,
          border: Border.all(color: palette.primary, width: 2),
        ),
        child: Icon(
          Icons.hourglass_top,
          size: 15,
          color: palette.primaryPressed,
        ),
      ),
      _StepState.ahead => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: palette.divider, width: 2),
        ),
      ),
    };

    return Row(
      children: <Widget>[
        // Decorative: the title and subtitle carry the meaning.
        ExcludeSemantics(child: marker),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  color: state == _StepState.ahead
                      ? palette.textMuted
                      : palette.text,
                  fontWeight: state == _StepState.ahead
                      ? FontWeight.w600
                      : FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: textTheme.bodyMedium?.copyWith(color: palette.primary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
