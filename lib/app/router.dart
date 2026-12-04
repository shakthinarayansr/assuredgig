import 'package:go_router/go_router.dart';

import '../core/l10n/locale_controller.dart';
import '../domain/entities/shift_record.dart';
import '../domain/usecases/verify_otp.dart';
import '../presentation/history/history_screen.dart';
import '../presentation/home/home_feed.dart';
import '../presentation/home/home_screen.dart';
import '../presentation/home/home_shell.dart';
import '../presentation/jobs/jobs_screen.dart';
import '../presentation/login/language_screen.dart';
import '../presentation/login/login_screen.dart';
import '../presentation/profile/profile_screen.dart';
import 'di.dart';

/// Route names, referenced rather than typed as literals at call sites so a
/// notification deep link and a screen push cannot drift apart (TRD §10).
abstract final class Routes {
  /// Where a signed-in Partner lands: the Home tab, first bottom tab.
  static const String home = '/home';

  /// The Home tab's path before the Home design renamed it. Kept as a
  /// redirect, because paths are the contract with push payloads.
  static const String legacyShifts = '/shifts';

  /// Second bottom tab.
  static const String jobs = '/jobs';

  /// S-21 — third bottom tab: profile home, appearance and language (S-29).
  static const String profile = '/profile';

  /// S-26 — Work history, pushed over the tabs from Profile so back returns
  /// there.
  static const String history = '/history';

  /// S-01. The first screen on a fresh install, before anything else (AUTH-01).
  static const String language = '/language';

  /// S-02 and S-03 — number entry and code entry, under one bloc.
  static const String login = '/login';
}

/// The router.
///
/// Notification deep links resolve through here to the exact screen, so paths
/// are part of the app's contract with the backend's push payloads — changing
/// one is a breaking change, not a refactor.
///
/// [initialLocation] is for tests; the app decides it from the stored
/// language choice.
GoRouter buildRouter({String? initialLocation}) {
  final localeController = getIt<LocaleController>();

  return GoRouter(
    initialLocation:
        initialLocation ??
        (localeController.hasChosenLanguage ? Routes.login : Routes.language),
    routes: <RouteBase>[
      GoRoute(
        path: Routes.language,
        builder: (context, state) =>
            LanguageScreen(onSelected: () => context.go(Routes.login)),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => LoginScreen(
          // Where each destination leads is a routing decision, kept here so
          // the screen does not have to know what comes after it.
          //
          // All three currently land on the placeholder home: the onboarding
          // steps (name, photo, roles, area, availability) and the vetting
          // waiting screen are the next slice of the canvas, and neither
          // exists yet. The destination is already correct — only the screens
          // it points at are missing.
          onAuthenticated: (destination) => switch (destination) {
            AuthenticatedDestination.ready ||
            AuthenticatedDestination.onboarding ||
            AuthenticatedDestination.pendingVetting => context.go(Routes.home),
          },
        ),
      ),
      GoRoute(
        path: Routes.legacyShifts,
        redirect: (context, state) => Routes.home,
      ),
      // The tabs. `indexedStack` keeps each tab's screen alive while another
      // is showing, so switching back does not lose a scroll position or
      // refetch what was already on screen.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          currentIndex: shell.currentIndex,
          // Tapping the tab you are already on returns it to its root.
          onTabSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          onSessionExpired: () => context.go(Routes.login),
          // homeBadgeCount stays 0: with no offers endpoint, nothing is
          // waiting for a reply.
          child: shell,
        ),
        // One branch per HomeTab, in the same order.
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.home,
                // No offers, bookings or summary endpoint yet — see HomeFeed.
                // Help, calling ops, check-in and offer replies stay unwired
                // until their screens and the outbox exist.
                builder: (context, state) => HomeScreen(
                  feed: HomeFeed.empty,
                  onOpenJobs: () => context.go(Routes.jobs),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.jobs,
                builder: (context, state) => const JobsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => ProfileScreen(
                  onOpenHistory: () => context.push(Routes.history),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.history,
        // No history endpoint yet — see HistoryScreen.
        builder: (context, state) =>
            const WorkHistoryPage(records: <ShiftRecord>[]),
      ),
    ],
  );
}
