import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';

/// An order being assembled: seats, who sits in them, snacks and discount.
class BookingState extends Equatable {
  const BookingState({
    required this.movie,
    required this.screening,
    required this.tier,
    this.seats = const {},
    this.fares = const {},
    this.snacks = const {},
    this.promo,
    this.reward,
  });

  final Movie movie;
  final Screening screening;
  final Tier tier;
  final Set<String> seats;
  final Map<Fare, int> fares;
  final Map<Snack, int> snacks;
  final PromoCode? promo;
  final Reward? reward;

  /// Seats still without a fare.
  int get unassigned =>
      seats.length - fares.values.fold<int>(0, (a, b) => a + b);

  Quote quote(SeatMap map) => Quote.of(
    screening: screening,
    fares: fares,
    premiumSeats: seats.where(map.isPremium).length,
    snacks: snacks,
    tier: tier,
    promo: promo,
    reward: reward,
  );

  BookingState copyWith({
    Set<String>? seats,
    Map<Fare, int>? fares,
    Map<Snack, int>? snacks,
    PromoCode? Function()? promo,
    Reward? Function()? reward,
  }) => BookingState(
    movie: movie,
    screening: screening,
    tier: tier,
    seats: seats ?? this.seats,
    fares: fares ?? this.fares,
    snacks: snacks ?? this.snacks,
    promo: promo == null ? this.promo : promo(),
    reward: reward == null ? this.reward : reward(),
  );

  @override
  List<Object?> get props => [
    movie,
    screening,
    tier,
    seats,
    fares,
    snacks,
    promo,
    reward,
  ];
}

class BookingCubit extends Cubit<BookingState> {
  BookingCubit(Movie movie, Screening screening, Tier tier)
    : super(BookingState(movie: movie, screening: screening, tier: tier));

  /// Returns false when the seat limit is reached.
  bool toggleSeat(String seat) {
    final seats = {...state.seats};
    if (!seats.remove(seat)) {
      if (seats.length >= SeatMap.maxSeats) return false;
      seats.add(seat);
    }
    selectSeats(seats);
    return true;
  }

  /// Replaces the selection. New seats start as adult; removed seats take
  /// adults away first.
  void selectSeats(Set<String> seats) {
    final fares = {...state.fares};
    var change = seats.length - state.seats.length;
    if (change > 0) {
      fares.update(Fare.adult, (n) => n + change, ifAbsent: () => change);
    }
    for (final fare in Fare.values) {
      while (change < 0 && (fares[fare] ?? 0) > 0) {
        fares[fare] = fares[fare]! - 1;
        change++;
      }
    }
    emit(state.copyWith(seats: seats, fares: fares));
  }

  void setFare(Fare fare, int count) =>
      emit(state.copyWith(fares: {...state.fares, fare: count}));

  void setSnack(Snack snack, int quantity) {
    final snacks = {...state.snacks};
    quantity <= 0 ? snacks.remove(snack) : snacks[snack] = quantity;
    emit(state.copyWith(snacks: snacks));
  }

  void usePromo(PromoCode? promo) =>
      emit(state.copyWith(promo: () => promo, reward: () => null));

  void useReward(Reward? reward) =>
      emit(state.copyWith(reward: () => reward, promo: () => null));

  Ticket checkout(Quote quote, String cardLabel, DateTime now) {
    final id = newId();
    final screening = state.screening;
    return Ticket(
      id: id,
      code: 'ST-${id.substring(id.length - 5).toUpperCase()}',
      screeningId: screening.id,
      movieId: state.movie.id,
      cinemaId: screening.cinemaId,
      screen: screening.screen,
      format: screening.format.label,
      startsAt: screening.startsAt,
      minutes: state.movie.minutes,
      seats: sortSeats(state.seats),
      fares: {
        for (final e in state.fares.entries)
          if (e.value > 0) e.key.label: e.value,
      },
      snacks: {for (final e in state.snacks.entries) e.key.name: e.value},
      totalCents: quote.totalCents,
      feeCents: quote.feeCents,
      pointsEarned: Loyalty.pointsFor(
        quote.totalCents - quote.feeCents,
        state.tier,
      ),
      pointsSpent: quote.discountCents > 0 ? state.reward?.points ?? 0 : 0,
      cardLabel: cardLabel,
      bookedAt: now,
    );
  }
}
