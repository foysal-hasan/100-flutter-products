import 'package:stayza/core/core.dart';

/// (id, title, city, country, type, host, nightly, guests, bedrooms, beds,
/// baths, color, policy, min nights, pets, neighbourhood, address, about)
typedef _L = (
  int,
  String,
  String,
  String,
  String,
  String,
  int,
  int,
  int,
  int, //
  int,
  int,
  String,
  int,
  bool,
  String,
  String,
  String,
);

DateTime seedDay(int offset, [int hour = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour);
}

// Tabular seed data reads better one record per line.
// dart format off
const _listings = <_L>[
  (1, 'Glass cabin above the fjord', 'Bergen', 'Norway', 'Cabin', 'Ingrid Moe', 210, 4, 2, 3, 1, 0xFF0F766E, 'moderate', 2, false, 'Ten minutes uphill from the ferry. No street lights, no traffic, plenty of stars.', 'Fjordveien 118', 'Floor-to-ceiling glass on three sides and a wood stove in the middle. Mornings start with fog rolling off the water. The path to the swimming rock is forty steps from the door.'),
  (2, 'Sunlit loft by the canal', 'Utrecht', 'Netherlands', 'Loft', 'Daan Visser', 145, 2, 1, 1, 1, 0xFFEA580C, 'flexible', 1, false, 'Quiet canal street with a bakery on the corner and the station a short walk away.', 'Oudegracht 402', 'A former sail workshop with high beams, a record player and a reading chair that has seen a lot of novels.'),
  (3, 'Whitewashed cliff house', 'Paros', 'Greece', 'Villa', 'Eleni Katri', 320, 6, 3, 4, 2, 0xFF0284C7, 'strict', 3, false, 'On the west side of the island, above a small cove that empties out by late afternoon.', 'Cliff road, last gate', 'Three bedrooms around a shaded courtyard. The pool looks straight at the sunset and the outdoor kitchen makes it hard to go out for dinner.'),
  (4, 'Courtyard riad with plunge pool', 'Fez', 'Morocco', 'Villa', 'Samir Haddou', 130, 8, 4, 6, 3, 0xFFB45309, 'moderate', 2, false, 'Inside the old medina. Cars stop at the gate, and Samir meets you there with a cart for the bags.', 'Derb Lamti 9', 'Carved cedar, cool tiles and a fountain you will hear in your sleep. Breakfast is served on the roof.'),
  (5, 'Compact studio near the market', 'Porto', 'Portugal', 'Studio', 'Rita Campos', 78, 2, 1, 1, 1, 0xFF7C3AED, 'flexible', 1, true, 'Between the market and the river. Lively until eleven, then calm.', 'Rua do Almada 61', 'Small, bright and well thought out. Everything folds, slides or hides, and the balcony fits two chairs and a bottle of port.'),
  (6, 'Forest treehouse', 'Asheville', 'United States', 'Cabin', 'Cole Bennett', 165, 3, 1, 2, 1, 0xFF15803D, 'moderate', 2, true, 'Eight private acres. The nearest neighbour is a creek.', '27 Laurel Hollow', 'Built around a living oak, six metres up. There is a rope bridge, a wood-fired tub and an owl that keeps strict hours.'),
  (7, 'Beachfront bungalow', 'Tulum', 'Mexico', 'Villa', 'Lucia Ferrer', 275, 5, 2, 3, 2, 0xFF0891B2, 'strict', 3, false, 'On the quiet southern beach road. Bikes are included.', 'Beach road km 8', 'Palm roof, polished concrete and sand up to the terrace. Bring a book and forget where you put your shoes.'),
  (8, 'Brick warehouse loft', 'Leeds', 'United Kingdom', 'Loft', 'Amelia Stone', 118, 4, 2, 2, 1, 0xFF9F1239, 'flexible', 1, true, 'Canal-side, near the independent coffee roasters and the rail bridge.', '3 Tannery Yard', 'Exposed brick, iron columns and windows taller than most people. The sofa bed is better than it has any right to be.'),
  (9, 'Lakeside A-frame', 'Bled', 'Slovenia', 'Cabin', 'Matej Kovac', 140, 4, 2, 3, 1, 0xFF1D4ED8, 'flexible', 1, true, 'On the far shore, away from the coaches. A rowing boat is tied up at the jetty.', 'Jezerska pot 14', 'Pine walls, wool blankets and a jetty of your own. The church bell across the water is the only alarm you need.'),
  (10, 'Garden studio with bikes', 'Kyoto', 'Japan', 'Studio', 'Hana Mori', 96, 2, 1, 1, 1, 0xFF4D7C0F, 'moderate', 2, false, 'A lane of wooden houses in the north of the city, close to three temples.', 'Murasakino 5-12', 'Tatami, paper screens and a moss garden the size of a car. Hana leaves a hand-drawn cycling map on the table.'),
  (11, 'Skyline penthouse', 'Toronto', 'Canada', 'Loft', 'Noah Tremblay', 390, 6, 3, 3, 2, 0xFF4338CA, 'strict', 2, false, 'Downtown, with the lake three blocks south and the streetcar at the door.', '88 Harbour Walk, 41st floor', 'Forty-one floors up with a terrace on two sides. On clear evenings you can see the mist from the falls.'),
  (12, 'Stone cottage in the vines', 'Bergerac', 'France', 'Villa', 'Elodie Marchand', 188, 5, 3, 4, 2, 0xFFA16207, 'moderate', 2, true, 'A working vineyard. The village with its Sunday market is a twenty-minute walk.', 'Chemin des Vignes', 'Thick walls, blue shutters and a long table under the walnut tree. Elodie will show you the cellar if you ask twice.'),
  (13, 'Harbour houseboat', 'Copenhagen', 'Denmark', 'Studio', 'Freja Lund', 172, 2, 1, 1, 1, 0xFFBE123C, 'flexible', 2, false, 'Moored in the old harbour. Swim from the back deck from May to September.', 'Quay 9, berth 3', 'Rocking gently since 1962. Heated floors, a tiny sauna and ducks that expect breakfast.'),
  (14, 'Red cabin on the skerries', 'Gothenburg', 'Sweden', 'Cabin', 'Ingrid Moe', 155, 5, 2, 4, 1, 0xFFB91C1C, 'moderate', 3, true, 'A car-free island forty minutes by ferry from the city.', 'Styrso 40', 'Smooth rocks, cold swims and a barbecue that faces west. The second home of the Moe family, lent out with love.'),
];
// dart format on

/// Nights taken by other guests, as day offsets from today per listing.
const _blocked = {
  1: [(9, 13), (26, 31), (44, 49)],
  2: [(2, 5), (12, 14)],
  3: [(5, 19), (33, 40)],
  4: [(1, 4), (22, 27)],
  5: [(3, 6), (15, 18)],
  6: [(4, 9), (18, 22)],
  7: [(10, 17), (50, 60)],
  8: [(6, 8)],
  9: [(8, 12), (30, 34)],
  10: [(1, 7), (20, 25)],
  11: [(14, 16), (37, 41)],
  12: [(7, 14)],
  13: [(3, 10), (28, 30)],
  14: [(12, 20)],
};

final List<Json> seedListings = [
  for (final (
        id,
        title,
        city,
        country,
        type,
        host,
        nightly,
        guests,
        bedrooms,
        beds,
        baths,
        color,
        policy,
        minNights,
        pets,
        neighbourhood,
        address,
        about,
      )
      in _listings)
    {
      'id': '$id',
      'title': title,
      'city': city,
      'country': country,
      'type': type,
      'host': host,
      'nightly': nightly,
      'cleaningFee': 20 + bedrooms * 10,
      'guests': guests,
      'bedrooms': bedrooms,
      'beds': beds,
      'baths': baths,
      'amenities': [
        'Wifi',
        if (id != 7) 'Kitchen',
        if (id % 3 != 1) 'Workspace',
        if (const {3, 4, 7, 11, 12}.contains(id)) 'Pool',
        if (id.isEven) 'Parking',
        if (type == 'Cabin') 'Fireplace',
        if (const {1, 6, 13, 14}.contains(id)) 'Sauna',
        if (const {2, 5, 8, 11}.contains(id)) 'Washer',
      ],
      'color': color,
      'about': about,
      'neighbourhood': neighbourhood,
      'address': address,
      'policy': policy,
      'minNights': minNights,
      'checkInHour': type == 'Villa' ? 16 : 15,
      'checkOutHour': type == 'Studio' ? 10 : 11,
      'petsAllowed': pets,
      'blocked': [
        for (final (from, to) in _blocked[id] ?? const <(int, int)>[])
          {
            'from': seedDay(from).toIso8601String(),
            'to': seedDay(to).toIso8601String(),
          },
      ],
    },
];
