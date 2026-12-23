import 'dart:async';

import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../../domain/support.dart';

enum TripPhase { idle, searching, arriving, riding, completed }

class TripState extends Equatable {
  const TripState({
    this.phase = TripPhase.idle,
    this.pickup = Place.pickup,
    this.stops = const [],
    this.destination,
    this.type = RideType.wave,
    this.progress = 0,
    this.driver,
    this.promo,
    this.paymentId,
    this.business = false,
    this.messages = const [],
  });

  final TripPhase phase;
  final Place pickup;
  final List<Place> stops;
  final Place? destination;
  final RideType type;

  /// Completion of the current phase, 0 to 1.
  final double progress;
  final Driver? driver;
  final Promo? promo;

  /// Null uses the default payment method.
  final String? paymentId;
  final bool business;
  final List<TicketMessage> messages;

  List<Place> get route => [pickup, ...stops, ?destination];
  double get km => CityGrid.length(route);
  int get minutes => tripMinutes(km, stops: stops.length);

  Fare quote(RideType type, DateTime at) =>
      Fare.quote(type: type, km: km, at: at, stops: stops.length, promo: promo);

  int get minutesAway => (type.etaMinutes * (1 - progress)).ceil().clamp(1, 60);
  int get minutesLeft => (minutes * (1 - progress)).ceil().clamp(1, 600);

  /// Free until the driver is halfway to the pickup, then $3.
  int get cancellationFee =>
      phase == TripPhase.arriving && progress > 0.5 ? 300 : 0;

  TripState copyWith({
    TripPhase? phase,
    RideType? type,
    double? progress,
    Driver? driver,
    Promo? Function()? promo,
    String? paymentId,
    bool? business,
    List<TicketMessage>? messages,
  }) => TripState(
    phase: phase ?? this.phase,
    pickup: pickup,
    stops: stops,
    destination: destination,
    type: type ?? this.type,
    progress: progress ?? this.progress,
    driver: driver ?? this.driver,
    promo: promo == null ? this.promo : promo(),
    paymentId: paymentId ?? this.paymentId,
    business: business ?? this.business,
    messages: messages ?? this.messages,
  );

  @override
  List<Object?> get props => [
    phase,
    pickup,
    stops,
    destination,
    type,
    progress,
    driver,
    promo,
    paymentId,
    business,
    messages,
  ];
}

/// Plans a trip, then simulates matching, arrival and the journey on a timer.
class TripCubit extends Cubit<TripState> {
  TripCubit() : super(const TripState());

  static const maxStops = 2;
  static const _tick = Duration(milliseconds: 100);

  Timer? _timer;

  void plan({
    Place pickup = Place.pickup,
    required Place destination,
    List<Place> stops = const [],
    RideType? type,
    String? paymentId,
  }) {
    if (state.phase != TripPhase.idle) return;
    emit(
      TripState(
        pickup: pickup,
        stops: stops.take(maxStops).toList(),
        destination: destination,
        type: type ?? state.type,
        paymentId: paymentId,
        business: state.business,
      ),
    );
  }

  void chooseType(RideType type) => emit(state.copyWith(type: type));
  void choosePayment(String id) => emit(state.copyWith(paymentId: id));
  void applyPromo(Promo? promo) => emit(state.copyWith(promo: () => promo));
  void setBusiness(bool value) => emit(state.copyWith(business: value));

  void request(Driver driver) {
    if (state.destination == null || state.phase != TripPhase.idle) return;
    emit(
      state.copyWith(phase: TripPhase.searching, progress: 0, driver: driver),
    );
    _timer = Timer.periodic(_tick, (_) => _advance());
  }

  void _advance() {
    final step = switch (state.phase) {
      TripPhase.searching => 0.05,
      TripPhase.arriving => 0.0125,
      _ => 0.008,
    };
    final next = state.progress + step;
    if (next < 1) return emit(state.copyWith(progress: next));
    switch (state.phase) {
      case TripPhase.searching:
        emit(state.copyWith(phase: TripPhase.arriving, progress: 0));
      case TripPhase.arriving:
        emit(state.copyWith(phase: TripPhase.riding, progress: 0));
      case TripPhase.riding:
        _timer?.cancel();
        emit(state.copyWith(phase: TripPhase.completed, progress: 1));
      case TripPhase.idle || TripPhase.completed:
        _timer?.cancel();
    }
  }

  /// Sends [text] to the driver, who answers with a canned acknowledgement.
  void message(String text) => emit(
    state.copyWith(
      messages: [
        ...state.messages,
        TicketMessage(text: text, at: DateTime.now()),
        TicketMessage(
          text: state.phase == TripPhase.riding
              ? 'Of course, no problem.'
              : 'Got it. See you in ${state.minutesAway} min.',
          at: DateTime.now(),
          fromRider: false,
        ),
      ],
    ),
  );

  void reset() {
    _timer?.cancel();
    emit(TripState(type: state.type, business: state.business));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
