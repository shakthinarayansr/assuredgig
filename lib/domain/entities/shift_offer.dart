/// A shift ops has offered this Partner, waiting on a yes or no (S-11, S-12).
///
/// There is deliberately **no venue or business field**. Business identity and
/// precise location are not exposed before booking (BR-03, OFFER-09): the
/// server does not send them, and this class has nowhere to put them, so no
/// screen can leak what it was never given.
///
/// Shaped by OFFER-02 and the PRD §4.2 offer-card hierarchy. The wire shape is
/// `OfferResponse`; `data/mappers/shift_mappers.dart` absorbs the difference.
class ShiftOffer {
  const ShiftOffer({
    required this.id,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.replyBy,
    this.roleCode = '',
    this.headcountBooked,
    this.shiftLength = ShiftLength.unknown,
    this.verifiedVenue = false,
    this.womenFlag = WomenFlag.none,
    this.requirements = const <String>[],
    this.transportTerms,
  });

  final String id;

  /// Stable role key — roles are data (BRD §6.2). Empty when not sent.
  final String roleCode;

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

  /// Others already booked on this shift — "You + 5 others" (OFFER-07).
  /// Null when the server has not sent it: unknown is not zero.
  final int? headcountBooked;

  /// Short shift or full day (OFFER-06).
  final ShiftLength shiftLength;

  /// Venue vetting, visible on the offer (SAFE-05).
  final bool verifiedVenue;

  /// Set by the business, never inferred (SAFE-04, BR-14).
  final WomenFlag womenFlag;

  /// What to bring or wear, already localised (OFFER-02).
  final List<String> requirements;

  /// Transport terms for a late shift, already localised (SAFE-06).
  final String? transportTerms;
}

/// OFFER-06's distinction: a 3–4 hour shift or a full day.
enum ShiftLength { short, fullDay, unknown }

/// SAFE-04. [none] when the business set nothing.
enum WomenFlag { none, preferred, only }
