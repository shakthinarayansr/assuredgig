/// Why the server refused a shift action — accept, decline, confirm, check in,
/// apply.
///
/// TRD §9 requires distinct codes so each gets its own message instead of a
/// generic failure. The screen picks words from this; the server's verdict is
/// what happened (CLAUDE.md §2 principle 3).
///
/// None of these is a reason to retry. An outbox row that comes back with one
/// is resolved, not re-sent into the same conflict (`data/README.md`).
enum ShiftActionFailure {
  /// Someone else took the last place while this Partner was deciding.
  seatFilled,

  /// Ops took the offer back.
  offerWithdrawn,

  /// The reply deadline passed (OFFER-04).
  offerExpired,

  /// The business cancelled the shift.
  shiftCancelled,

  /// Already answered — harmless, and treated as success by the sync engine.
  alreadyConfirmed,

  /// Check-in was too far from the venue (CHK-02). A route, not a wall: the
  /// venue's coordinates may be wrong (PRD §4.3).
  outsideGeofence,

  /// Check-in was too early or too late (CHK-02).
  outsideWindow,

  /// Mock-location or another integrity signal (CHK-03). Copy does not
  /// accuse, and pay is not affected while ops reviews (BR-23).
  integrityRejected,

  /// The Jobs tab: an application already exists.
  alreadyApplied,

  /// The Jobs tab: the job is no longer open.
  jobClosed,

  /// Not vetted yet, so not eligible (BR-11).
  notVetted,

  /// Signed in on another phone (AUTH-05). The outbox survives re-auth.
  sessionSuperseded,

  /// A code this build does not know.
  unknown,
}
