import '../domain/property.dart';
import 'seed_home_rows.dart';

const seedAgents = [
  Agent(
    id: 'g1',
    name: 'Dana Whitlock',
    phone: '+1 555 0131',
    bio: 'Knows every family street in Ashford Hill. Answers before lunch.',
    sales: 148,
    since: 2011,
  ),
  Agent(
    id: 'g2',
    name: 'Miles Okafor',
    phone: '+1 555 0132',
    bio:
        'Waterfront and new builds. Reads the building reports so you can ask.',
    sales: 96,
    since: 2015,
  ),
  Agent(
    id: 'g3',
    name: 'Petra Lund',
    phone: '+1 555 0133',
    bio: 'Old brick, first homes and honest advice about damp.',
    sales: 121,
    since: 2013,
  ),
];

/// `price before the reduction, days since the reduction`, by row.
const _reductions = {
  0: (899000, 4),
  3: (529000, 11),
  8: (489000, 26),
  15: (485000, 9),
  16: (1390000, 2),
};

const _statuses = {4: ListingStatus.underOffer, 19: ListingStatus.sold};

List<Property> seedHomes() {
  final now = DateTime.now();
  return [
    for (final (i, r) in homeRows.indexed)
      () {
        final listed = now.subtract(Duration(days: r.$10, hours: i % 7));
        final reduction = _reductions[i];
        final agent = seedAgents[r.$9 - 1].name;
        final home = Property(
          id: 'p${i + 1}',
          title: r.$1,
          area: areas[r.$2],
          type: r.$3,
          beds: r.$5,
          baths: r.$6,
          sqft: r.$7,
          year: r.$8,
          agentId: 'g${r.$9}',
          x: r.$11,
          y: r.$12,
          monthlyFee: r.$13,
          features: [for (final f in r.$14) features[f]],
          description: r.$15,
          views: 40 + r.$10 * (11 + i % 5),
          prices: [PricePoint(listed, reduction?.$1 ?? r.$4)],
        ).logged(listed, agent, 'published the listing');
        final priced = reduction == null
            ? home
            : home.reprice(
                r.$4,
                agent,
                now.subtract(Duration(days: reduction.$2)),
              );
        return priced.changeStatus(
          _statuses[i] ?? ListingStatus.active,
          agent,
          now.subtract(const Duration(days: 5)),
        );
      }(),
    Property(
      id: 'p21',
      title: '3 Signal Cottage',
      area: areas[3],
      type: PropertyType.house,
      beds: 2,
      baths: 1,
      sqft: 1080,
      year: 1936,
      agentId: 'g3',
      x: .40,
      y: .86,
      features: const ['Garden', 'Fireplace'],
      description: 'Former signal keeper cottage. Photos booked for Friday.',
      status: ListingStatus.draft,
      prices: [PricePoint(now.subtract(const Duration(days: 1)), 419000)],
      events: [
        ListingEvent(
          now.subtract(const Duration(days: 1)),
          'Petra Lund',
          'created a draft',
        ),
      ],
    ),
  ];
}
