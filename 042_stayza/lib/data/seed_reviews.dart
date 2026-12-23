import 'package:stayza/core/core.dart';

import 'seed_listings.dart';

// Tabular seed data reads better one record per line.
// dart format off
/// (listing, author, stars, days ago, text, host reply)
const _reviews = <(int, String, int, int, String, String)>[
  (1, 'Maya Lindqvist', 5, 12, 'We woke up inside a cloud. The stove heats the whole place in twenty minutes.', ''),
  (1, 'Oscar Pratt', 5, 31, 'Worth every step of the hill. Bring real shoes, not city shoes.', 'Glad the hill was worth it, Oscar!'),
  (1, 'Yuki Tanabe', 5, 58, 'The swimming rock at sunrise is the best thing I did all year.', ''),
  (1, 'Ben Achterberg', 4, 90, 'Stunning. Phone signal is weak, which turned out to be a feature.', ''),
  (1, 'Carla Nunez', 5, 141, 'Ingrid left cinnamon buns. We nearly moved in.', ''),
  (2, 'Theo Marsh', 5, 9, 'Record player, canal, morning light. Exactly like the pictures.', ''),
  (2, 'Aisha Rahman', 4, 40, 'Lovely loft. The stairs are steep, as they are everywhere here.', 'True! We added a second rail since your visit.'),
  (2, 'Paulo Reis', 5, 75, 'Perfect for two. Bakery on the corner opens at seven.', ''),
  (3, 'Greta Holm', 5, 22, 'The sunset from the pool ruined all other sunsets for us.', ''),
  (3, 'Marcus Bell', 5, 49, 'Six adults and nobody ever felt crowded. The kitchen has everything.', ''),
  (3, 'Leila Farhadi', 5, 80, 'Eleni answers in minutes and knows every fisherman by name.', ''),
  (3, 'Tom Iversen', 4, 133, 'Superb house. The last bit of road is rough on a small rental car.', ''),
  (4, 'Nadia Klein', 5, 18, 'Breakfast on the roof with the whole medina waking up below.', ''),
  (4, 'Jonas Weber', 4, 64, 'Beautiful tilework. It can be cool at night in winter, so ask for the extra heater.', 'Thank you Jonas, heaters are now in every room.'),
  (4, 'Sofia Greco', 5, 102, 'Samir walked us through the medina twice. We would still be lost.', ''),
  (5, 'Kim Sorensen', 5, 7, 'Tiny and brilliant. We cooked every night with market fish.', ''),
  (5, 'Andre Costa', 4, 28, 'Great spot. Friday nights are loud until eleven.', ''),
  (5, 'Helen Zhou', 5, 61, 'The folding table deserves a design prize.', ''),
  (5, 'Patrick Doyle', 3, 118, 'Clean and central but too small for our luggage.', 'Sorry about that. We now list the storage size in the description.'),
  (6, 'Ruby Castellano', 5, 15, 'The owl is real and he is punctual.', ''),
  (6, 'Dev Malhotra', 5, 37, 'Our daughter asks every week when we go back to the tree.', ''),
  (6, 'Anna Kowalski', 5, 70, 'Wood-fired tub under the stars. No notes.', ''),
  (6, 'Luke Harmon', 5, 124, 'Cole thought of everything, down to the marshmallow sticks.', ''),
  (7, 'Isabel Torres', 5, 20, 'You hear waves from the bed. That is the review.', ''),
  (7, 'Erik Dahl', 4, 55, 'Dreamy place. There is no kitchen, so plan for eating out.', ''),
  (7, 'Chloe Martin', 5, 96, 'The bikes made it. Ten minutes to the best tacos of our lives.', ''),
  (8, 'Sam Okafor', 4, 11, 'Huge windows, great coffee downstairs. Trains pass now and then.', ''),
  (8, 'Jess Whitlock', 5, 43, 'The sofa bed claim is accurate.', ''),
  (8, 'Milan Novak', 4, 88, 'Solid base for a work trip. Fast wifi and a proper desk.', ''),
  (9, 'Clara Schmidt', 5, 6, 'Rowed to the island before breakfast and had it to ourselves.', ''),
  (9, 'Hugo Lefevre', 5, 33, 'The blankets, the jetty, the bell. Matej, thank you.', 'Come back in autumn, the colours are something.'),
  (9, 'Zoe Adler', 5, 67, 'Dog-friendly in practice, not only on paper.', ''),
  (9, 'Ivan Petrov', 4, 109, 'Wonderful cabin. The ladder to the loft bed is steep for kids.', ''),
  (10, 'Nora Jensen', 5, 14, 'The hand-drawn map is better than any app.', ''),
  (10, 'William Tate', 5, 52, 'We sat by the moss garden for an hour and said nothing. Bliss.', ''),
  (10, 'Priti Shah', 5, 91, 'Spotless, calm and close to everything by bike.', ''),
  (11, 'Daniel Fox', 5, 24, 'The terrace view stopped a very loud group of friends mid-sentence.', ''),
  (11, 'Amara Diallo', 4, 63, 'Fantastic apartment. The lift gets busy at eight in the morning.', ''),
  (12, 'Emil Hansen', 5, 19, 'Long dinners under the walnut tree. The kids found a hedgehog.', ''),
  (12, 'Beatrice Lowe', 5, 47, 'We asked twice. The cellar is incredible.', 'It is always open for people who ask twice.'),
  (12, 'Ravi Menon', 5, 85, 'The walls keep the house cool even in July.', ''),
  (12, 'Julia Brandt', 5, 130, 'Perfect base for the Dordogne. We cycled every day.', ''),
  (13, 'Stella Nyberg', 5, 10, 'Sauna, jump, coffee, repeat.', ''),
  (13, 'Gabe Collins', 4, 36, 'Gently rocks at night. I slept well, my partner needed one evening.', ''),
  (13, 'Lina Aziz', 5, 72, 'Ducks at breakfast. Freja leaves a jar of oats for them.', ''),
  (14, 'Viktor Lind', 5, 26, 'Warm rocks, cold sea and not one car.', ''),
  (14, 'Megan Price', 5, 77, 'Ferry in, phones off. The barbecue spot is unbeatable.', ''),
  (14, 'Tariq Aziz', 4, 120, 'Beautiful island. Do your shopping before the ferry.', ''),
];
// dart format on

final List<Json> seedReviews = [
  for (final (i, (listing, author, stars, ago, text, reply))
      in _reviews.indexed)
    {
      'id': 'r$i',
      'listingId': '$listing',
      'author': author,
      'rating': stars,
      'text': text,
      'date': seedDay(-ago, 12).toIso8601String(),
      'bookingId': null,
      'reply': reply,
    },
  {
    'id': 'mine-1',
    'listingId': '8',
    'author': DemoAccount.name,
    'rating': 4,
    'text': 'Great light and an easy check-in. I would stay again for work.',
    'date': seedDay(-108, 12).toIso8601String(),
    'bookingId': 'b4',
    'reply': '',
  },
];
