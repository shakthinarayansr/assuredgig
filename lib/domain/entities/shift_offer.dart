/// A shift ops has offered this Partner, waiting on a yes or no (S-11, S-12).
///
/// There is deliberately **no venue or business field**. Business identity and
/// precise location are not exposed before booking (BR-03, OFFER-09): the
/// server does not send them, and this class has nowhere to put them, so no
/// screen can leak what it was never given.
///
/// There is no offers endpoint yet; this is shaped by OFFER-02, not by a wire
/// contract. The mapper, not this class, absorbs whatever the server sends.
class ShiftOffer {
  const ShiftOffer({
    required this.id,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.replyBy,
  });

  final String id;

  /// Display label, already localised by the server — roles are data.
  final String roleLabel;

  /// Area only, never a street address (OFFER-09).
  final String areaLabel;

  final DateTime startsAt;
  final DateTime endsAt;

  /// Integer paise — money does not survive floating point.
  final int payPaise;

  /// When the offer lapses (OFFER-04). The server decides; the client only
  /// counts down to it.
  final DateTime replyBy;
}
