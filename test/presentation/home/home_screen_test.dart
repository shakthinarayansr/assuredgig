import 'package:assuredgig/core/theme/app_theme.dart';
import 'package:assuredgig/domain/entities/booking.dart';
import 'package:assuredgig/domain/entities/shift_offer.dart';
import 'package:assuredgig/domain/entities/work_summary.dart';
import 'package:assuredgig/domain/entities/worker_profile.dart';
import 'package:assuredgig/domain/entities/worker_status.dart';
import 'package:assuredgig/domain/usecases/get_worker_profile.dart';
import 'package:assuredgig/l10n/app_localizations.dart';
import 'package:assuredgig/presentation/home/bloc/partner_header_cubit.dart';
import 'package:assuredgig/presentation/home/home_feed.dart';
import 'package:assuredgig/presentation/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

class _Profile implements GetWorkerProfile {
  _Profile(this.status);

  final WorkerStatus status;

  @override
  Future<WorkerProfile> call() async => WorkerProfile(
    id: 'w1',
    phone: '+910000000000',
    name: 'Selvi',
    homeAreaLabel: 'Vadasery',
    status: status,
    languageCode: 'en',
    roles: const <String>[],
    travelDistanceKm: 10,
    profileComplete: true,
    missingFields: const <ProfileRequirement>[],
    hasAvailability: true,
  );
}

/// Wed 18 Nov 2026, 10:48 AM — twelve minutes before today's shift.
final DateTime _now = DateTime(2026, 11, 18, 10, 48);

final Booking _today = Booking(
  id: 't1',
  roleLabel: 'Kitchen helper',
  venueName: 'Hotel Saravana',
  areaLabel: 'Kottar',
  startsAt: DateTime(2026, 11, 18, 11),
  endsAt: DateTime(2026, 11, 18, 19),
  payPaise: 65000,
  distanceKm: 5,
  confirmed: true,
);

final ShiftOffer _offer = ShiftOffer(
  id: 'o1',
  roleLabel: 'Event and wedding service',
  areaLabel: 'Anna Nagar',
  startsAt: DateTime(2026, 11, 19, 5, 30),
  endsAt: DateTime(2026, 11, 19, 13, 30),
  payPaise: 75000,
  replyBy: DateTime(2026, 11, 18, 20),
);

final List<Booking> _upcoming = <Booking>[
  Booking(
    id: 'u1',
    roleLabel: 'Event and wedding service',
    venueName: 'Sri Murugan Mahal',
    areaLabel: 'Vadasery',
    startsAt: DateTime(2026, 11, 21, 6),
    endsAt: DateTime(2026, 11, 21, 14),
    payPaise: 70000,
    confirmed: true,
  ),
  Booking(
    id: 'u2',
    roleLabel: 'Kitchen helper',
    areaLabel: 'Kottar',
    startsAt: DateTime(2026, 11, 24, 11),
    endsAt: DateTime(2026, 11, 24, 19),
    payPaise: 65000,
    confirmed: false,
    confirmFrom: DateTime(2026, 11, 23, 18),
  ),
];

const WorkSummary _summary = WorkSummary(
  monthEarnedPaise: 840000,
  jobsDone: 12,
  rating: 4.8,
  onTimeStreak: 5,
);

HomeFeed _busy({Booking? today, WorkSummary? summary = _summary}) => HomeFeed(
  today: today ?? _today,
  offers: <ShiftOffer>[_offer],
  upcoming: _upcoming,
  summary: summary,
  appliedWaiting: 1,
);

String _at(int h, [int m = 0]) =>
    DateFormat.jm('en').format(DateTime(2026, 1, 1, h, m));

void main() {
  late PartnerHeaderCubit header;

  Future<Widget> app(
    HomeFeed feed, {
    WorkerStatus status = WorkerStatus.active,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    ValueChanged<String>? onAccept,
    ValueChanged<String>? onDecline,
    VoidCallback? onCheckIn,
    DateTime? now,
  }) async {
    header = PartnerHeaderCubit(_Profile(status));
    await header.load();
    return MaterialApp(
      theme: theme ?? AppTheme.light(),
      locale: locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      home: Scaffold(
        body: BlocProvider<PartnerHeaderCubit>.value(
          value: header,
          child: HomeScreen(
            feed: feed,
            onOpenJobs: () {},
            onAcceptOffer: onAccept,
            onDeclineOffer: onDecline,
            onCheckIn: onCheckIn,
            clock: () => now ?? _now,
          ),
        ),
      ),
    );
  }

  tearDown(() => header.close());

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        300,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('brand card: greeting, name, date and area, month in numbers', (
    tester,
  ) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();

    expect(find.text('Good morning,'), findsOneWidget);
    expect(find.text('Selvi'), findsOneWidget);
    expect(find.text('Wed, Nov 18 · Vadasery'), findsOneWidget);
    expect(find.text('₹8,400'), findsOneWidget);
    expect(find.text('Earned in Nov'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    // Has worked, so no "ready for your first job".
    expect(find.text('Verified · ready for your first job'), findsNothing);
  });

  testWidgets('no rating from the server: no rating cell', (tester) async {
    await tester.pumpWidget(
      await app(
        _busy(
          summary: const WorkSummary(
            monthEarnedPaise: 840000,
            jobsDone: 12,
            onTimeStreak: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rating'), findsNothing);
    expect(find.textContaining('in a row'), findsNothing);
  });

  testWidgets('order is urgency: today, then replies, then upcoming', (
    tester,
  ) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();

    double top(Finder f) => tester.getTopLeft(f).dy;
    expect(
      top(find.text('TODAY')),
      lessThan(top(find.text('NEEDS YOUR REPLY'))),
    );
    await scrollTo(tester, find.text('UPCOMING'));
    expect(
      top(find.text('NEEDS YOUR REPLY')),
      lessThan(top(find.text('UPCOMING'))),
    );
  });

  testWidgets("today's shift: countdown, venue, times, check-in", (
    tester,
  ) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();

    expect(find.text('Starts in 12 min'), findsOneWidget);
    expect(find.text('Hotel Saravana · Kottar'), findsOneWidget);
    expect(find.text('${_at(11)} – ${_at(19)}'), findsOneWidget);
    expect(find.text('5 km away'), findsOneWidget);
    expect(find.text('Check in when you arrive'), findsOneWidget);
  });

  testWidgets('check-in is disabled until attendance exists', (tester) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();

    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Check in when you arrive'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('after check-in: the time, in place of the button', (
    tester,
  ) async {
    final checkedIn = Booking(
      id: 't1',
      roleLabel: 'Kitchen helper',
      areaLabel: 'Kottar',
      startsAt: DateTime(2026, 11, 18, 11),
      endsAt: DateTime(2026, 11, 18, 19),
      payPaise: 65000,
      confirmed: true,
      checkedInAt: DateTime(2026, 11, 18, 10, 52),
    );
    await tester.pumpWidget(
      await app(_busy(today: checkedIn), now: DateTime(2026, 11, 18, 11, 5)),
    );
    await tester.pumpAndSettle();

    expect(find.text('On now'), findsOneWidget);
    expect(find.text('Checked in at ${_at(10, 52)}'), findsOneWidget);
    expect(find.text('Check in when you arrive'), findsNothing);
  });

  testWidgets('an offer: deadline, area only, and both answers', (
    tester,
  ) async {
    final accepted = <String>[];
    final declined = <String>[];
    await tester.pumpWidget(
      await app(_busy(), onAccept: accepted.add, onDecline: declined.add),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text("I can't"));

    expect(find.text('Reply by ${_at(20)}'), findsOneWidget);
    expect(find.text('9 hrs left'), findsOneWidget);
    expect(find.text("You've been picked"), findsOneWidget);
    expect(find.text('Anna Nagar'), findsOneWidget);
    expect(find.text('₹750'), findsOneWidget);

    await tester.ensureVisible(find.text("I can't"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Yes, I'll come"));
    await tester.tap(find.text("I can't"));
    expect(accepted, <String>['o1']);
    expect(declined, <String>['o1']);
  });

  testWidgets('upcoming: count, confirmed and confirm-by tags', (tester) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Confirm Mon'));

    expect(find.text('2 booked'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Confirm Mon'), findsOneWidget);
    expect(find.text('${_at(6)} · Sri Murugan Mahal'), findsOneWidget);
    expect(find.text('${_at(11)} · Kottar'), findsOneWidget);
  });

  testWidgets('applied strip and streak close the list', (tester) async {
    await tester.pumpWidget(await app(_busy()));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('5 jobs in a row, on time'));

    expect(find.text('1 job applied'), findsOneWidget);
    expect(find.text('5 jobs in a row, on time'), findsOneWidget);
    expect(find.text('No work booked yet'), findsNothing);
  });

  testWidgets('evening greeting after 5 PM', (tester) async {
    await tester.pumpWidget(
      await app(HomeFeed.empty, now: DateTime(2026, 11, 18, 19)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good evening,'), findsOneWidget);
  });

  testWidgets('dark theme: busy Home renders', (tester) async {
    await tester.pumpWidget(await app(_busy(), theme: AppTheme.dark()));
    await tester.pumpAndSettle();

    expect(find.text('Selvi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil on a 360 dp phone with large text: no overflow', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      await app(_busy(), locale: const Locale('ta'), onAccept: (_) {}),
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('உங்கள் பதில் தேவை'));
    await scrollTo(tester, find.text('ஆம், வருகிறேன்'));
    await scrollTo(tester, find.textContaining('சரியான நேரத்தில்'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil while vetting: no overflow', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      await app(
        HomeFeed.empty,
        status: WorkerStatus.pendingVetting,
        locale: const Locale('ta'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('உங்கள் விவரங்களைச் சரிபார்க்கிறோம்'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
