import 'json_read.dart';

/// `GET /v1/workers/me/summary` — the numbers on the Home brand card.
///
/// ⚠ Proposed contract, and not in TRD §9: the Home design adds it (CLAUDE.md
/// §7 deviation). Every figure is computed by the server; the client never
/// sums pay or scores a Partner (BR-04, BR-05).
class WorkSummaryResponse {
  const WorkSummaryResponse({
    required this.month,
    required this.monthEarnedPaise,
    required this.jobsDone,
    required this.onTimeStreak,
    this.rating,
  });

  factory WorkSummaryResponse.fromJson(Map<String, dynamic> json) =>
      WorkSummaryResponse(
        month: requireString(json, 'month'),
        monthEarnedPaise: requireInt(json, 'monthEarnedPaise'),
        jobsDone: requireInt(json, 'jobsDone'),
        onTimeStreak: readInt(json, 'onTimeStreak') ?? 0,
        rating: readDouble(json, 'rating'),
      );

  /// The calendar month the earnings cover, `YYYY-MM`, in the server's zone.
  final String month;

  final int monthEarnedPaise;
  final int jobsDone;
  final int onTimeStreak;

  /// Absent while the `rating_display_mode` flag hides ratings (Open
  /// Decision 7) — absent, not zero, so it never reads as a bad rating.
  final double? rating;
}

/// `GET /v1/workers/me/history` — past shifts, newest first (TRD §9
/// "History", HIST-02/04). Paged by cursor.
///
/// ⚠ Proposed contract, not an observed one.
class HistoryResponse {
  const HistoryResponse({
    required this.items,
    this.nextCursor,
    this.skipped = 0,
  });

  factory HistoryResponse.fromJson(Map<String, dynamic> json) {
    final items = readItems(json, 'items', ShiftRecordResponse.fromJson);
    return HistoryResponse(
      items: items.items,
      nextCursor: readString(json, 'nextCursor'),
      skipped: items.skipped,
    );
  }

  final List<ShiftRecordResponse> items;

  /// Null on the last page.
  final String? nextCursor;

  final int skipped;
}

class ShiftRecordResponse {
  const ShiftRecordResponse({
    required this.id,
    required this.roleLabel,
    required this.startsAt,
    required this.endsAt,
    required this.outcome,
    this.venueName,
    this.payPaise,
    this.noShowReason,
  });

  factory ShiftRecordResponse.fromJson(Map<String, dynamic> json) =>
      ShiftRecordResponse(
        id: requireString(json, 'id'),
        roleLabel: requireString(json, 'roleLabel'),
        startsAt: requireDate(json, 'startsAt'),
        endsAt: requireDate(json, 'endsAt'),
        outcome: readString(json, 'outcome') ?? '',
        venueName: readString(json, 'venueName'),
        payPaise: readInt(json, 'payPaise'),
        noShowReason: readString(json, 'noShowReason'),
      );

  final String id;
  final String roleLabel;
  final DateTime startsAt;
  final DateTime endsAt;

  /// `COMPLETED` · `NO_SHOW` · `DISPUTED`.
  final String outcome;

  final String? venueName;

  /// Null for a no-show, or while the amount is being settled.
  final int? payPaise;

  /// Server text, already localised (HIST-04).
  final String? noShowReason;
}
