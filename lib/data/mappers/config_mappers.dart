import '../../domain/entities/app_config.dart';
import '../../sources/api/models/config_models.dart';

/// A missing flag takes its PRD §10 recommended default; a missing contact
/// or threshold stays null so the control that needs it hides.
extension AppConfigResponseMapper on AppConfigResponse {
  AppConfig toEntity() {
    const defaults = FeatureFlags();
    Duration? minutes(int? value) =>
        value == null ? null : Duration(minutes: value);

    return AppConfig(
      version: version,
      support: SupportContacts(
        opsPhone: support.opsPhone,
        opsWhatsApp: support.opsWhatsApp,
        womenSupportPhone: support.womenSupportPhone,
        hoursLabel: support.hoursLabel,
      ),
      flags: FeatureFlags(
        reliabilityVisible:
            flags.reliabilityVisible ?? defaults.reliabilityVisible,
        ratingDisplay: ratingDisplayFromWire(flags.ratingDisplayMode),
        docsInApp: flags.docsInApp ?? defaults.docsInApp,
        crewLeadEnabled: flags.crewLeadEnabled ?? defaults.crewLeadEnabled,
      ),
      attendance: AttendanceRules(
        geofenceRadiusM: attendance.geofenceRadiusM,
        accuracyThresholdM: attendance.accuracyThresholdM,
        checkInOpensBefore: minutes(attendance.checkInOpensMinutesBefore),
        noShowGrace: minutes(attendance.noShowGraceMinutes),
        checkOutGrace: minutes(attendance.checkOutGraceMinutes),
      ),
    );
  }
}

RatingDisplay ratingDisplayFromWire(String? wire) =>
    switch (wire?.toUpperCase()) {
      'INDIVIDUAL' => RatingDisplay.individual,
      'HIDDEN' => RatingDisplay.hidden,
      _ => const FeatureFlags().ratingDisplay,
    };
