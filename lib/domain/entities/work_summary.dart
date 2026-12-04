/// The totals the Home brand card shows for a Partner who has worked.
///
/// ⚠ Drawn by the Home design, not specified by BRD/PRD v2.2: earnings and
/// rating on Home are a recorded deviation (CLAUDE.md §7). The server computes
/// every figure here — the client never sums or scores (BR-04, BR-05).
class WorkSummary {
  const WorkSummary({
    required this.monthEarnedPaise,
    required this.jobsDone,
    required this.onTimeStreak,
    this.month,
    this.rating,
  });

  /// The first day of the month [monthEarnedPaise] covers, as the server
  /// counted it. Null when not sent; the card then labels it with today.
  final DateTime? month;

  /// Earned in [month], in paise.
  final int monthEarnedPaise;

  final int jobsDone;

  /// Null while ratings are not shown — Open Decision 7 and the pilot's
  /// inactive score (BRD §3) both mean the server may send nothing.
  final double? rating;

  /// Consecutive shifts checked in on time, as the server counts them.
  final int onTimeStreak;
}
