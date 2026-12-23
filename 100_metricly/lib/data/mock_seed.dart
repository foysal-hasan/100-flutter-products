import 'dart:math' as math;

import 'package:metricly/core/core.dart';

import '../domain/access.dart';
import '../domain/library.dart';
import '../domain/metric.dart';
import '../domain/period.dart';
import 'mappers.dart';
import '../domain/alert.dart';
import 'seed_shop.dart';

/// Days with something to discover: the payment outage and the gift guide
/// campaign, counted back from the last full day.
const _outageDay = 11;

const _campaignFrom = 24;

const _campaignTo = 20;

DateTime _back(int days) => addDays(DateTime.now(), -1 - days);

/// Thirteen months of results ending yesterday.
List<DailyStat> _stats() {
  final random = math.Random(42);
  const size = {
    Channel.organic: 1180,
    Channel.paid: 760,
    Channel.referral: 340,
    Channel.email: 290,
  };
  const buying = {
    Channel.organic: 0.031,
    Channel.paid: 0.024,
    Channel.referral: 0.034,
    Channel.email: 0.052,
  };
  const weekday = [1.02, 0.97, 0.96, 1.0, 1.05, 1.16, 1.12];
  return [
    for (var i = 0; i < 400; i++)
      for (final channel in Channel.values)
        for (final device in Device.values)
          () {
            final date = _back(i);
            final mobile = device == Device.mobile;
            double noise(double by) => 1 - by + random.nextDouble() * by * 2;
            final campaign =
                channel == Channel.paid &&
                i <= _campaignFrom &&
                i >= _campaignTo;
            final growth =
                1 -
                i *
                    switch (channel) {
                      Channel.organic => 0.0011,
                      Channel.paid => 0.0004,
                      Channel.referral => 0.0002,
                      Channel.email => 0.0015,
                    };
            final visitors =
                (size[channel]! *
                        (mobile ? 0.64 : 0.36) *
                        growth *
                        weekday[date.weekday - 1] *
                        noise(0.05) *
                        (campaign ? 1.75 : 1))
                    .round();
            final outage = i == _outageDay ? 0.42 : 1.0;
            final orders =
                (visitors *
                        buying[channel]! *
                        (mobile ? 0.86 : 1.28) *
                        noise(0.07) *
                        outage)
                    .round();
            final checkouts = (orders / outage * (mobile ? 1.62 : 1.38))
                .round();
            final carts = (checkouts * 1.75 * noise(0.03)).round();
            final views = math.max(
              carts,
              (visitors * (mobile ? 0.52 : 0.61)).round(),
            );
            final revenue = (orders * (mobile ? 5650 : 7120) * noise(0.06))
                .round();
            return DailyStat(
              id: '$i-${channel.name}-${device.name}',
              date: date,
              channel: channel,
              device: device,
              visitors: visitors,
              productViews: views,
              carts: carts,
              checkouts: checkouts,
              orders: orders,
              revenue: revenue,
              refunds: (revenue * 0.034 * noise(0.5)).round(),
              adSpend: channel == Channel.paid
                  ? (visitors * 42 * noise(0.08)).round()
                  : 0,
              newCustomers: (orders * (channel == Channel.email ? 0.12 : 0.58))
                  .round(),
            );
          }(),
  ];
}

MockSeed get mockSeed => {
  'stats': _stats().map(statToJson).toList(),
  'products': seedProducts().map(productToJson).toList(),
  'cohorts': seedCohorts().map(cohortToJson).toList(),
  'reports': [
    for (final r in const [
      SavedReport(
        id: 'r1',
        name: 'Weekly revenue pulse',
        owner: 'Alex Morgan',
        note: 'Read out in the Monday meeting.',
        pinned: true,
        query: Query(days: 90, grain: Grain.week),
      ),
      SavedReport(
        id: 'r2',
        name: 'Paid ads conversion',
        owner: 'Priya Lindgren',
        note: 'Pause the campaign under 1.8%.',
        query: Query(metric: Metric.conversion, channel: Channel.paid),
      ),
      SavedReport(
        id: 'r3',
        name: 'Where visitors come from',
        owner: 'Alex Morgan',
        pinned: true,
        query: Query(
          metric: Metric.visitors,
          days: 90,
          byChannel: true,
          grain: Grain.week,
        ),
      ),
      SavedReport(
        id: 'r4',
        name: 'Mobile order value',
        owner: 'Tomas Riel',
        query: Query(metric: Metric.orderValue, device: Device.mobile),
      ),
      SavedReport(
        id: 'r5',
        name: 'New customers against last year',
        owner: 'Priya Lindgren',
        query: Query(metric: Metric.newCustomers, compare: Compare.lastYear),
      ),
    ])
      reportToJson(r),
  ],
  'annotations': [
    for (final (i, (days, text, author)) in const [
      (_outageDay, 'Card payments down from 09:00 to 16:00', 'Tomas Riel'),
      (_campaignFrom, 'Gift guide campaign started', 'Priya Lindgren'),
      (_campaignTo, 'Gift guide campaign ended', 'Priya Lindgren'),
      (47, 'New product page went live', 'Alex Morgan'),
      (83, 'Free shipping from \$60', 'Alex Morgan'),
    ].indexed)
      annotationToJson(
        Annotation(id: 'n$i', date: _back(days), text: text, author: author),
      ),
  ],
  'goals': [
    for (final g in const [
      Goal(id: 'g1', metric: Metric.revenue, target: 15800000),
      Goal(id: 'g2', metric: Metric.newCustomers, target: 1350),
      Goal(
        id: 'g3',
        metric: Metric.orders,
        target: 2350,
        span: GoalSpan.quarter,
        channel: Channel.email,
      ),
    ])
      goalToJson(g),
  ],
  'rules': [
    for (final r in const [
      AlertRule(
        id: 'a1',
        metric: Metric.conversion,
        condition: Condition.below,
        threshold: 0.022,
      ),
      AlertRule(
        id: 'a2',
        metric: Metric.revenue,
        condition: Condition.drops,
        threshold: 0.25,
      ),
      AlertRule(
        id: 'a3',
        metric: Metric.adSpend,
        condition: Condition.above,
        threshold: 48000,
      ),
      AlertRule(
        id: 'a4',
        metric: Metric.refundRate,
        condition: Condition.above,
        threshold: 0.06,
        isOn: false,
      ),
    ])
      ruleToJson(r),
  ],
  'audit': [
    for (final (i, (actor, text, hours)) in const [
      ('Priya Lindgren', 'changed the note of "Paid ads conversion"', 5),
      ('Alex Morgan', 'set the revenue goal to \$158,000', 27),
      ('Tomas Riel', 'added the note "Card payments down"', 250),
      ('Priya Lindgren', 'added an alert for ad spend', 560),
      ('Alex Morgan', 'pinned "Weekly revenue pulse"', 700),
    ].indexed)
      auditToJson(
        AuditEntry(
          id: 'e$i',
          at: DateTime.now().subtract(Duration(hours: hours, minutes: i * 9)),
          actor: actor,
          text: text,
        ),
      ),
  ],
};
