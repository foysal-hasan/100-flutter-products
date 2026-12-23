import 'seed_builders.dart';

final seedChallengesA = [
  challenge(
    id: 'double-it',
    title: 'Double it',
    topic: 'Functions',
    difficulty: 'warmUp',
    functionName: 'double',
    description: 'Return twice the number you are given.',
    starter: 'function double(n) {\n  \n}',
    tests: [
      [
        [2],
        4,
      ],
      [
        [0],
        0,
      ],
      [
        [-3.5],
        -7,
      ],
      [
        [1000],
        2000,
      ],
    ],
    hints: ['A function gives back a value with return.', 'Multiply n by 2.'],
    solution: 'function double(n) {\n  return n * 2;\n}',
    lesson:
        'Without return, a function gives back undefined. That is the most common first mistake.',
  ),
  challenge(
    id: 'even-or-odd',
    title: 'Even or odd',
    topic: 'Conditions',
    difficulty: 'warmUp',
    functionName: 'parity',
    description:
        "Return 'even' or 'odd' for a whole number. Negative numbers count too.",
    starter: 'function parity(n) {\n  \n}',
    tests: [
      [
        [4],
        'even',
      ],
      [
        [7],
        'odd',
      ],
      [
        [0],
        'even',
      ],
      [
        [-3],
        'odd',
      ],
    ],
    hints: [
      'The % operator gives the remainder of a division.',
      'Careful: -3 % 2 is -1, not 1. Compare with 0 instead.',
    ],
    solution: "function parity(n) {\n  return n % 2 === 0 ? 'even' : 'odd';\n}",
    lesson:
        'Testing n % 2 === 1 fails for negative odd numbers, because the remainder keeps the sign of n.',
  ),
  challenge(
    id: 'count-vowels',
    title: 'Count the vowels',
    topic: 'Strings',
    difficulty: 'warmUp',
    functionName: 'countVowels',
    description:
        'Count the letters a, e, i, o and u in a text. Capitals count as well.',
    starter:
        'function countVowels(text) {\n  let count = 0;\n  \n  return count;\n}',
    tests: [
      [
        ['banana'],
        3,
      ],
      [
        ['Education'],
        5,
      ],
      [
        ['rhythm'],
        0,
      ],
      [
        ['AEIOU aeiou'],
        10,
      ],
    ],
    hints: [
      'You can loop over a string with for (const letter of text).',
      "'aeiou'.includes(letter) tells you whether it is a vowel.",
      'Turn the text into lower case first.',
    ],
    solution:
        "function countVowels(text) {\n  let count = 0;\n  for (const letter of text.toLowerCase()) {\n    if ('aeiou'.includes(letter)) count++;\n  }\n  return count;\n}",
    lesson:
        'Normalising the input once, before the loop, keeps the test inside the loop simple.',
  ),
  challenge(
    id: 'sum-evens',
    title: 'Sum of evens',
    topic: 'Arrays',
    difficulty: 'basic',
    functionName: 'sumEvens',
    description:
        'Add up only the even numbers of an array. An empty array gives 0.',
    starter: 'function sumEvens(numbers) {\n  \n}',
    tests: [
      [
        [
          [1, 2, 3, 4],
        ],
        6,
      ],
      [
        [<int>[]],
        0,
      ],
      [
        [
          [5, 7],
        ],
        0,
      ],
      [
        [
          [-2, 10, 11],
        ],
        8,
      ],
    ],
    hints: [
      'Two steps: keep the even numbers, then add them.',
      'filter keeps elements, reduce combines them.',
      'Give reduce a start value of 0, or an empty array will fail.',
    ],
    solution:
        'function sumEvens(numbers) {\n  return numbers\n    .filter(n => n % 2 === 0)\n    .reduce((sum, n) => sum + n, 0);\n}',
    lesson:
        'The second argument of reduce is the start value. With it, empty arrays need no special case.',
  ),
  challenge(
    id: 'palindrome',
    title: 'Palindrome',
    topic: 'Strings',
    difficulty: 'basic',
    functionName: 'isPalindrome',
    description:
        'Return true when a text reads the same in both directions. Ignore capitals and spaces.',
    starter: 'function isPalindrome(text) {\n  \n}',
    tests: [
      [
        ['level'],
        true,
      ],
      [
        ['Never odd or even'],
        true,
      ],
      [
        ['kata'],
        false,
      ],
      [
        [''],
        true,
      ],
    ],
    hints: [
      'Clean the text first: lower case, no spaces.',
      "Arrays have a reverse method. split('') turns a string into an array.",
      "Compare clean with clean.split('').reverse().join('').",
    ],
    solution:
        "function isPalindrome(text) {\n  const clean = text.toLowerCase().replaceAll(' ', '');\n  return clean === clean.split('').reverse().join('');\n}",
    lesson:
        'Strings cannot be changed in place. The trip through an array is the usual way to reverse one.',
  ),
];
