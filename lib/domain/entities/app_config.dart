/// The server-owned settings the app reads instead of compiling in
/// (CLAUDE.md §2 principle 4, NFR-08/09).
///
/// Everything here is nullable or has a documented default because the config
/// may not have loaded yet, or may not carry a field. A screen that needs a
/// missing value hides its control — it never invents a phone number or a
/// threshold.
class AppConfig {
  const AppConfig({
    required this.version,
    this.support = const SupportContacts(),
    this.flags = const FeatureFlags(),
    this.attendance = const AttendanceRules(),
  });

  /// Nothing loaded yet: every control that depends on config stays hidden.
  static const AppConfig none = AppConfig(version: 0);

  final int version;
  final SupportContacts support;
  final FeatureFlags flags;
  final AttendanceRules attendance;
}

/// How to reach ops. Each null hides the button that would dial it.
class SupportContacts {
  const SupportContacts({
    this.opsPhone,
    this.opsWhatsApp,
    this.womenSupportPhone,
    this.hoursLabel,
  });

  /// E.164. Also the number an SOS failure must show (SAFE-01).
  final String? opsPhone;
  final String? opsWhatsApp;

  /// The route staffed by a woman team member (SUP-03).
  final String? womenSupportPhone;

  /// Already localised.
  final String? hoursLabel;
}

/// PRD §10 flags, at their recommended defaults when the server says nothing.
class FeatureFlags {
  const FeatureFlags({
    this.reliabilityVisible = false,
    this.ratingDisplay = RatingDisplay.aggregate,
    this.docsInApp = false,
    this.crewLeadEnabled = false,
  });

  /// Off at pilot — the score does nothing yet (BRD §3).
  final bool reliabilityVisible;

  /// Open Decision 7, defaulting to aggregate.
  final RatingDisplay ratingDisplay;

  /// Open Decision 4, defaulting to offline documents.
  final bool docsInApp;

  /// Off at pilot (PRD v2.2 §4.6).
  final bool crewLeadEnabled;
}

enum RatingDisplay { aggregate, individual, hidden }

/// Attendance thresholds — used to choose a message, never to decide (TRD
/// §7.3). Null when not served: the check-in screen then shows no countdown
/// or distance hint rather than a guessed one.
class AttendanceRules {
  const AttendanceRules({
    this.geofenceRadiusM,
    this.accuracyThresholdM,
    this.checkInOpensBefore,
    this.noShowGrace,
    this.checkOutGrace,
  });

  final int? geofenceRadiusM;
  final int? accuracyThresholdM;
  final Duration? checkInOpensBefore;
  final Duration? noShowGrace;
  final Duration? checkOutGrace;
}
