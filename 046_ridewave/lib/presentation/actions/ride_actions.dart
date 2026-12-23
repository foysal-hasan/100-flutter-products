import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/ride.dart';
import '../../domain/wallet.dart';
import '../cubits/trip_cubit.dart';
import '../widgets/rating_sheet.dart';

/// Reaches the tab shell from pushed pages.
final rideTabKey = GlobalKey(debugLabel: 'ride_tab');

/// Use cases that touch several collections.
extension RideActions on BuildContext {
  T? find<T extends Entity>(String id) => read<CollectionCubit<T>>().byId(id);

  PaymentMethod? get defaultPayment {
    final methods = read<CollectionCubit<PaymentMethod>>().items;
    return methods.where((m) => m.isDefault).firstOrNull ?? methods.firstOrNull;
  }

  PaymentMethod? paymentFor(TripState trip) => trip.paymentId == null
      ? defaultPayment
      : find<PaymentMethod>(trip.paymentId!) ?? defaultPayment;

  /// Moves money out of WaveCash when [ride] was paid with it.
  Future<void> _chargeWallet(Ride ride, int amount, String title) async {
    if (find<PaymentMethod>(ride.paymentId)?.kind != PaymentKind.wavecash ||
        amount == 0) {
      return;
    }
    await read<CollectionCubit<WalletEntry>>().add(
      WalletEntry(
        id: newId(),
        title: title,
        cents: -amount,
        date: DateTime.now(),
        rideId: ride.id,
      ),
    );
  }

  /// Stores the finished [trip], settles payment and promo, then asks for a
  /// rating.
  Future<void> completeTrip(TripState trip) async {
    final now = DateTime.now();
    final promos = read<CollectionCubit<Promo>>();
    final ride = Ride(
      id: newId(),
      pickup: trip.pickup,
      destination: trip.destination!,
      stops: trip.stops,
      type: trip.type,
      driverId: trip.driver!.id,
      km: trip.km,
      minutes: trip.minutes,
      fare: trip.quote(trip.type, now),
      date: now,
      paymentId: paymentFor(trip)?.id ?? 'cash',
      business: trip.business,
      promoCode: trip.promo?.code,
    );
    read<TripCubit>().reset();
    if (!await read<CollectionCubit<Ride>>().add(ride)) return;
    if (!mounted) return;
    await _chargeWallet(ride, ride.total, 'Trip to ${ride.destination.name}');
    final promo = trip.promo;
    if (promo != null && ride.fare.discount > 0) {
      await promos.update(promo.copyWith(usesLeft: promo.usesLeft - 1));
    }
    if (mounted) await rate(ride);
  }

  Future<void> rate(Ride ride) async {
    final rides = read<CollectionCubit<Ride>>();
    final rated = await sheet<Ride>(
      (_) => RatingSheet(ride: ride, driver: find<Driver>(ride.driverId)),
    );
    if (rated == null) return;
    if (!await rides.update(rated) || !mounted) return;
    final name = find<Driver>(ride.driverId)?.firstName ?? 'your driver';
    await _chargeWallet(rated, rated.tip - ride.tip, 'Tip for $name');
    if (mounted) toast('Thanks for rating $name');
  }

  /// Cancels the running trip, recording the fee when one applies.
  Future<void> cancelTrip() async {
    final cubit = read<TripCubit>();
    final fee = cubit.state.cancellationFee;
    final confirmed = await confirm(
      title: 'Cancel this ride?',
      message: fee == 0
          ? 'Cancelling now is free.'
          : 'Your driver is close, so a ${cents(fee)} fee applies.',
      action: 'Cancel ride',
    );
    final trip = cubit.state;
    if (!confirmed || !mounted) return;
    if (trip.phase != TripPhase.searching && trip.phase != TripPhase.arriving) {
      return toast('Your trip has already started');
    }
    cubit.reset();
    await _recordCancellation(
      pickup: trip.pickup,
      destination: trip.destination!,
      type: trip.type,
      driverId: trip.phase == TripPhase.arriving ? trip.driver!.id : '',
      paymentId: paymentFor(trip)?.id ?? 'cash',
      fee: trip.cancellationFee,
    );
  }

  Future<void> _recordCancellation({
    required Place pickup,
    required Place destination,
    required RideType type,
    required String driverId,
    required String paymentId,
    required int fee,
  }) async {
    final ride = Ride(
      id: newId(),
      pickup: pickup,
      destination: destination,
      type: type,
      driverId: driverId,
      km: 0,
      minutes: 0,
      fare: Fare(cancellation: fee),
      date: DateTime.now(),
      paymentId: paymentId,
      status: RideStatus.cancelled,
    );
    if (await read<CollectionCubit<Ride>>().add(ride) && mounted) {
      await _chargeWallet(ride, fee, 'Cancellation fee');
    }
  }

  /// Returns true when the reservation was cancelled.
  Future<bool> cancelReservation(Reservation item) async {
    final cubit = read<CollectionCubit<Reservation>>();
    final fee = item.cancellationFee(DateTime.now());
    final confirmed = await confirm(
      title: 'Cancel this reservation?',
      message: fee == 0
          ? 'It is free until an hour before pickup.'
          : 'Pickup is less than an hour away, so a ${cents(fee)} fee applies.',
      action: 'Cancel ride',
    );
    if (!confirmed || !await cubit.remove(item.id) || !mounted) return false;
    if (fee > 0) {
      await _recordCancellation(
        pickup: item.pickup,
        destination: item.destination,
        type: item.type,
        driverId: '',
        paymentId: item.paymentId,
        fee: fee,
      );
    } else {
      undoToast('Reservation cancelled', () => cubit.add(item));
    }
    return true;
  }

  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Opens the Ride tab with the route filled in.
  void planTrip({
    required Place pickup,
    required Place destination,
    List<Place> stops = const [],
    RideType? type,
    String? paymentId,
  }) {
    final trip = read<TripCubit>();
    if (trip.state.phase != TripPhase.idle) {
      return toast('Finish your current ride first');
    }
    trip.plan(
      pickup: pickup,
      destination: destination,
      stops: stops,
      type: type,
      paymentId: paymentId,
    );
    Navigator.of(this).popUntil((route) => route.isFirst);
    AppShell.goTo(rideTabKey.currentContext!, 0);
  }
}
