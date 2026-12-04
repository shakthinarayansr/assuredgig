import 'package:assuredgig/data/mappers/action_failure_mappers.dart';
import 'package:assuredgig/data/mappers/config_mappers.dart';
import 'package:assuredgig/data/mappers/jobs_mappers.dart';
import 'package:assuredgig/data/mappers/shift_mappers.dart';
import 'package:assuredgig/data/mappers/work_mappers.dart';
import 'package:assuredgig/domain/entities/app_config.dart';
import 'package:assuredgig/domain/entities/booking.dart';
import 'package:assuredgig/domain/entities/open_job.dart';
import 'package:assuredgig/domain/entities/shift_action_failure.dart';
import 'package:assuredgig/domain/entities/shift_offer.dart';
import 'package:assuredgig/domain/entities/shift_record.dart';
import 'package:assuredgig/sources/api/models/config_models.dart';
import 'package:assuredgig/sources/api/models/shift_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an offer never carries a venue, even when the server sends one', () {
    final offer = OfferResponse.fromJson(<String, dynamic>{
      'id': 'o1',
      'roleCode': 'EVENT_SERVICE',
      'roleLabel': 'Event and wedding service',
      'areaLabel': 'Anna Nagar',
      'venueName': 'Lakshmi Kalyana Mandapam',
      'businessName': 'Lakshmi Caterers',
      'startsAt': '2026-11-19T05:30:00+05:30',
      'endsAt': '2026-11-19T13:30:00+05:30',
      'payPaise': 75000,
      'replyBy': '2026-11-18T20:00:00+05:30',
    }).toEntity();

    // BR-03: neither the wire model nor the entity has anywhere to put it.
    expect(offer.areaLabel, 'Anna Nagar');
    expect(offer.womenFlag, WomenFlag.none);
    expect(offer.shiftLength, ShiftLength.unknown);
  });

  group('unknown wire values land on the cautious side', () {
    test('booking phase never opens check-in by accident', () {
      expect(bookingPhaseFromWire('CHECK_IN_OPEN'), BookingPhase.checkInOpen);
      expect(bookingPhaseFromWire('GHOST'), BookingPhase.unknown);
      expect(bookingPhaseFromWire(''), BookingPhase.unknown);
    });

    test('confirmation is only confirmed when the server says so', () {
      BookingResponse with_(String confirmation) => BookingResponse(
        id: 'b1',
        roleCode: 'R',
        roleLabel: 'R',
        areaLabel: 'A',
        startsAt: DateTime(2026),
        endsAt: DateTime(2026),
        payPaise: 1,
        phase: 'UPCOMING',
        confirmation: confirmation,
      );
      expect(with_('CONFIRMED').toEntity().confirmed, isTrue);
      expect(with_('PENDING').toEntity().confirmed, isFalse);
      expect(with_('').toEntity().confirmed, isFalse);
    });

    test('women flag is only what the business set', () {
      expect(womenFlagFromWire('WOMEN_PREFERRED'), WomenFlag.preferred);
      expect(womenFlagFromWire('women_only'), WomenFlag.only);
      expect(womenFlagFromWire('MAYBE'), WomenFlag.none);
    });

    test('a disputed shift is kept, as unknown', () {
      expect(shiftOutcomeFromWire('NO_SHOW'), ShiftOutcome.noShow);
      expect(shiftOutcomeFromWire('DISPUTED'), ShiftOutcome.unknown);
    });

    test('an application is never read as picked', () {
      expect(applicationStatusFromWire('PICKED'), ApplicationStatus.picked);
      expect(applicationStatusFromWire('LOST'), ApplicationStatus.unknown);
    });

    test('action failures', () {
      expect(
        shiftActionFailureFromWire('SEAT_FILLED'),
        ShiftActionFailure.seatFilled,
      );
      expect(
        shiftActionFailureFromWire('MOCK_LOCATION'),
        ShiftActionFailure.integrityRejected,
      );
      expect(shiftActionFailureFromWire(null), ShiftActionFailure.unknown);
      expect(
        shiftActionFailureFromWire('NEW_CODE'),
        ShiftActionFailure.unknown,
      );
    });
  });

  test('month: YYYY-MM to the first of the month, else null', () {
    expect(monthFromWire('2026-11'), DateTime(2026, 11));
    expect(monthFromWire('2026-13'), isNull);
    expect(monthFromWire('Nov'), isNull);
  });

  test(
    'config: absent flags take PRD §10 defaults, absent values stay null',
    () {
      final config = AppConfigResponse.fromJson(<String, dynamic>{
        'version': 3,
        'flags': {'rating_display_mode': 'NONSENSE'},
        'attendance': {'geofenceRadiusM': 150, 'noShowGraceMinutes': 15},
      }).toEntity();

      expect(config.flags.reliabilityVisible, isFalse);
      expect(config.flags.crewLeadEnabled, isFalse);
      expect(config.flags.ratingDisplay, RatingDisplay.aggregate);
      expect(config.attendance.geofenceRadiusM, 150);
      expect(config.attendance.noShowGrace, const Duration(minutes: 15));
      expect(config.attendance.checkInOpensBefore, isNull);
      expect(config.support.opsPhone, isNull);
    },
  );
}
