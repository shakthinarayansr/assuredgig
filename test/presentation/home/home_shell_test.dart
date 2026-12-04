import 'package:assuredgig/app/router.dart';
import 'package:assuredgig/core/l10n/locale_controller.dart';
import 'package:assuredgig/core/theme/app_theme.dart';
import 'package:assuredgig/core/theme/theme_controller.dart';
import 'package:assuredgig/domain/entities/auth_failure.dart';
import 'package:assuredgig/domain/entities/worker_profile.dart';
import 'package:assuredgig/domain/entities/worker_status.dart';
import 'package:assuredgig/domain/usecases/get_worker_profile.dart';
import 'package:assuredgig/domain/usecases/request_otp.dart';
import 'package:assuredgig/domain/usecases/verify_otp.dart';
import 'package:assuredgig/l10n/app_localizations.dart';
import 'package:assuredgig/presentation/history/history_screen.dart';
import 'package:assuredgig/presentation/home/bloc/partner_header_cubit.dart';
import 'package:assuredgig/presentation/login/bloc/login_bloc.dart';
import 'package:assuredgig/presentation/login/login_screen.dart';
import 'package:assuredgig/presentation/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeProfile implements GetWorkerProfile {
  String? name = 'Kavya Raman';
  String? area = 'Vadasery';
  WorkerStatus status = WorkerStatus.active;
  AuthFailure? fail;

  @override
  Future<WorkerProfile> call() async {
    if (fail != null) throw AuthException(fail!);
    return WorkerProfile(
      id: 'w1',
      phone: '+910000000000',
      name: name,
      homeAreaLabel: area,
      status: status,
      languageCode: 'en',
      roles: const <String>[],
      travelDistanceKm: 5,
      profileComplete: true,
      missingFields: const <ProfileRequirement>[],
      hasAvailability: false,
    );
  }
}

class _UnusedRequest implements RequestOtp {
  @override
  Future<OtpChallenge> call({required String phone}) =>
      throw UnimplementedError();
}

class _UnusedVerify implements VerifyOtp {
  @override
  Future<AuthenticatedDestination> call({
    required String phone,
    required String code,
  }) => throw UnimplementedError();
}

/// The signed-in frame, driven through the real router: where it lands, the
/// three tabs, and the way from Profile into Work history.
void main() {
  late _FakeProfile profile;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await GetIt.I.reset();
    profile = _FakeProfile();
    GetIt.I
      ..registerSingleton<ThemeController>(await ThemeController.restore())
      ..registerSingleton<LocaleController>(await LocaleController.restore())
      ..registerFactory<PartnerHeaderCubit>(() => PartnerHeaderCubit(profile))
      ..registerFactory<LoginBloc>(
        () => LoginBloc(_UnusedRequest(), _UnusedVerify()),
      );
  });

  late GoRouter router;

  Widget app({
    Locale locale = const Locale('en'),
    String initialLocation = Routes.home,
  }) {
    router = buildRouter(initialLocation: initialLocation);
    return MaterialApp.router(
      theme: AppTheme.light(),
      routerConfig: router,
      locale: locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
    );
  }

  String location() => router.routerDelegate.currentConfiguration.uri.path;

  testWidgets('lands on Home with the Partner on the brand card', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(location(), Routes.home);
    expect(find.text('Kavya Raman'), findsOneWidget);
    expect(find.textContaining('Vadasery'), findsOneWidget);
    // Vetted, nothing booked: one way forward.
    expect(find.text('Verified · ready for your first job'), findsOneWidget);
    expect(find.text('No work booked yet'), findsOneWidget);
  });

  testWidgets('three tabs, each labelled, and no badge with nothing due', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets('the bottom bar switches between Home, Jobs and Profile', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Jobs'));
    await tester.pumpAndSettle();
    expect(location(), Routes.jobs);
    expect(find.text('No open jobs right now'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(location(), Routes.profile);
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(location(), Routes.home);
    expect(find.text('No work booked yet'), findsOneWidget);
  });

  testWidgets('"See jobs near you" opens the Jobs tab', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('See jobs near you'));
    await tester.pumpAndSettle();
    expect(location(), Routes.jobs);
  });

  testWidgets('while vetting: what happens next, and no nothing-booked card', (
    tester,
  ) async {
    profile.status = WorkerStatus.pendingVetting;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Your details are being checked'), findsOneWidget);
    expect(find.text("We're checking your details"), findsOneWidget);
    expect(find.text('No work booked yet'), findsNothing);
    expect(find.text('Verified · ready for your first job'), findsNothing);

    await tester.ensureVisible(find.text('Preview jobs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview jobs'));
    await tester.pumpAndSettle();
    expect(location(), Routes.jobs);
  });

  testWidgets('an unknown status is never shown as verified', (tester) async {
    profile.status = WorkerStatus.unknown;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Verified · ready for your first job'), findsNothing);
    expect(find.text('Your details are being checked'), findsNothing);
  });

  testWidgets('Profile opens Work history, and back returns to Profile', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Work history'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkHistoryPage), findsOneWidget);
    expect(find.text('No past shifts yet'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(WorkHistoryPage), findsNothing);
    expect(location(), Routes.profile);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('the old /shifts path still lands on Home', (tester) async {
    await tester.pumpWidget(app(initialLocation: Routes.legacyShifts));
    await tester.pumpAndSettle();

    expect(location(), Routes.home);
  });

  testWidgets('before a name is set, Home greets without one', (tester) async {
    profile
      ..name = null
      ..area = null;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(location(), Routes.home);
    expect(
      find.textContaining(RegExp(r'^Good (morning|afternoon|evening),$')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a network failure is quiet: Home still renders', (tester) async {
    profile.fail = AuthFailure.network;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(location(), Routes.home);
    expect(find.text('Kavya Raman'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refused token sends the Partner to login', (tester) async {
    profile.fail = AuthFailure.sessionExpired;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(location(), Routes.login);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Tamil: tabs and Home render without overflow', (tester) async {
    profile.name = 'கவியா';
    await tester.pumpWidget(app(locale: const Locale('ta')));
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('வேலைகள்'), findsOneWidget);
    expect(find.text('சுயவிவரம்'), findsWidgets);
    expect(find.text('கவியா'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
