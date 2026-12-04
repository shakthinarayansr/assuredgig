import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/theme/app_palette.dart';
import '../../domain/entities/auth_failure.dart';
import '../../l10n/app_localizations.dart';
import 'bloc/partner_header_cubit.dart';

/// The app's frame once signed in: the three tabs at the bottom.
///
/// ⚠ Home / Jobs / Profile follows the Home design, not PRD v2.2 §3's Shifts /
/// History / Profile — a recorded decision, see CLAUDE.md §7.
///
/// There is no app bar: each tab draws its own header, as the design does.
/// That leaves no persistent place for SOS yet (SAFE-01, NFR-10). When SOS is
/// built it must be reachable in one tap from every tab — put it here, in the
/// shell, not inside any one screen.
///
/// The shell owns no navigation itself. Which tab is showing, and what each
/// tap leads to, belong to the router; this widget only draws them.
class HomeShell extends StatelessWidget {
  const HomeShell({
    required this.currentIndex,
    required this.onTabSelected,
    required this.onSessionExpired,
    required this.child,
    this.homeBadgeCount = 0,
    super.key,
  });

  /// Index into [HomeTab.values].
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  /// The server refused the token. Not an error to show — a trip to login.
  final VoidCallback onSessionExpired;

  /// Offers waiting for a reply. Shown on the Home tab so a pending reply is
  /// seen from any tab.
  final int homeBadgeCount;

  /// The current tab's screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final palette = AppPalette.of(context);

    // Provided here, above every tab, so Home reads who is signed in and a
    // refused token is caught whichever tab is showing.
    return BlocProvider<PartnerHeaderCubit>(
      create: (_) => getIt<PartnerHeaderCubit>()..load(),
      child: BlocListener<PartnerHeaderCubit, PartnerHeaderState>(
        listenWhen: (previous, current) =>
            previous.failure != current.failure &&
            current.failure == AuthFailure.sessionExpired,
        listener: (context, state) => onSessionExpired(),
        child: Scaffold(
          body: child,
          bottomNavigationBar: DecoratedBox(
            // Hairline, not shadow — depth in this app is a line.
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: palette.divider)),
            ),
            child: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: onTabSelected,
              backgroundColor: palette.surface,
              indicatorColor: palette.sky,
              surfaceTintColor: Colors.transparent,
              // Icons always carry their label: an icon alone asks a
              // low-literacy reader to guess.
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: <Widget>[
                for (final tab in HomeTab.values)
                  switch (tab) {
                    HomeTab.home => NavigationDestination(
                      icon: _withBadge(
                        context,
                        const Icon(Icons.home_outlined),
                      ),
                      selectedIcon: _withBadge(
                        context,
                        Icon(Icons.home, color: palette.primary),
                      ),
                      label: l10n.navHome,
                    ),
                    HomeTab.jobs => NavigationDestination(
                      icon: const Icon(Icons.work_outline),
                      selectedIcon: Icon(Icons.work, color: palette.primary),
                      label: l10n.navJobs,
                    ),
                    HomeTab.profile => NavigationDestination(
                      icon: const Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person, color: palette.primary),
                      label: l10n.navProfile,
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// [AppPalette.danger], never [AppPalette.sos]: a reply is due, nothing is
  /// on fire.
  Widget _withBadge(BuildContext context, Widget icon) {
    if (homeBadgeCount <= 0) return icon;
    final palette = AppPalette.of(context);
    return Badge.count(
      count: homeBadgeCount,
      backgroundColor: palette.danger,
      textColor: palette.bg,
      child: icon,
    );
  }
}

/// The bottom tabs, in order. The router's shell branches follow this order.
enum HomeTab { home, jobs, profile }
