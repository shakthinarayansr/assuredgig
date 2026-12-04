import '../../domain/entities/open_job.dart';
import '../../sources/api/models/jobs_models.dart';

extension OpenJobResponseMapper on OpenJobResponse {
  OpenJob toEntity() => OpenJob(
    id: id,
    roleCode: roleCode,
    roleLabel: roleLabel,
    areaLabel: areaLabel,
    startsAt: startsAt,
    endsAt: endsAt,
    payPaise: payPaise,
    distanceKm: distanceKm,
    days: days,
    applied: applied,
  );
}

extension ApplicationResponseMapper on ApplicationResponse {
  JobApplication toEntity() => JobApplication(
    id: id,
    jobId: jobId,
    roleLabel: roleLabel,
    areaLabel: areaLabel,
    startsAt: startsAt,
    endsAt: endsAt,
    payPaise: payPaise,
    status: applicationStatusFromWire(status),
  );
}

/// Unknown is never read as picked.
ApplicationStatus applicationStatusFromWire(String wire) =>
    switch (wire.toUpperCase()) {
      'WAITING' || 'PENDING' => ApplicationStatus.waiting,
      'PICKED' => ApplicationStatus.picked,
      'NOT_PICKED' || 'REJECTED' => ApplicationStatus.notPicked,
      'WITHDRAWN' => ApplicationStatus.withdrawn,
      _ => ApplicationStatus.unknown,
    };
