import '../../domain/entities/shift_action_failure.dart';

/// The server's error `code` (or an attendance `reasonCode`) to a
/// [ShiftActionFailure].
///
/// ⚠ These codes are the ones `ai_tools/proposals/2026-12-04-home-screen-api-contract.md`
/// asks for, not ones observed on the backend. Confirm each against the real
/// server (`.claude/skills/endpoint-probe`) before relying on it, and record
/// what it actually sends in `ai_tools/reasoning/`.
ShiftActionFailure shiftActionFailureFromWire(String? code) =>
    switch (code?.toUpperCase()) {
      'SEAT_FILLED' => ShiftActionFailure.seatFilled,
      'OFFER_WITHDRAWN' => ShiftActionFailure.offerWithdrawn,
      'OFFER_EXPIRED' => ShiftActionFailure.offerExpired,
      'SHIFT_CANCELLED' => ShiftActionFailure.shiftCancelled,
      'ALREADY_CONFIRMED' => ShiftActionFailure.alreadyConfirmed,
      'OUTSIDE_GEOFENCE' => ShiftActionFailure.outsideGeofence,
      'OUTSIDE_WINDOW' => ShiftActionFailure.outsideWindow,
      'INTEGRITY_REJECTED' ||
      'MOCK_LOCATION' => ShiftActionFailure.integrityRejected,
      'ALREADY_APPLIED' => ShiftActionFailure.alreadyApplied,
      'JOB_CLOSED' => ShiftActionFailure.jobClosed,
      'NOT_VETTED' => ShiftActionFailure.notVetted,
      'SESSION_SUPERSEDED' => ShiftActionFailure.sessionSuperseded,
      _ => ShiftActionFailure.unknown,
    };
