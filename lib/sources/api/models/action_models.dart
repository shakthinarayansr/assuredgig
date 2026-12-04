/// Bodies for the write endpoints behind Home's buttons.
///
/// ⚠ Proposed contract, not an observed one (see
/// `ai_tools/proposals/2026-12-04-home-screen-api-contract.md`).
///
/// Every write here rides the outbox (CLAUDE.md §2 principle 1). Two rules
/// follow, and these classes are shaped to keep them:
///
///   * the `Idempotency-Key` travels as a **header**, generated once at row
///     creation — it is not a field here, so a body can never carry a fresh one;
///   * a body is **serialised once into the outbox row** and replayed byte for
///     byte, so nothing in `toJson` may read a clock or a sensor. Capture
///     times are fields, filled at capture.
library;

import 'json_read.dart';
import 'shift_models.dart';

/// `POST /v1/offers/{id}/decline` (OFFER-03, OFFER-05). Accept takes no body
/// and answers with the new booking as a [BookingResponse].
class DeclineOfferRequest {
  const DeclineOfferRequest({this.reasonCode});

  /// From the fixed decline-reason list (OFFER-05). Optional — declining
  /// without a reason is allowed and must stay one tap.
  final String? reasonCode;

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (reasonCode != null) 'reasonCode': reasonCode,
  };
}

/// Which pre-shift prompt is being answered (CONF-01/02).
enum ConfirmationPromptWire {
  evening('EVENING'),
  morning('MORNING');

  const ConfirmationPromptWire(this.wire);
  final String wire;
}

/// `POST /v1/bookings/{id}/confirmation`. Answers with the updated booking.
class ConfirmationRequest {
  const ConfirmationRequest({required this.prompt, required this.coming});

  final ConfirmationPromptWire prompt;

  /// False is a negative response, which surfaces to ops immediately
  /// (CONF-04). It is not the same as cancelling (CONF-05).
  final bool coming;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'prompt': prompt.wire,
    'answer': coming ? 'YES' : 'NO',
  };
}

/// What a presigned URL is for. One object per URL (TRD §9).
enum UploadPurposeWire {
  checkInPhoto('CHECK_IN_PHOTO'),
  checkOutPhoto('CHECK_OUT_PHOTO');

  const UploadPurposeWire(this.wire);
  final String wire;
}

/// `POST /v1/uploads/presign` (TRD §7.6 step 2).
class PresignUploadRequest {
  const PresignUploadRequest({
    required this.purpose,
    required this.bookingId,
    required this.byteLength,
    this.contentType = 'image/jpeg',
  });

  final UploadPurposeWire purpose;
  final String bookingId;

  /// After downscaling — the budget is ≤ 200 KB (TRD §13).
  final int byteLength;

  final String contentType;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'purpose': purpose.wire,
    'bookingId': bookingId,
    'byteLength': byteLength,
    'contentType': contentType,
  };
}

class PresignUploadResponse {
  const PresignUploadResponse({
    required this.uploadUrl,
    required this.objectKey,
    required this.expiresAt,
    this.headers = const <String, String>{},
  });

  factory PresignUploadResponse.fromJson(Map<String, dynamic> json) {
    final headers = readObject(json, 'headers');
    return PresignUploadResponse(
      uploadUrl: requireString(json, 'uploadUrl'),
      objectKey: requireString(json, 'objectKey'),
      expiresAt: requireDate(json, 'expiresAt'),
      headers: <String, String>{
        for (final entry in headers.entries)
          if (entry.value is String) entry.key: entry.value as String,
      },
    );
  }

  /// `PUT` the image here, directly — never through the API.
  final String uploadUrl;

  /// Stored in the outbox row with the event, so a retry reuses the same
  /// object rather than uploading a second one (TRD §7.6).
  final String objectKey;

  final DateTime expiresAt;

  /// Headers the `PUT` must carry, as the storage provider signed them.
  final Map<String, String> headers;
}

enum AttendanceKindWire {
  checkIn('CHECK_IN'),
  checkOut('CHECK_OUT');

  const AttendanceKindWire(this.wire);
  final String wire;
}

/// `POST /v1/bookings/{id}/attendance` — a check-in or check-out with its full
/// evidence (TRD §7, CHK-01…06).
///
/// **Coordinates and the photo key are PII.** This object never goes into a
/// log, a breadcrumb or a crash report (CLAUDE.md §6).
class AttendanceEventRequest {
  const AttendanceEventRequest({
    required this.kind,
    required this.location,
    required this.timing,
    required this.integrity,
    this.photoObjectKey,
    this.businessCode,
    this.blockedOnDevice = false,
  });

  final AttendanceKindWire kind;
  final CapturedLocation location;
  final CaptureTiming timing;
  final IntegritySignals integrity;

  /// From [PresignUploadResponse.objectKey]. Null only when the device
  /// blocked the attempt before taking a photo.
  final String? photoObjectKey;

  /// Business-supplied code, on high-value shifts only (CHK-05).
  final String? businessCode;

  /// The device refused this check-in on a positive primary mock signal — and
  /// still sends it, so ops sees the attempt (TRD §7.2: block *and* report).
  final bool blockedOnDevice;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'kind': kind.wire,
    'location': location.toJson(),
    'timing': timing.toJson(),
    'integrity': integrity.toJson(),
    if (photoObjectKey != null) 'photoObjectKey': photoObjectKey,
    if (businessCode != null) 'businessCode': businessCode,
    'blockedOnDevice': blockedOnDevice,
  };
}

/// One location reading, as the device took it (TRD §7.1).
class CapturedLocation {
  const CapturedLocation({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.provider,
    required this.fixAt,
  });

  final double lat;
  final double lng;

  /// Horizontal accuracy. The server re-applies its accuracy gate.
  final double accuracyM;

  /// `gps` · `fused` · `network`, as the platform reports it.
  final String provider;

  /// The fix's own timestamp, from the location provider.
  final DateTime fixAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'provider': provider,
    'fixAt': fixAt.toUtc().toIso8601String(),
  };
}

/// Two of the timing triple; the server adds its own receipt time (TRD §7.4).
class CaptureTiming {
  const CaptureTiming({
    required this.deviceWallClock,
    required this.elapsedSinceBootMs,
  });

  /// Untrusted — sent so the server can measure the skew, not believe it.
  final DateTime deviceWallClock;

  /// Monotonic; cannot be moved by changing the phone's clock.
  final int elapsedSinceBootMs;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'deviceWallClock': deviceWallClock.toUtc().toIso8601String(),
    'elapsedSinceBootMs': elapsedSinceBootMs,
  };
}

/// Mock-location and plausibility signals, **evaluated server-side** (TRD
/// §7.2). Null means "could not be read on this device", not "clean".
class IntegritySignals {
  const IntegritySignals({
    required this.isMockReading,
    this.mockAppSelected,
    this.developerOptionsOn,
    this.fusedVsGpsDeltaM,
  });

  /// Primary signal: `isFromMockProvider()` / `isMock()` on the reading.
  final bool isMockReading;

  /// Secondary signals — flags for scoring, never a block on their own.
  final bool? mockAppSelected;
  final bool? developerOptionsOn;
  final double? fusedVsGpsDeltaM;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'isMockReading': isMockReading,
    if (mockAppSelected != null) 'mockAppSelected': mockAppSelected,
    if (developerOptionsOn != null) 'developerOptionsOn': developerOptionsOn,
    if (fusedVsGpsDeltaM != null) 'fusedVsGpsDeltaM': fusedVsGpsDeltaM,
  };
}

/// The server's verdict on an attendance event.
class AttendanceEventResponse {
  const AttendanceEventResponse({
    required this.verdict,
    this.reasonCode,
    this.booking,
  });

  factory AttendanceEventResponse.fromJson(Map<String, dynamic> json) {
    final booking = readObject(json, 'booking');
    return AttendanceEventResponse(
      verdict: readString(json, 'verdict') ?? '',
      reasonCode: readString(json, 'reasonCode'),
      booking: booking.isEmpty ? null : BookingResponse.fromJson(booking),
    );
  }

  /// `ACCEPTED` · `UNDER_REVIEW` · `REJECTED`. Under review is not a
  /// rejection: the copy does not accuse, and pay is not affected (BR-23).
  final String verdict;

  /// Why, when not accepted — one of the distinct codes mapped in
  /// `data/mappers/action_failure_mappers.dart`.
  final String? reasonCode;

  final BookingResponse? booking;
}
