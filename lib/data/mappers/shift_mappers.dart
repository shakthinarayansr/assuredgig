import '../../domain/entities/booking.dart';
import '../../domain/entities/shift_offer.dart';
import '../../sources/api/models/shift_models.dart';

/// `GET /v1/shifts` wire shapes to domain entities.
///
/// Every unrecognised wire value lands on the cautious side: an unknown phase
/// never opens check-in, an unknown confirmation is not "confirmed", an
/// unknown women flag is no flag rather than a guess.
extension OfferResponseMapper on OfferResponse {
  ShiftOffer toEntity() => ShiftOffer(
    id: id,
    roleCode: roleCode,
    roleLabel: roleLabel,
    areaLabel: areaLabel,
    startsAt: startsAt,
    endsAt: endsAt,
    payPaise: payPaise,
    replyBy: replyBy,
    headcountBooked: headcountBooked,
    shiftLength: shiftLengthFromWire(shiftLength),
    verifiedVenue: verifiedVenue,
    womenFlag: womenFlagFromWire(womenFlag),
    requirements: requirements,
    transportTerms: transportTerms,
  );
}

extension BookingResponseMapper on BookingResponse {
  Booking toEntity() => Booking(
    id: id,
    roleCode: roleCode,
    roleLabel: roleLabel,
    venueName: venueName,
    areaLabel: areaLabel,
    startsAt: startsAt,
    endsAt: endsAt,
    payPaise: payPaise,
    phase: bookingPhaseFromWire(phase),
    venueLat: venueLat,
    venueLng: venueLng,
    distanceKm: distanceKm,
    confirmed: confirmation.toUpperCase() == 'CONFIRMED',
    confirmFrom: confirmFrom,
    checkedInAt: checkedInAt,
    checkedOutAt: checkedOutAt,
  );
}

BookingPhase bookingPhaseFromWire(String wire) => switch (wire.toUpperCase()) {
  'UPCOMING' => BookingPhase.upcoming,
  'CONFIRM_DUE' => BookingPhase.confirmDue,
  'CHECK_IN_OPEN' => BookingPhase.checkInOpen,
  'ACTIVE' => BookingPhase.active,
  'COMPLETE' || 'COMPLETED' => BookingPhase.complete,
  _ => BookingPhase.unknown,
};

ShiftLength shiftLengthFromWire(String? wire) => switch (wire?.toUpperCase()) {
  'SHORT' => ShiftLength.short,
  'FULL_DAY' => ShiftLength.fullDay,
  _ => ShiftLength.unknown,
};

/// Only an explicit flag from the business counts (BR-14).
WomenFlag womenFlagFromWire(String? wire) => switch (wire?.toUpperCase()) {
  'WOMEN_ONLY' => WomenFlag.only,
  'WOMEN_PREFERRED' => WomenFlag.preferred,
  _ => WomenFlag.none,
};
