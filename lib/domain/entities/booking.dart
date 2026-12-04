/// An accepted offer: a shift this Partner is booked on (S-14, HIST-01).
///
/// The wire shape is `BookingResponse`; `data/mappers/shift_mappers.dart`
/// absorbs the difference.
class Booking {
  const Booking({
    required this.id,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.confirmed,
    this.roleCode = '',
    this.phase = BookingPhase.unknown,
    this.venueName,
    this.venueLat,
    this.venueLng,
    this.distanceKm,
    this.confirmFrom,
    this.checkedInAt,
    this.checkedOutAt,
  });

  final String id;

  /// Stable role key. Empty when not sent.
  final String roleCode;

  /// Display label, already localised by the server.
  final String roleLabel;

  /// Known once the booking exists — acceptance is what reveals it (BR-03).
  final String? venueName;

  final String areaLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;

  /// Where S-14 is in its life. The server's state machine, mirrored only to
  /// draw the right screen — server state is truth on every sync (CLAUDE.md §4).
  final BookingPhase phase;

  /// For the check-in screen's distance *message* only. The server decides
  /// whether a check-in was inside the geofence (TRD §7.3).
  final double? venueLat;
  final double? venueLng;

  /// From the Partner's home area, as the server measured it. Null when it
  /// has not been sent.
  final double? distanceKm;

  /// Whether the Partner has answered the pre-shift confirmation (CONF-01/02).
  final bool confirmed;

  /// When the confirmation prompt opens — the evening before (CONF-01). The
  /// server owns the schedule; this is only what the row shows.
  final DateTime? confirmFrom;

  /// The server's record of attendance, once synced. A check-in still in the
  /// outbox is not here — it is the outbox's to show (TRD §2.1).
  final DateTime? checkedInAt;
  final DateTime? checkedOutAt;
}

/// S-14's states. [unknown] is a phase this build does not know; it never
/// opens check-in.
enum BookingPhase {
  upcoming,
  confirmDue,
  checkInOpen,
  active,
  complete,
  unknown,
}
