/// What a game teaches. Labels are for children, the rest is for parents.
enum Skill {
  counting(
    'Count',
    'Counting objects',
    'Count stairs, spoons or red cars together. Touch each thing once while saying the number.',
  ),
  shapes(
    'Shapes',
    'Recognising shapes',
    'Go on a shape hunt at home: a clock is a circle, a door is a rectangle.',
  ),
  tracing(
    'Write',
    'Writing numerals',
    'Draw numbers with a finger in sand, flour or on a steamed-up window.',
  ),
  compare(
    'More',
    'Comparing amounts',
    'Share snacks and ask who has more. Then ask how to make it fair.',
  ),
  pairs(
    'Pairs',
    'Matching number and amount',
    'Roll a dice and find that many buttons. It links the dots to the number.',
  ),
  sequence(
    'Next',
    'Order of numbers',
    'Count down to the start of something: five, four, three, two, one, go!',
  ),
  patterns(
    'Patterns',
    'Continuing patterns',
    'Make a necklace or a row of blocks: red, blue, red, blue. What comes next?',
  ),
  adding(
    'Add',
    'Adding with pictures',
    'Put two grapes and one more on a plate. How many now?',
  ),
  takingAway(
    'Take away',
    'Taking away with pictures',
    'Eat one biscuit from a plate of four and count what is left.',
  ),
  makeTen(
    'Make 10',
    'Partners of ten',
    'Hold up some fingers and ask how many are folded. Both hands make ten.',
  );

  const Skill(this.label, this.goal, this.tip);
  final String label;
  final String goal;

  /// An idea to practise away from the screen.
  final String tip;
}

enum World {
  meadow('Meadow'),
  beach('Beach'),
  forest('Forest'),
  space('Space');

  const World(this.label);
  final String label;
}
