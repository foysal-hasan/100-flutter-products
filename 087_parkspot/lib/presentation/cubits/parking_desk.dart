import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../../domain/vehicle.dart';
import '../../domain/wallet.dart';
import 'prefs_cubit.dart';

/// Use cases that touch several collections at once: parking, bookings, passes
/// and the payments behind them.
class ParkingDesk {
  ParkingDesk.of(BuildContext context)
    : _sessions = context.read(),
      _bookings = context.read(),
      _wallet = context.read(),
      _cards = context.read(),
      _passes = context.read(),
      _prefs = context.read<PrefsCubit>().state;

  static const topUpCents = 2500;

  final CollectionCubit<ParkingSession> _sessions;
  final CollectionCubit<Booking> _bookings;
  final CollectionCubit<WalletEntry> _wallet;
  final CollectionCubit<PaymentCard> _cards;
  final CollectionCubit<ParkingPass> _passes;
  final Prefs _prefs;

  int get balance => walletBalance(_wallet.items);

  /// The default card, or any other that still works.
  PaymentCard? get card {
    final now = DateTime.now();
    final valid = _cards.items.where((c) => !c.isExpiredAt(now)).toList();
    return valid.where((c) => c.isDefault).firstOrNull ?? valid.firstOrNull;
  }

  bool canPay(int cents) => _split(cents).cardCents == 0 || card != null;

  bool hasPass(String lotId, String plate) => _passes.items.any(
    (p) => p.covers(lotId: lotId, plate: plate, at: DateTime.now()),
  );

  /// Active session of [plate], if any.
  ParkingSession? activeFor(String plate) =>
      _sessions.items.where((s) => s.isActive && s.plate == plate).firstOrNull;

  Future<bool> start(
    ParkingLot lot,
    Vehicle vehicle,
    int bay, {
    required Duration planned,
  }) {
    final now = DateTime.now();
    return _sessions.add(
      ParkingSession(
        id: newId(),
        lotId: lot.id,
        lotName: lot.name,
        bay: bay,
        plate: vehicle.plate,
        hourlyCents: lot.hourlyCents,
        dailyCapCents: lot.dailyCapCents,
        start: now,
        plannedEnd: now.add(planned),
        hasPass: hasPass(lot.id, vehicle.plate),
      ),
    );
  }

  /// Ends [session] and pays what is due. Returns the finished session, or null
  /// when saving failed.
  Future<ParkingSession?> finish(ParkingSession session) async {
    final now = DateTime.now();
    final due = session.dueAt(now);
    _refillFor(due);
    final split = _split(due);
    final finished = session.finish(
      now,
      split: split,
      cardLabel: card?.label ?? '',
    );
    if (!await _sessions.update(finished)) return null;
    await _charge(split, WalletEntryKind.parking, session.lotName, session.id);
    return finished;
  }

  Future<bool> book(Booking booking) async {
    _refillFor(booking.paidCents);
    final split = _split(booking.paidCents);
    if (!await _bookings.add(booking)) return false;
    await _charge(split, WalletEntryKind.booking, booking.lotName, booking.id);
    return true;
  }

  /// Cancels [booking]. Refunds go to the wallet, whatever paid for it.
  Future<int?> cancel(Booking booking) async {
    final now = DateTime.now();
    final refund = refundCents(
      paidCents: booking.paidCents,
      start: booking.start,
      now: now,
    );
    final closed = booking.close(
      BookingStatus.cancelled,
      refundedCents: refund,
    );
    if (!await _bookings.update(closed)) return null;
    if (refund > 0) {
      await _wallet.add(
        WalletEntry(
          id: newId(),
          kind: WalletEntryKind.refund,
          amountCents: refund,
          at: now,
          detail: booking.lotName,
          referenceId: booking.id,
        ),
      );
    }
    return refund;
  }

  Future<bool> checkIn(Booking booking, ParkingLot lot) async {
    if (!await _bookings.update(booking.close(BookingStatus.used))) {
      return false;
    }
    return _sessions.add(
      ParkingSession(
        id: newId(),
        lotId: lot.id,
        lotName: lot.name,
        bay: booking.bay,
        plate: booking.plate,
        hourlyCents: lot.hourlyCents,
        dailyCapCents: lot.dailyCapCents,
        start: DateTime.now(),
        plannedEnd: booking.end,
        prepaidCents: booking.paidCents,
      ),
    );
  }

  Future<bool> buyPass(ParkingLot lot, Vehicle vehicle) async {
    final now = DateTime.now();
    // A renewal starts when the current pass ends.
    final current = _passes.items
        .where((p) => p.lotId == lot.id && p.plate == vehicle.plate)
        .where((p) => p.until.isAfter(now))
        .fold<DateTime>(now, (end, p) => p.until.isAfter(end) ? p.until : end);
    final pass = ParkingPass(
      id: newId(),
      lotId: lot.id,
      lotName: lot.name,
      plate: vehicle.plate,
      from: current,
      until: addMonth(current),
      priceCents: lot.monthlyPassCents,
    );
    _refillFor(pass.priceCents);
    final split = _split(pass.priceCents);
    if (!await _passes.add(pass)) return false;
    await _charge(split, WalletEntryKind.pass, lot.name, pass.id);
    return true;
  }

  Future<bool> topUp(int cents) => _wallet.add(
    WalletEntry(
      id: newId(),
      kind: WalletEntryKind.topUp,
      amountCents: cents,
      at: DateTime.now(),
      detail: card!.label,
    ),
  );

  PaymentSplit _split(int cents) => splitPayment(
    cents,
    balanceCents: balance,
    walletFirst: _prefs.walletFirst,
  );

  void _refillFor(int cents) {
    if (!_prefs.autoTopUp || !_prefs.walletFirst || card == null) return;
    final missing = cents - balance;
    if (missing > 0) topUp((missing / topUpCents).ceil() * topUpCents);
  }

  Future<void> _charge(
    PaymentSplit split,
    WalletEntryKind kind,
    String detail,
    String referenceId,
  ) async {
    if (split.walletCents == 0) return;
    await _wallet.add(
      WalletEntry(
        id: newId(),
        kind: kind,
        amountCents: -split.walletCents,
        at: DateTime.now(),
        detail: detail,
        referenceId: referenceId,
      ),
    );
  }
}
