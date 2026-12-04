import 'json_read.dart';

/// `GET /v1/config` — the versioned server config (TRD §9 "Fetch config",
/// CLAUDE.md §2 principle 4).
///
/// ⚠ Proposed contract, not an observed one. Every field is optional on the
/// wire: a missing value stays null and the screen that needs it hides its
/// control, rather than the client inventing a threshold or a phone number.
class AppConfigResponse {
  const AppConfigResponse({
    required this.version,
    required this.support,
    required this.flags,
    required this.attendance,
  });

  factory AppConfigResponse.fromJson(Map<String, dynamic> json) =>
      AppConfigResponse(
        version: readInt(json, 'version') ?? 0,
        support: SupportConfigResponse.fromJson(readObject(json, 'support')),
        flags: FeatureFlagsResponse.fromJson(readObject(json, 'flags')),
        attendance: AttendanceRulesResponse.fromJson(
          readObject(json, 'attendance'),
        ),
      );

  /// Bumped on every change, so a cached copy knows it is stale.
  final int version;

  final SupportConfigResponse support;
  final FeatureFlagsResponse flags;
  final AttendanceRulesResponse attendance;
}

/// How to reach ops (SUP-01/03, `2026-09-09-ops-support-number.md`).
class SupportConfigResponse {
  const SupportConfigResponse({
    this.opsPhone,
    this.opsWhatsApp,
    this.womenSupportPhone,
    this.hoursLabel,
  });

  factory SupportConfigResponse.fromJson(Map<String, dynamic> json) =>
      SupportConfigResponse(
        opsPhone: readString(json, 'opsPhone'),
        opsWhatsApp: readString(json, 'opsWhatsApp'),
        womenSupportPhone: readString(json, 'womenSupportPhone'),
        hoursLabel: readString(json, 'hoursLabel'),
      );

  /// E.164. Also the SOS fallback that must be shown on failure (SAFE-01).
  final String? opsPhone;

  /// E.164, opened as a WhatsApp chat.
  final String? opsWhatsApp;

  /// The route staffed by a woman team member (SUP-03).
  final String? womenSupportPhone;

  /// Already localised — "8 AM to 8 PM, every day".
  final String? hoursLabel;
}

/// Feature flags (PRD §10). Absent means the flag's documented default.
class FeatureFlagsResponse {
  const FeatureFlagsResponse({
    this.reliabilityVisible,
    this.ratingDisplayMode,
    this.docsInApp,
    this.crewLeadEnabled,
  });

  factory FeatureFlagsResponse.fromJson(Map<String, dynamic> json) =>
      FeatureFlagsResponse(
        reliabilityVisible: readOptionalBool(json, 'reliability_visible'),
        ratingDisplayMode: readString(json, 'rating_display_mode'),
        docsInApp: readOptionalBool(json, 'docs_in_app'),
        crewLeadEnabled: readOptionalBool(json, 'crew_lead_enabled'),
      );

  final bool? reliabilityVisible;

  /// `AGGREGATE` · `INDIVIDUAL` · `HIDDEN`.
  final String? ratingDisplayMode;

  final bool? docsInApp;
  final bool? crewLeadEnabled;
}

/// Attendance thresholds. The client uses them **to pick a message only**;
/// the server re-evaluates every check-in and its verdict is final (TRD §7.3,
/// CLAUDE.md §2 principle 3).
class AttendanceRulesResponse {
  const AttendanceRulesResponse({
    this.geofenceRadiusM,
    this.accuracyThresholdM,
    this.checkInOpensMinutesBefore,
    this.noShowGraceMinutes,
    this.checkOutGraceMinutes,
  });

  factory AttendanceRulesResponse.fromJson(Map<String, dynamic> json) =>
      AttendanceRulesResponse(
        geofenceRadiusM: readInt(json, 'geofenceRadiusM'),
        accuracyThresholdM: readInt(json, 'accuracyThresholdM'),
        checkInOpensMinutesBefore: readInt(json, 'checkInOpensMinutesBefore'),
        noShowGraceMinutes: readInt(json, 'noShowGraceMinutes'),
        checkOutGraceMinutes: readInt(json, 'checkOutGraceMinutes'),
      );

  final int? geofenceRadiusM;
  final int? accuracyThresholdM;
  final int? checkInOpensMinutesBefore;
  final int? noShowGraceMinutes;
  final int? checkOutGraceMinutes;
}
