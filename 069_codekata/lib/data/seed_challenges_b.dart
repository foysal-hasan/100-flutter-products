import 'seed_builders.dart';

final seedChallengesB = [
  challenge(
    id: 'title-case',
    title: 'Title case',
    topic: 'Strings',
    difficulty: 'basic',
    functionName: 'titleCase',
    description:
        'Start every word with a capital and make the rest lower case. Words are separated by one space.',
    starter: 'function titleCase(text) {\n  \n}',
    tests: [
      [
        ['hello world'],
        'Hello World',
      ],
      [
        ['a TALE of two cities'],
        'A Tale Of Two Cities',
      ],
      [
        ['x'],
        'X',
      ],
      [
        [''],
        '',
      ],
    ],
    hints: [
      'Split the text into words, change each one, join them again.',
      'word.slice(1) is everything after the first letter.',
      'charAt(0) is safe for an empty word, word[0].toUpperCase() is not.',
    ],
    solution:
        "function titleCase(text) {\n  return text\n    .split(' ')\n    .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())\n    .join(' ');\n}",
    lesson:
        "split, map, join is a pattern worth remembering. ''[0] is undefined, but ''.charAt(0) is an empty string.",
  ),
  challenge(
    id: 'fizzbuzz',
    title: 'FizzBuzz',
    topic: 'Loops',
    difficulty: 'basic',
    functionName: 'fizzBuzz',
    description:
        "Return an array for 1 to n. Multiples of 3 become 'Fizz', of 5 'Buzz', of both 'FizzBuzz'. Other numbers stay numbers.",
    starter:
        'function fizzBuzz(n) {\n  const result = [];\n  \n  return result;\n}',
    tests: [
      [
        [5],
        [1, 2, 'Fizz', 4, 'Buzz'],
      ],
      [
        [1],
        [1],
      ],
      [
        [15],
        [
          1,
          2,
          'Fizz',
          4,
          'Buzz',
          'Fizz',
          7,
          8,
          'Fizz',
          'Buzz',
          11,
          'Fizz',
          13,
          14,
          'FizzBuzz',
        ],
      ],
      [
        [0],
        <int>[],
      ],
    ],
    hints: [
      'Loop from 1 up to and including n.',
      'Check the case for both 3 and 5 before the single ones.',
      'A number divisible by 3 and 5 is divisible by 15.',
    ],
    solution:
        "function fizzBuzz(n) {\n  const result = [];\n  for (let i = 1; i <= n; i++) {\n    let word = '';\n    if (i % 3 === 0) word += 'Fizz';\n    if (i % 5 === 0) word += 'Buzz';\n    result.push(word || i);\n  }\n  return result;\n}",
    lesson:
        'Building the word step by step removes the special case for 15. An empty string is falsy, so word || i picks the number.',
  ),
  challenge(
    id: 'unique',
    title: 'Remove duplicates',
    topic: 'Arrays',
    difficulty: 'basic',
    functionName: 'unique',
    description:
        'Return the values of an array without repeats, in the order they first appear.',
    starter: 'function unique(values) {\n  \n}',
    tests: [
      [
        [
          [1, 2, 2, 3, 1],
        ],
        [1, 2, 3],
      ],
      [
        [
          ['b', 'a', 'b'],
        ],
        ['b', 'a'],
      ],
      [
        [<int>[]],
        <int>[],
      ],
      [
        [
          [1, '1', 1],
        ],
        [1, '1'],
      ],
    ],
    hints: [
      'A Set keeps each value once and remembers the order.',
      'Spread a Set into an array with [...set].',
    ],
    solution: 'function unique(values) {\n  return [...new Set(values)];\n}',
    lesson:
        'A Set compares like ===, so the number 1 and the string "1" are different values.',
  ),
  challenge(
    id: 'count-words',
    title: 'Word counter',
    topic: 'Objects',
    difficulty: 'medium',
    functionName: 'countWords',
    description:
        'Return an object that maps each word to how often it occurs. Ignore capitals. Words are separated by single spaces.',
    starter:
        'function countWords(text) {\n  const counts = {};\n  \n  return counts;\n}',
    tests: [
      [
        ['the cat and the hat'],
        {'the': 2, 'cat': 1, 'and': 1, 'hat': 1},
      ],
      [
        ['Yes yes YES'],
        {'yes': 3},
      ],
      [
        ['one'],
        {'one': 1},
      ],
      [
        [''],
        <String, int>{},
      ],
    ],
    hints: [
      'A missing key gives undefined. Use ?? 0 to start counting.',
      "''.split(' ') gives [''], not []. Skip empty words.",
      'counts[word] = (counts[word] ?? 0) + 1;',
    ],
    solution:
        "function countWords(text) {\n  const counts = {};\n  for (const word of text.toLowerCase().split(' ')) {\n    if (word === '') continue;\n    counts[word] = (counts[word] ?? 0) + 1;\n  }\n  return counts;\n}",
    lesson:
        'Counting into an object is the base of grouping, voting and histogram problems.',
  ),
  challenge(
    id: 'two-sum',
    title: 'Two sum',
    topic: 'Algorithms',
    difficulty: 'medium',
    functionName: 'twoSum',
    description:
        'Find two different positions whose numbers add up to the target. Return them as [first, second] with the smaller index first, or null when there is no pair.',
    starter: 'function twoSum(numbers, target) {\n  \n}',
    tests: [
      [
        [
          [2, 7, 11, 15],
          9,
        ],
        [0, 1],
      ],
      [
        [
          [3, 2, 4],
          6,
        ],
        [1, 2],
      ],
      [
        [
          [3, 3],
          6,
        ],
        [0, 1],
      ],
      [
        [
          [1, 2],
          10,
        ],
        null,
      ],
    ],
    hints: [
      'Two nested loops work. Start the inner one at i + 1.',
      'Faster: for each number, ask whether target - number was seen before.',
      'A Map can remember the index of every number you have passed.',
    ],
    solution:
        'function twoSum(numbers, target) {\n  const seen = new Map();\n  for (let i = 0; i < numbers.length; i++) {\n    const partner = target - numbers[i];\n    if (seen.has(partner)) return [seen.get(partner), i];\n    seen.set(numbers[i], i);\n  }\n  return null;\n}',
    lesson:
        'Trading memory for time: the Map turns a slow search through all pairs into one pass.',
  ),
];
