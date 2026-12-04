import '../../domain/entities/shift_record.dart';
import '../../domain/entities/work_summary.dart';
import '../../sources/api/models/work_models.dart';

extension WorkSummaryResponseMapper on WorkSummaryResponse {
  WorkSummary toEntity() => WorkSummary(
    month: monthFromWire(month),
    monthEarnedPaise: monthEarnedPaise,
    jobsDone: jobsDone,
    rating: rating,
    onTimeStreak: onTimeStreak,
  );
}

extension ShiftRecordResponseMapper on ShiftRecordResponse {
  ShiftRecord toEntity() => ShiftRecord(
    id: id,
    roleLabel: roleLabel,
    venueName: venueName,
    startsAt: startsAt,
    endsAt: endsAt,
    outcome: shiftOutcomeFromWire(outcome),
    payPaise: payPaise,
    noShowReason: noShowReason,
  );
}

/// `DISPUTED` maps to [ShiftOutcome.unknown] until disputes (S-27) are built:
/// the record stays in the list, but is neither earned nor absent.
ShiftOutcome shiftOutcomeFromWire(String wire) => switch (wire.toUpperCase()) {
  'COMPLETED' => ShiftOutcome.completed,
  'NO_SHOW' => ShiftOutcome.noShow,
  _ => ShiftOutcome.unknown,
};

/// `YYYY-MM` to the first of that month. Null if malformed.
DateTime? monthFromWire(String wire) {
  final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(wire);
  if (match == null) return null;
  final month = int.parse(match.group(2)!);
  if (month < 1 || month > 12) return null;
  return DateTime(int.parse(match.group(1)!), month);
}
