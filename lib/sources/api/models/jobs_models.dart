/// `GET /v1/jobs` and `GET /v1/workers/me/applications` — the Jobs tab.
///
/// ⚠ Proposed contract, **and not in scope**: self-service browse is excluded
/// by BRD §4.2 / PRD §8 `[D]`. The Home design adds a Jobs tab by decision
/// (CLAUDE.md §7), pending a recorded scope change. Modelled so the tab can be
/// built when that lands; do not ask the backend to build these first.
library;

import 'json_read.dart';

class JobsResponse {
  const JobsResponse({required this.items, this.skipped = 0});

  factory JobsResponse.fromJson(Map<String, dynamic> json) {
    final items = readItems(json, 'items', OpenJobResponse.fromJson);
    return JobsResponse(items: items.items, skipped: items.skipped);
  }

  final List<OpenJobResponse> items;
  final int skipped;
}

/// A job open to applications. Like an offer: **area only, no business**
/// (BR-03) — there is no field to read one into.
class OpenJobResponse {
  const OpenJobResponse({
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

  factory OpenJobResponse.fromJson(Map<String, dynamic> json) =>
      OpenJobResponse(
        id: requireString(json, 'id'),
        roleCode: requireString(json, 'roleCode'),
        roleLabel: requireString(json, 'roleLabel'),
        areaLabel: requireString(json, 'areaLabel'),
        startsAt: requireDate(json, 'startsAt'),
        endsAt: requireDate(json, 'endsAt'),
        payPaise: requireInt(json, 'payPaise'),
        distanceKm: readDouble(json, 'distanceKm'),
        days: readInt(json, 'days') ?? 1,
        applied: readBool(json, 'applied'),
      );

  final String id;
  final String roleCode;
  final String roleLabel;
  final String areaLabel;

  /// First day's start and end, for a multi-day job.
  final DateTime startsAt;
  final DateTime endsAt;

  /// Per day.
  final int payPaise;

  final double? distanceKm;

  /// How many consecutive days — "per day · 6 days" in the design.
  final int days;

  /// Whether this Partner has an application on it.
  final bool applied;
}

class ApplicationsResponse {
  const ApplicationsResponse({required this.items, this.skipped = 0});

  factory ApplicationsResponse.fromJson(Map<String, dynamic> json) {
    final items = readItems(json, 'items', ApplicationResponse.fromJson);
    return ApplicationsResponse(items: items.items, skipped: items.skipped);
  }

  final List<ApplicationResponse> items;
  final int skipped;
}

/// One application. Also the body of `POST /v1/jobs/{id}/applications`.
class ApplicationResponse {
  const ApplicationResponse({
    required this.id,
    required this.jobId,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.status,
  });

  factory ApplicationResponse.fromJson(Map<String, dynamic> json) =>
      ApplicationResponse(
        id: requireString(json, 'id'),
        jobId: requireString(json, 'jobId'),
        roleLabel: requireString(json, 'roleLabel'),
        areaLabel: requireString(json, 'areaLabel'),
        startsAt: requireDate(json, 'startsAt'),
        endsAt: requireDate(json, 'endsAt'),
        payPaise: requireInt(json, 'payPaise'),
        status: readString(json, 'status') ?? '',
      );

  final String id;
  final String jobId;
  final String roleLabel;
  final String areaLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;

  /// `WAITING` · `PICKED` · `NOT_PICKED` · `WITHDRAWN`. A picked application
  /// becomes an offer in `GET /v1/shifts`.
  final String status;
}
