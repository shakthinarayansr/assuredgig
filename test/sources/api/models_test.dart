import 'dart:convert';

import 'package:assuredgig/sources/api/models/action_models.dart';
import 'package:assuredgig/sources/api/models/config_models.dart';
import 'package:assuredgig/sources/api/models/jobs_models.dart';
import 'package:assuredgig/sources/api/models/shift_models.dart';
import 'package:assuredgig/sources/api/models/work_models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _offer({Map<String, dynamic> extra = const {}}) =>
    <String, dynamic>{
      'id': 'o1',
      'roleCode': 'EVENT_SERVICE',
      'roleLabel': 'Event and wedding service',
      'areaLabel': 'Anna Nagar',
      'startsAt': '2026-11-19T05:30:00+05:30',
      'endsAt': '2026-11-19T13:30:00+05:30',
      'payPaise': 75000,
      'replyBy': '2026-11-18T20:00:00+05:30',
      ...extra,
    };

Map<String, dynamic> _booking() => <String, dynamic>{
  'id': 'b1',
  'roleCode': 'KITCHEN_HELPER',
  'roleLabel': 'Kitchen helper',
  'areaLabel': 'Kottar',
  'venueName': 'Hotel Saravana',
  'startsAt': '2026-11-18T11:00:00+05:30',
  'endsAt': '2026-11-18T19:00:00+05:30',
  'payPaise': 65000,
  'phase': 'CHECK_IN_OPEN',
  'confirmation': 'CONFIRMED',
  'distanceKm': 5.2,
};

void main() {
  group('ShiftsResponse', () {
    test('parses offers, bookings and the server clock', () {
      final r = ShiftsResponse.fromJson(<String, dynamic>{
        'serverTime': '2026-11-18T10:48:00+05:30',
        'offers': [
          _offer(
            extra: {
              'headcountBooked': 5,
              'shiftLength': 'FULL_DAY',
              'verifiedVenue': true,
              'womenFlag': 'WOMEN_ONLY',
              'requirements': ['Black trousers'],
            },
          ),
        ],
        'bookings': [_booking()],
      });

      expect(r.skipped, 0);
      expect(r.serverTime, DateTime.parse('2026-11-18T05:18:00Z').toLocal());
      final offer = r.offers.single;
      expect(offer.payPaise, 75000);
      expect(offer.headcountBooked, 5);
      expect(offer.womenFlag, 'WOMEN_ONLY');
      expect(offer.requirements, ['Black trousers']);
      expect(r.bookings.single.phase, 'CHECK_IN_OPEN');
      expect(r.bookings.single.distanceKm, 5.2);
    });

    test('a malformed row is skipped and counted, not fatal', () {
      final r = ShiftsResponse.fromJson(<String, dynamic>{
        'offers': [
          _offer(),
          {..._offer(), 'startsAt': null},
          'not an object',
        ],
      });

      expect(r.offers, hasLength(1));
      expect(r.skipped, 2);
      expect(r.bookings, isEmpty);
    });

    test('missing lists are empty, not an error', () {
      final r = ShiftsResponse.fromJson(const <String, dynamic>{});
      expect(r.offers, isEmpty);
      expect(r.bookings, isEmpty);
      expect(r.serverTime, isNull);
    });
  });

  test('HistoryResponse keeps the cursor and an unknown outcome as sent', () {
    final r = HistoryResponse.fromJson(<String, dynamic>{
      'items': [
        {
          'id': 'h1',
          'roleLabel': 'Kitchen helper',
          'startsAt': '2026-11-17T11:00:00+05:30',
          'endsAt': '2026-11-17T19:00:00+05:30',
          'outcome': 'DISPUTED',
        },
      ],
      'nextCursor': 'abc',
    });
    expect(r.items.single.outcome, 'DISPUTED');
    expect(r.items.single.payPaise, isNull);
    expect(r.nextCursor, 'abc');
  });

  test('WorkSummaryResponse: an absent rating stays absent', () {
    final r = WorkSummaryResponse.fromJson(<String, dynamic>{
      'month': '2026-11',
      'monthEarnedPaise': 840000,
      'jobsDone': 12,
    });
    expect(r.rating, isNull);
    expect(r.onTimeStreak, 0);
  });

  test('AppConfigResponse: absent fields stay null, wrong types ignored', () {
    final r = AppConfigResponse.fromJson(<String, dynamic>{
      'version': 7,
      'support': {'opsPhone': '+914652000000'},
      'flags': {'crew_lead_enabled': 'yes', 'rating_display_mode': 'HIDDEN'},
    });
    expect(r.version, 7);
    expect(r.support.opsPhone, '+914652000000');
    expect(r.support.opsWhatsApp, isNull);
    expect(r.flags.crewLeadEnabled, isNull);
    expect(r.flags.ratingDisplayMode, 'HIDDEN');
    expect(r.attendance.geofenceRadiusM, isNull);
  });

  test('JobsResponse and ApplicationsResponse parse', () {
    final jobs = JobsResponse.fromJson(<String, dynamic>{
      'items': [
        {..._offer(), 'days': 6, 'applied': true, 'distanceKm': 4},
      ],
    });
    expect(jobs.items.single.days, 6);
    expect(jobs.items.single.applied, isTrue);
    expect(jobs.items.single.distanceKm, 4.0);

    final apps = ApplicationsResponse.fromJson(<String, dynamic>{
      'items': [
        {..._offer(), 'jobId': 'j1', 'status': 'WAITING'},
      ],
    });
    expect(apps.items.single.status, 'WAITING');
  });

  group('request bodies', () {
    test('decline without a reason sends an empty body', () {
      expect(const DeclineOfferRequest().toJson(), isEmpty);
      expect(const DeclineOfferRequest(reasonCode: 'TOO_FAR').toJson(), {
        'reasonCode': 'TOO_FAR',
      });
    });

    test('confirmation', () {
      expect(
        const ConfirmationRequest(
          prompt: ConfirmationPromptWire.evening,
          coming: false,
        ).toJson(),
        {'prompt': 'EVENING', 'answer': 'NO'},
      );
    });

    test('an attendance body is identical every time it is serialised', () {
      final body = AttendanceEventRequest(
        kind: AttendanceKindWire.checkIn,
        location: CapturedLocation(
          lat: 8.1833,
          lng: 77.4119,
          accuracyM: 12,
          provider: 'fused',
          fixAt: DateTime.utc(2026, 11, 18, 5, 21),
        ),
        timing: CaptureTiming(
          deviceWallClock: DateTime.utc(2026, 11, 18, 5, 21, 3),
          elapsedSinceBootMs: 987654,
        ),
        integrity: const IntegritySignals(isMockReading: false),
        photoObjectKey: 'checkins/b1/abc.jpg',
      );

      // The outbox replays the stored body on retry; nothing in it may read
      // a clock or a sensor at send time.
      expect(jsonEncode(body.toJson()), jsonEncode(body.toJson()));
      expect(body.toJson()['timing'], {
        'deviceWallClock': '2026-11-18T05:21:03.000Z',
        'elapsedSinceBootMs': 987654,
      });
      expect(body.toJson()['blockedOnDevice'], isFalse);
      expect(body.toJson().containsKey('businessCode'), isFalse);
    });
  });

  test('presign and attendance responses parse', () {
    final presign = PresignUploadResponse.fromJson(<String, dynamic>{
      'uploadUrl': 'https://r2.example/put',
      'objectKey': 'checkins/b1/abc.jpg',
      'expiresAt': '2026-11-18T05:31:00Z',
      'headers': {'Content-Type': 'image/jpeg', 'bad': 1},
    });
    expect(presign.headers, {'Content-Type': 'image/jpeg'});

    final verdict = AttendanceEventResponse.fromJson(<String, dynamic>{
      'verdict': 'UNDER_REVIEW',
      'reasonCode': 'MOCK_LOCATION',
      'booking': _booking(),
    });
    expect(verdict.verdict, 'UNDER_REVIEW');
    expect(verdict.booking?.id, 'b1');
  });
}
