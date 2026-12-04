/// An accepted offer: a shift this Partner is booked on (S-14, HIST-01).
///
/// No bookings endpoint exists yet; this is shaped by the requirements, not by
/// a wire contract.
class Booking {
  const Booking({
    required this.id,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.confirmed,
    this.venueName,
    this.distanceKm,
    this.confirmFrom,
    this.checkedInAt,
  });

  final String id;

  /// Display label, already localised by the server.
  final String roleLabel;

  /// Known once the booking exists — acceptance is what reveals it (BR-03).
  final String? venueName;

  final String areaLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;

  /// From the Partner's home area, as the server measured it. Null when it
  /// has not been sent.
  final double? distanceKm;

  /// Whether the Partner has answered the pre-shift confirmation (CONF-01/02).
  final bool confirmed;

  /// When the confirmation prompt opens — the evening before (CONF-01). The
  /// server owns the schedule; this is only what the row shows.
  final DateTime? confirmFrom;

  /// Set once a check-in has been captured on this device. The server's
  /// record, not this field, is what counts (TRD §2.1).
  final DateTime? checkedInAt;
}
