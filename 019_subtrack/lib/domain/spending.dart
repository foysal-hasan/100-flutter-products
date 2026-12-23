import 'package:subtrack/core/core.dart';

import 'money.dart';
import 'subscription.dart';

/// Average monthly cost of everything active, before sharing.
double monthlyTotal(List<Subscription> subscriptions) => roundCents(
  subscriptions
      .where((s) => s.isActive)
      .fold<double>(0, (sum, s) => sum + s.monthlyCost),
);

/// Average monthly cost after others paid their part.
double ownMonthlyTotal(List<Subscription> subscriptions) => roundCents(
  subscriptions
      .where((s) => s.isActive)
      .fold<double>(0, (sum, s) => sum + s.ownMonthlyCost),
);

Map<SubscriptionCategory, double> categorySplit(
  List<Subscription> subscriptions,
) => {
  for (final category in SubscriptionCategory.values)
    category: monthlyTotal(
      subscriptions.where((s) => s.category == category).toList(),
    ),
};

typedef Charge = ({DateTime date, Subscription subscription, double amount});

/// Every charge between two days, oldest first.
List<Charge> chargesBetween(
  List<Subscription> subscriptions,
  DateTime from,
  DateTime to,
) => [
  for (final s in subscriptions)
    for (final date in s.chargesBetween(from, to))
      (date: date, subscription: s, amount: s.priceOn(date)),
]..sort((a, b) => a.date.compareTo(b.date));

List<Charge> chargesIn(List<Subscription> subscriptions, DateTime month) =>
    chargesBetween(
      subscriptions,
      monthOf(month),
      DateTime(month.year, month.month + 1, 0),
    );

/// Money taken per month for [count] months starting [offset] months from now.
List<(DateTime, double)> monthlyCharges(
  List<Subscription> subscriptions,
  DateTime now, {
  int offset = 0,
  int count = 12,
}) => [
  for (var i = 0; i < count; i++)
    (
      addMonths(now, offset + i),
      sumMoney(
        chargesIn(
          subscriptions,
          addMonths(now, offset + i),
        ).map((c) => c.amount),
      ),
    ),
];

/// Extra cost per year caused by price changes in the last twelve months.
List<({Subscription subscription, double before, double after})> priceRises(
  List<Subscription> subscriptions,
  DateTime now,
) {
  final yearAgo = DateTime(now.year - 1, now.month, now.day);
  return [
    for (final s in subscriptions)
      if (s.isActive && s.priceOn(now) > s.priceOn(yearAgo))
        (subscription: s, before: s.priceOn(yearAgo), after: s.priceOn(now)),
  ];
}

String subscriptionsToCsv(List<Subscription> subscriptions, DateTime now) {
  String cell(String v) =>
      v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  return [
    'Name,Category,Status,Price,Cycle,Next charge,Per year,Paid so far',
    for (final s in subscriptions)
      [
        cell(s.name),
        s.category.label,
        s.state.label,
        s.priceOn(now).toStringAsFixed(2),
        s.cycle.label,
        switch (s.nextCharge(now)) {
          final next? => Fmt.pattern('yyyy-MM-dd', next),
          null => '',
        },
        s.yearlyCost.toStringAsFixed(2),
        s.paidUntil(now).toStringAsFixed(2),
      ].join(','),
  ].join('\n');
}

enum SubscriptionSort {
  next('Next charge'),
  cost('Most expensive'),
  name('Name'),
  paid('Paid so far');

  const SubscriptionSort(this.label);

  final String label;
}

/// Filters by text, status and category, then sorts.
List<Subscription> findSubscriptions(
  List<Subscription> subscriptions,
  DateTime now, {
  String query = '',
  SubscriptionStatus? status,
  SubscriptionCategory? category,
  SubscriptionSort sort = SubscriptionSort.next,
}) {
  final needle = query.trim().toLowerCase();
  final far = DateTime(9999);
  return subscriptions
      .where(
        (s) =>
            s.name.toLowerCase().contains(needle) &&
            (status == null || s.state == status) &&
            (category == null || s.category == category),
      )
      .toList()
    ..sort(
      (a, b) => switch (sort) {
        SubscriptionSort.next => (a.nextCharge(now) ?? far).compareTo(
          b.nextCharge(now) ?? far,
        ),
        SubscriptionSort.cost => b.yearlyCost.compareTo(a.yearlyCost),
        SubscriptionSort.name => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
        SubscriptionSort.paid => b.paidUntil(now).compareTo(a.paidUntil(now)),
      },
    );
}
