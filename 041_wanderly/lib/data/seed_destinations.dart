import 'package:wanderly/core/core.dart';

typedef _P = (String, String, int, int, String);

// Tabular seed data reads better one record per line.
// dart format off
final List<Json> seedDestinations = [
  _place('Kyoto', 'Japan', 'City', 180, 0xFF0D9488, 'JPY', 'Japanese', [3, 4, 10, 11], true, 'Temple gardens, tea houses and lantern-lit lanes.', 'Carry cash: many small temples and tea houses do not take cards.', [ ( 'Moss Garden Walk', 'sight', 90, 12, 'Quiet paths between moss and maple.', ), ( 'Lantern Lane Kitchen', 'food', 75, 34, 'Seasonal small plates by the canal.', ), ( 'Bamboo Hill Path', 'sight', 60, 0, 'Best before eight, when it is empty.', ), ('Indigo Dye Studio', 'shopping', 120, 48, 'Dye a scarf to take home.'), ( 'Riverside Tea House', 'food', 45, 14, 'Matcha with a view of the herons.', ), ]),
  _place('Lisbon', 'Portugal', 'City', 130, 0xFFEA580C, 'EUR', 'Portuguese', [4, 5, 6, 9, 10], false, 'Tiled hillsides, trams and Atlantic sunsets.', 'Hills are steep. Ride the tram up and walk down.', [ ('Miradouro at Sunset', 'sight', 60, 0, 'The whole river turns copper.'), ( 'Tile Workshop', 'shopping', 90, 38, 'Paint and glaze your own azulejo.', ), ( 'Harbour Grill', 'food', 90, 27, 'Sardines, salad and cold vinho verde.', ), ('Old Tram Loop', 'transport', 50, 4, 'Sit on the left for the views.'), ]),
  _place('Imlil', 'Morocco', 'Mountain', 70, 0xFF9333EA, 'MAD', 'Tamazight', [4, 5, 9, 10], true, 'Trailhead village below the High Atlas peaks.', 'Hire a licensed guide for anything above the refuge.', [ ('Waterfall Trail', 'sight', 180, 8, 'Easy half-day walk with mint tea.'), ('Village Tagine Lunch', 'food', 75, 9, 'Slow-cooked over olive wood.'), ( 'Pass Lookout', 'sight', 240, 25, 'A steep climb, then the whole valley.', ), ('Weavers Cooperative', 'shopping', 60, 30, 'Rugs sold by the makers.'), ]),
  _place('Reykjavik', 'Iceland', 'Nature', 240, 0xFF2563EB, 'ISK', 'Icelandic', [2, 3, 9, 10], false, 'Geothermal pools and winter auroras.', 'Book the lagoon a week ahead; evening slots go first.', [ ( 'Aurora Night Drive', 'sight', 240, 95, 'Free rebooking when clouds win.', ), ('Harbour Fish Soup', 'food', 60, 24, 'Refills are included.'), ( 'Steam Valley Hike', 'sight', 300, 0, 'Ends at a warm river. Bring a towel.', ), ('Black Sand Coast', 'sight', 180, 0, 'Keep well back from the waves.'), ]),
  _place('Palawan', 'Philippines', 'Beach', 85, 0xFF0891B2, 'PHP', 'Filipino', [1, 2, 3, 4, 12], true, 'Limestone lagoons best reached by outrigger.', 'Boats leave at nine. Private boats can start at seven.', [ ( 'Lagoon Island Hop', 'sight', 420, 32, 'Four lagoons and a beach lunch.', ), ('Reef Snorkel', 'sight', 150, 18, 'Turtles most mornings.'), ('Beach Barbecue', 'food', 90, 11, 'Pick your fish off the ice.'), ('Mangrove Kayak', 'sight', 120, 15, 'Go at high tide.'), ]),
  _place('Cartagena', 'Colombia', 'Beach', 95, 0xFFDB2777, 'USD', 'Spanish', [1, 2, 3, 12], false, 'Walled old town with Caribbean colour.', 'Midday is hot. Save the walls for sunset.', [ ('City Wall Walk', 'sight', 75, 0, 'Two kilometres of breeze.'), ('Ceviche Counter', 'food', 60, 16, 'Twelve stools and no menu.'), ('Salsa Basics', 'sight', 90, 20, 'No partner needed.'), ('Mochila Market', 'shopping', 60, 35, 'Hand-woven bags.'), ]),
  _place('Queenstown', 'New Zealand', 'Mountain', 170, 0xFF4F46E5, 'NZD', 'English', [1, 2, 7, 8, 12], false, 'Lakeside base for hikes and ski runs.', 'Weather turns fast. Pack a shell even in January.', [ ( 'Gondola and Ridge Walk', 'sight', 180, 38, 'Skip the queue after four.', ), ( 'Lake Cruise', 'transport', 150, 52, 'Steam-powered, with an open deck.', ), ('Pie Shop', 'food', 30, 9, 'Venison and thyme sells out by one.'), ('Canyon Swing', 'sight', 120, 140, 'Not for the faint of heart.'), ]),
  _place('Hanoi', 'Vietnam', 'City', 55, 0xFFCA8A04, 'VND', 'Vietnamese', [3, 4, 10, 11], false, 'Street kitchens, lakes and old quarter guilds.', 'Cross the road slowly and steadily. Never step back.', [ ('Old Quarter Food Walk', 'food', 180, 22, 'Seven stops. Come hungry.'), ('Lake at Dawn', 'sight', 60, 0, 'Join the tai chi if you like.'), ('Egg Coffee Bar', 'food', 40, 3, 'Up three flights of stairs.'), ('Lacquer Studio', 'shopping', 75, 26, 'Bowls, trays and lessons.'), ]),
  _place('Tromso', 'Norway', 'Nature', 230, 0xFF0F766E, 'NOK', 'Norwegian', [1, 2, 3, 6, 11], false, 'Fjords, whales and the midnight sun.', 'In winter, plan indoor time around noon: light is short.', [ ( 'Silent Whale Safari', 'sight', 300, 145, 'Electric boat, no engine noise.', ), ('Fjord Sauna', 'sight', 90, 32, 'Then the ladder. Then the sea.'), ('Cable Car', 'transport', 60, 28, 'Lights of the island below.'), ('Arctic Tasting Menu', 'food', 120, 88, 'King crab and cloudberries.'), ]),
  _place('Zanzibar', 'Tanzania', 'Beach', 110, 0xFF059669, 'USD', 'Swahili', [1, 2, 6, 7, 8, 9], false, 'Spice farms and wide tidal beaches.', 'Check the tide table before planning a swim.', [ ('Spice Farm Tour', 'sight', 150, 20, 'Smell it, taste it, guess it.'), ('Dhow Sunset Sail', 'sight', 120, 35, 'Wind permitting.'), ('Night Food Market', 'food', 75, 8, 'Try the sugar cane juice.'), ]),
  _place('Valletta', 'Malta', 'City', 120, 0xFFB45309, 'EUR', 'Maltese', [4, 5, 6, 9, 10], false, 'Honey-stone bastions above a deep blue harbour.', 'The ferry across the harbour beats the bus every time.', [ ('Bastion Gardens', 'sight', 45, 0, 'The noon cannon is loud.'), ('Harbour Ferry', 'transport', 20, 3, 'Best two euros you will spend.'), ('Pastizzi Stop', 'food', 20, 2, 'Eat them hot, over a napkin.'), ]),
  _place('Lofoten', 'Norway', 'Mountain', 210, 0xFF1D4ED8, 'NOK', 'Norwegian', [2, 3, 6, 7], true, 'Red cabins under granite walls and cold surf.', 'Fuel up in Leknes. Stations are rare past it.', [ ('Ridge Sunrise', 'sight', 210, 0, 'Fifteen hundred stone steps.'), ('Arctic Surf Lesson', 'sight', 150, 110, 'Thick wetsuits included.'), ('Cod Shack', 'food', 60, 26, 'Whatever came in this morning.'), ]),
];

Json _place(
  String name,
  String country,
  String style,
  int cost,
  int color,
  String currency,
  String language,
  List<int> months,
  bool saved,
  String about,
  String tip,
  List<_P> places,
) => {
  'id': name.toLowerCase(),
  'name': name,
  'country': country,
  'style': style,
  'about': about,
  'dailyCost': cost,
  'color': color,
  'bestMonths': months,
  'currency': currency,
  'language': language,
  'tip': tip,
  'saved': saved,
  'places': [
    for (final (title, kind, duration, price, note) in places)
      {
        'name': title,
        'kind': kind,
        'about': note,
        'duration': duration,
        'cost': price,
      },
  ],
};
