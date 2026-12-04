import 'json_read.dart';

/// `GET /v1/shifts` — the Partner's offers and bookings in one read (TRD §9
/// "List shifts").
///
/// ⚠ Proposed contract, not an observed one: no shifts endpoint exists yet.
/// These are the shapes `ai_tools/proposals/2026-12-04-home-screen-api-contract.md`
/// asks the backend for. Hand-written like `WorkerProfileResponse`, and
/// replaced the same way, by the generated client, when the OpenAPI spec lands
/// (TRD §3).
///
/// Wire vocabulary stays as strings here; `data/` turns it into domain enums,
/// so this layer never decides what `CHECK_IN_OPEN` means.
class ShiftsResponse {
  const ShiftsResponse({
    required this.offers,
    required this.bookings,
    this.serverTime,
    this.skipped = 0,
  });

  factory ShiftsResponse.fromJson(Map<String, dynamic> json) {
    final offers = readItems(json, 'offers', OfferResponse.fromJson);
    final bookings = readItems(json, 'bookings', BookingResponse.fromJson);
    return ShiftsResponse(
      serverTime: readDate(json, 'serverTime'),
      offers: offers.items,
      bookings: bookings.items,
      skipped: offers.skipped + bookings.skipped,
    );
  }

  /// The server's clock at the time of the response. Countdowns ("Reply by",
  /// "Starts in") are drawn against this, not the phone's clock, which a
  /// Partner can set to anything (TRD §7.4).
  final DateTime? serverTime;

  final List<OfferResponse> offers;
  final List<BookingResponse> bookings;

  /// Rows dropped as malformed. Non-zero is a contract bug worth reporting.
  final int skipped;
}

/// One offer, before acceptance.
///
/// **There is no venue, business or address field, on purpose** (BR-03,
/// OFFER-09). If the server sends one, this class does not read it, so nothing
/// above it can display it.
class OfferResponse {
  const OfferResponse({
    required this.id,
    required this.roleCode,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.replyBy,
    this.headcountBooked,
    this.shiftLength,
    this.verifiedVenue = false,
    this.womenFlag,
    this.requirements = const <String>[],
    this.transportTerms,
  });

  factory OfferResponse.fromJson(Map<String, dynamic> json) => OfferResponse(
    id: requireString(json, 'id'),
    roleCode: requireString(json, 'roleCode'),
    roleLabel: requireString(json, 'roleLabel'),
    areaLabel: requireString(json, 'areaLabel'),
    startsAt: requireDate(json, 'startsAt'),
    endsAt: requireDate(json, 'endsAt'),
    payPaise: requireInt(json, 'payPaise'),
    replyBy: requireDate(json, 'replyBy'),
    headcountBooked: readInt(json, 'headcountBooked'),
    shiftLength: readString(json, 'shiftLength'),
    verifiedVenue: readBool(json, 'verifiedVenue'),
    womenFlag: readString(json, 'womenFlag'),
    requirements: readStrings(json, 'requirements'),
    transportTerms: readString(json, 'transportTerms'),
  );

  final String id;

  /// Stable role key — roles are data (BRD §6.2).
  final String roleCode;

  /// Already in the Partner's language.
  final String roleLabel;

  /// Area only (OFFER-09).
  final String areaLabel;

  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;

  /// Offer expiry (OFFER-04).
  final DateTime replyBy;

  /// Others already booked — "You + 5 others" (OFFER-07).
  final int? headcountBooked;

  /// `SHORT` · `FULL_DAY` (OFFER-06).
  final String? shiftLength;

  /// Venue vetting, visible on the offer (SAFE-05).
  final bool verifiedVenue;

  /// `WOMEN_ONLY` · `WOMEN_PREFERRED` · absent. Set by the business, never
  /// inferred (SAFE-04, BR-14).
  final String? womenFlag;

  /// Things to bring or wear, already localised (OFFER-02).
  final List<String> requirements;

  /// Transport terms for a late shift, already localised (SAFE-06).
  final String? transportTerms;
}

/// One booking — an accepted offer.
class BookingResponse {
  const BookingResponse({
    required this.id,
    required this.roleCode,
    required this.roleLabel,
    required this.areaLabel,
    required this.startsAt,
    required this.endsAt,
    required this.payPaise,
    required this.phase,
    required this.confirmation,
    this.venueName,
    this.venueLat,
    this.venueLng,
    this.distanceKm,
    this.confirmFrom,
    this.checkedInAt,
    this.checkedOutAt,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) =>
      BookingResponse(
        id: requireString(json, 'id'),
        roleCode: requireString(json, 'roleCode'),
        roleLabel: requireString(json, 'roleLabel'),
        areaLabel: requireString(json, 'areaLabel'),
        startsAt: requireDate(json, 'startsAt'),
        endsAt: requireDate(json, 'endsAt'),
        payPaise: requireInt(json, 'payPaise'),
        phase: readString(json, 'phase') ?? '',
        confirmation: readString(json, 'confirmation') ?? '',
        venueName: readString(json, 'venueName'),
        venueLat: readDouble(json, 'venueLat'),
        venueLng: readDouble(json, 'venueLng'),
        distanceKm: readDouble(json, 'distanceKm'),
        confirmFrom: readDate(json, 'confirmFrom'),
        checkedInAt: readDate(json, 'checkedInAt'),
        checkedOutAt: readDate(json, 'checkedOutAt'),
      );

  final String id;
  final String roleCode;
  final String roleLabel;
  final String areaLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int payPaise;

  /// `UPCOMING` · `CONFIRM_DUE` · `CHECK_IN_OPEN` · `ACTIVE` · `COMPLETE`
  /// (PRD S-14). The server's state machine; the client mirrors it to draw.
  final String phase;

  /// `PENDING` · `CONFIRMED` · `DECLINED` (CONF-01/02).
  final String confirmation;

  /// Revealed by acceptance (BR-03).
  final String? venueName;

  /// For the check-in screen's distance *message* only — the server decides
  /// the geofence (TRD §7.3).
  final double? venueLat;
  final double? venueLng;

  final double? distanceKm;

  /// When the confirmation prompt opens.
  final DateTime? confirmFrom;

  /// The server's record of attendance, once synced.
  final DateTime? checkedInAt;
  final DateTime? checkedOutAt;
}
