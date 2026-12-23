/// `title, category, author, description, questions`. Question lines use the
/// format of the question bank.
const quizContent = <(String, String, String, String, String)>[
  (
    'Office coffee break',
    'science',
    'Alex Morgan',
    'Five sips of knowledge for the Friday stand-up.',
    '''
easy|Which plant part are coffee beans?|Seeds|Leaves|Roots|Flowers|They are the seeds of the coffee cherry.
medium|Which drink is espresso topped with hot water?|Americano|Latte|Macchiato|Cortado|A latte and a cortado contain milk.
medium|Which substance makes coffee stimulating?|Caffeine|Nicotine|Menthol|Capsaicin|Caffeine blocks receptors that make us feel sleepy.
hard|Which country produces the most coffee?|Brazil|Colombia|Vietnam|Ethiopia|Brazil has been the largest producer for well over a century.
easy|What is decaf coffee missing?|Most of its caffeine|All of its flavour|Water|Oil|Decaf still contains a small amount of caffeine.''',
  ),
  (
    'Map nerds only',
    'geography',
    'Alex Morgan',
    'Borders, capitals and one trick question.',
    '''
medium|Which country borders both the Atlantic and the Mediterranean?|Morocco|Portugal|Italy|Tunisia|Morocco has coasts on both, on either side of the Strait of Gibraltar.
hard|What is the capital of Slovenia?|Ljubljana|Bratislava|Zagreb|Sarajevo|Bratislava is the capital of Slovakia.
medium|Which continent has no countries?|Antarctica|Oceania|Africa|Asia|It is governed by an international treaty.
hard|Which country has the most time zones, counting territories?|France|Russia|United States|China|Its overseas territories bring France to twelve.''',
  ),
  (
    'Board game night',
    'arts',
    'Mira Solano',
    'Shared by Mira. Can you beat her table?',
    '''
easy|How many squares does a chessboard have?|64|49|81|100|Eight rows of eight squares.
easy|Which chess piece moves in an L shape?|Knight|Bishop|Rook|Queen|It is also the only piece that can jump over others.
medium|What do the opposite sides of a die add up to?|7|6|8|9|One faces six, two faces five and three faces four.
medium|In which country was the game of Go invented?|China|Japan|Korea|India|It is more than 2,500 years old.
hard|How many cards are in a standard deck without jokers?|52|48|54|56|Four suits with thirteen cards each.''',
  ),
];
