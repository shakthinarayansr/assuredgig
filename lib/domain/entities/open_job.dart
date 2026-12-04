/// A job open to applications, on the Jobs tab.
///
/// ⚠ The Jobs tab is self-service browse — excluded by BRD §4.2 `[D]`, present
/// by decision (CLAUDE.md §7). Like `ShiftOffer`, it has **no business or
/// venue field** (BR-03).
class OpenJob {
  const OpenJob({
    required this.id,
    required this.roleCode,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    this.distanceKm,
    this.days = 1,
    this.applied = false,
  });

  final String id;
  final String roleCode;
  final String roleLabel;
  final String areaLabel;

  /// The first day, for a multi-day job.
  final DateTime startsAt;
  final DateTime endsAt;

  /// Per day.
  final int payPaise;

  final double? distanceKm;
  final int days;
  final bool applied;
}

/// One of this Partner's applications.
class JobApplication {
  const JobApplication({
    required this.id,
    required this.jobId,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.status,
  });

  final String id;
  final String jobId;
  final String roleLabel;
  final String areaLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;
  final ApplicationStatus status;
}

/// [picked] means it became an offer; the reply happens there, not here.
/// [unknown] is never read as picked.
enum ApplicationStatus { waiting, picked, notPicked, withdrawn, unknown }
