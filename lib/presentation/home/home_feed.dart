import '../../domain/entities/booking.dart';
import '../../domain/entities/shift_offer.dart';
import '../../domain/entities/work_summary.dart';

/// Everything the Home tab shows beyond who the Partner is.
///
/// Passed in, not fetched. No offers, bookings or summary endpoint exists yet,
/// so the router hands Home [HomeFeed.empty] and the vetting / nothing-booked
/// states are what ships; the populated layout is exercised by its widget
/// tests. When the endpoints land, a bloc reads them cache-first (CLAUDE.md §4)
/// and builds this.
class HomeFeed {
  const HomeFeed({
    this.today,
    this.offers = const <ShiftOffer>[],
    this.upcoming = const <Booking>[],
    this.summary,
    this.appliedWaiting = 0,
  });

  static const HomeFeed empty = HomeFeed();

  /// The booking that starts today, if any. Shown first: it is the one with a
  /// check-in attached.
  final Booking? today;

  /// Waiting on a yes or no, soonest deadline first. Their count is the badge
  /// on the Home tab.
  final List<ShiftOffer> offers;

  /// Booked and still ahead, soonest first. Excludes [today].
  final List<Booking> upcoming;

  /// Null for a Partner with no completed work.
  final WorkSummary? summary;

  /// Applications still waiting on ops, from the Jobs tab.
  final int appliedWaiting;

  bool get hasNothingBooked =>
      today == null && offers.isEmpty && upcoming.isEmpty;
}
