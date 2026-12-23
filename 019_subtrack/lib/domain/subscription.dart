import 'dart:math' as math;

import 'package:subtrack/core/core.dart';

import 'billing.dart';
import 'money.dart';

export 'billing.dart';

class Subscription extends Entity {
  const Subscription({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.cycle,
    required this.firstBilled,
    this.status = SubscriptionStatus.active,
    this.priceChanges = const [],
    this.history = const [],
    this.hasTrial = false,
    this.noticeDays = 0,
    this.yearlyPrice,
    this.cardId,
    this.sharedWith = const [],
    this.note = '',
    this.replacedBy,
  });

  @override
  final String id;
  final String name;
  final SubscriptionCategory category;

  /// Price when the subscription began. See [priceOn] for later prices.
  final double price;
  final BillingCycle cycle;

  /// First charge. During a free trial this lies in the future.
  final DateTime firstBilled;

  /// Last status chosen by the user. See [statusOn] for a given day.
  final SubscriptionStatus status;
  final List<PriceChange> priceChanges;
  final List<StatusChange> history;
  final bool hasTrial;

  /// Days before a renewal by which the provider wants to be told.
  final int noticeDays;

  /// Price of the provider's yearly plan, when there is one.
  final double? yearlyPrice;
  final String? cardId;

  /// Ids of people who share the cost in equal parts.
  final List<String> sharedWith;
  final String note;

  /// Set when the user moved to another plan of the same service.
  final String? replacedBy;

  /// [status], except that a pause ends by itself on its last day.
  SubscriptionStatus get state {
    final end = resumesOn;
    return end != null && !DateTime.now().dateOnly.isBefore(end.dateOnly)
        ? SubscriptionStatus.active
        : status;
  }

  bool get isActive => state == SubscriptionStatus.active;

  double priceOn(DateTime date) {
    var current = price;
    for (final change in [
      ...priceChanges,
    ]..sort((a, b) => a.from.compareTo(b.from))) {
      if (!change.from.dateOnly.isAfter(date.dateOnly)) current = change.price;
    }
    return current;
  }

  double get currentPrice => priceOn(DateTime.now());

  double get monthlyCost => currentPrice * cycle.chargesPerYear / 12;

  double get yearlyCost => roundCents(currentPrice * cycle.chargesPerYear);

  /// One person's part of a charge of [amount], in whole cents.
  double shareOf(double amount) =>
      (amount / (sharedWith.length + 1) * 100).floorToDouble() / 100;

  /// What remains for the user after everyone else paid their part.
  double ownPart(double amount) =>
      roundCents(amount - shareOf(amount) * sharedWith.length);

  double get ownMonthlyCost =>
      ownPart(currentPrice) * cycle.chargesPerYear / 12;

  bool inTrial(DateTime now) =>
      hasTrial && isActive && now.dateOnly.isBefore(firstBilled.dateOnly);

  DateTime _charge(int index) {
    final first = firstBilled;
    if (cycle.months == 0) {
      return DateTime(first.year, first.month, first.day + index * 7);
    }
    final month = addMonths(first, index * cycle.months);
    return DateTime(
      month.year,
      month.month,
      math.min(first.day, daysInMonth(month)),
    );
  }

  /// Scheduled dates from [from] through [to], ignoring pauses.
  List<DateTime> scheduleBetween(DateTime from, DateTime to) {
    final dates = <DateTime>[];
    // Start close to the range instead of walking the whole history.
    final gap = daysBetween(firstBilled, from);
    final step = cycle.months == 0 ? 7 : cycle.months * 31;
    for (var i = math.max(0, gap ~/ step); ; i++) {
      final date = _charge(i);
      if (date.isAfter(to.dateOnly)) return dates;
      if (!date.isBefore(from.dateOnly)) dates.add(date);
    }
  }

  SubscriptionStatus statusOn(DateTime date) {
    final day = date.dateOnly;
    var current = history.isEmpty ? status : SubscriptionStatus.active;
    for (final change in [...history]..sort((a, b) => a.on.compareTo(b.on))) {
      if (change.on.dateOnly.isAfter(day)) break;
      final until = change.until?.dateOnly;
      current = switch (change.status) {
        SubscriptionStatus.paused when until != null && !day.isBefore(until) =>
          SubscriptionStatus.active,
        SubscriptionStatus.cancelled
            when until != null && day.isBefore(until) =>
          current,
        _ => change.status,
      };
    }
    return current;
  }

  /// Real charges between two days, both included.
  List<DateTime> chargesBetween(DateTime from, DateTime to) => scheduleBetween(
    from,
    to,
  ).where((d) => statusOn(d) == SubscriptionStatus.active).toList();

  /// First scheduled renewal inside the month of [month], if any.
  DateTime? renewalIn(DateTime month) => scheduleBetween(
    DateTime(month.year, month.month),
    DateTime(month.year, month.month + 1, 0),
  ).firstOrNull;

  /// First scheduled renewal on or after the day of [from].
  DateTime nextRenewal(DateTime from) => scheduleBetween(
    from,
    firstBilled.isAfter(from)
        ? firstBilled
        : DateTime(from.year + 1, from.month + 1, from.day),
  ).first;

  /// Next day money is taken; null when nothing more is billed.
  DateTime? nextCharge(DateTime from) => chargesBetween(
    from,
    DateTime(from.year + 2, from.month, from.day),
  ).firstOrNull;

  /// Everything paid until and including [now].
  double paidUntil(DateTime now) =>
      sumMoney(chargesBetween(firstBilled, now).map(priceOn));

  /// Last day to cancel before the next charge.
  DateTime? cancelBy(DateTime now) {
    final next = nextCharge(now);
    return next == null
        ? null
        : DateTime(next.year, next.month, next.day - math.max(1, noticeDays));
  }

  /// When access ends if the user cancels on [now], and whether the next charge
  /// still happens because the notice period has begun.
  ({DateTime ends, bool billedAgain}) cancellation(DateTime now) {
    final next = nextRenewal(now);
    final late = noticeDays > 0 && daysBetween(now, next) < noticeDays;
    if (!late) return (ends: next, billedAgain: false);
    final after = nextRenewal(DateTime(next.year, next.month, next.day + 1));
    return (ends: after, billedAgain: true);
  }

  DateTime? get endsOn =>
      status == SubscriptionStatus.cancelled ? history.lastOrNull?.until : null;

  DateTime? get resumesOn =>
      status == SubscriptionStatus.paused ? history.lastOrNull?.until : null;

  /// Charges avoided since a cancellation took effect.
  double savedSince(DateTime now) {
    final end = endsOn;
    if (end == null || replacedBy != null) return 0;
    return sumMoney(scheduleBetween(end, now).map(priceOn));
  }

  /// Yearly amount saved by the provider's yearly plan; null when not cheaper.
  double? get yearlyPlanSaving {
    final offer = yearlyPrice;
    if (offer == null || cycle == BillingCycle.yearly) return null;
    final saving = roundCents(yearlyCost - offer);
    return saving > 0 ? saving : null;
  }

  Subscription pause(DateTime on, {DateTime? until}) =>
      _changed(StatusChange(on, SubscriptionStatus.paused, until: until));

  Subscription resume(DateTime on) =>
      _changed(StatusChange(on, SubscriptionStatus.active));

  Subscription cancel(DateTime on, {String? replacedBy}) => _changed(
    StatusChange(
      on,
      SubscriptionStatus.cancelled,
      until: cancellation(on).ends,
    ),
    replacedBy: replacedBy,
  );

  Subscription _changed(StatusChange change, {String? replacedBy}) => copyWith(
    status: change.status,
    history: [...history, change],
    replacedBy: replacedBy,
  );

  Subscription withPrice(PriceChange change) => copyWith(
    priceChanges: [
      ...priceChanges.where((c) => !c.from.isSameDay(change.from)),
      change,
    ],
  );

  Subscription copyWith({
    SubscriptionStatus? status,
    List<StatusChange>? history,
    List<PriceChange>? priceChanges,
    List<String>? sharedWith,
    String? replacedBy,
  }) => Subscription(
    id: id,
    name: name,
    category: category,
    price: price,
    cycle: cycle,
    firstBilled: firstBilled,
    status: status ?? this.status,
    priceChanges: priceChanges ?? this.priceChanges,
    history: history ?? this.history,
    hasTrial: hasTrial,
    noticeDays: noticeDays,
    yearlyPrice: yearlyPrice,
    cardId: cardId,
    sharedWith: sharedWith ?? this.sharedWith,
    note: note,
    replacedBy: replacedBy ?? this.replacedBy,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    price,
    cycle,
    firstBilled,
    status,
    priceChanges,
    history,
    hasTrial,
    noticeDays,
    yearlyPrice,
    cardId,
    sharedWith,
    note,
    replacedBy,
  ];
}
