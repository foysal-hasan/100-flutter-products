import 'seed_builders.dart';

final seedChallengesC = [
  challenge(
    id: 'brackets',
    title: 'Balanced brackets',
    topic: 'Stacks',
    difficulty: 'medium',
    functionName: 'isBalanced',
    description:
        'Return true when every (, [ and { is closed by its partner in the right order. Other characters do not matter.',
    starter:
        "function isBalanced(text) {\n  const pairs = { ')': '(', ']': '[', '}': '{' };\n  const open = [];\n  \n}",
    tests: [
      [
        ['(a[b]{c})'],
        true,
      ],
      [
        ['([)]'],
        false,
      ],
      [
        ['(('],
        false,
      ],
      [
        ['}'],
        false,
      ],
    ],
    hints: [
      'Push every opening bracket onto an array.',
      'A closing bracket must match the last one you pushed.',
      'At the end the array has to be empty.',
    ],
    solution:
        "function isBalanced(text) {\n  const pairs = { ')': '(', ']': '[', '}': '{' };\n  const open = [];\n  for (const c of text) {\n    if ('([{'.includes(c)) open.push(c);\n    else if (pairs[c] && open.pop() !== pairs[c]) return false;\n  }\n  return open.length === 0;\n}",
    lesson:
        'Last in, first out: a stack fits whenever things must close in reverse order, like tags, calls or undo steps.',
  ),
  challenge(
    id: 'flatten',
    title: 'Flatten',
    topic: 'Recursion',
    difficulty: 'medium',
    functionName: 'flatten',
    description:
        'Turn a nested array into a flat one, however deep it goes. Try it without the built-in flat.',
    starter:
        'function flatten(list) {\n  const result = [];\n  \n  return result;\n}',
    tests: [
      [
        [
          [
            1,
            [2, 3],
            [
              [4],
            ],
          ],
        ],
        [1, 2, 3, 4],
      ],
      [
        [<int>[]],
        <int>[],
      ],
      [
        [
          [
            <int>[],
            [<int>[]],
          ],
        ],
        <int>[],
      ],
      [
        [
          [
            'a',
            [
              'b',
              ['c'],
            ],
          ],
        ],
        ['a', 'b', 'c'],
      ],
    ],
    hints: [
      'Array.isArray(item) tells you whether an item is an array.',
      'If it is, flatten can call itself for that item.',
      'Spread the result: result.push(...flatten(item)).',
    ],
    solution:
        'function flatten(list) {\n  const result = [];\n  for (const item of list) {\n    if (Array.isArray(item)) result.push(...flatten(item));\n    else result.push(item);\n  }\n  return result;\n}',
    lesson:
        'A recursive function needs a case that does not call itself. Here it is an item that is not an array.',
  ),
  challenge(
    id: 'roman',
    title: 'Roman numerals',
    topic: 'Algorithms',
    difficulty: 'medium',
    functionName: 'toRoman',
    description: 'Write a whole number from 1 to 3999 in Roman numerals.',
    starter: 'function toRoman(n) {\n  \n}',
    tests: [
      [
        [4],
        'IV',
      ],
      [
        [1994],
        'MCMXCIV',
      ],
      [
        [58],
        'LVIII',
      ],
      [
        [3999],
        'MMMCMXCIX',
      ],
    ],
    hints: [
      'Take the largest value that still fits, again and again.',
      'Treat CM, CD, XC, XL, IX and IV as symbols of their own.',
      "Start with [[1000, 'M'], [900, 'CM'], [500, 'D'], ...].",
    ],
    solution:
        "function toRoman(n) {\n  const symbols = [\n    [1000, 'M'], [900, 'CM'], [500, 'D'], [400, 'CD'],\n    [100, 'C'], [90, 'XC'], [50, 'L'], [40, 'XL'],\n    [10, 'X'], [9, 'IX'], [5, 'V'], [4, 'IV'], [1, 'I'],\n  ];\n  let result = '';\n  for (const [value, symbol] of symbols) {\n    while (n >= value) {\n      result += symbol;\n      n -= value;\n    }\n  }\n  return result;\n}",
    lesson:
        'Putting the rules in a table keeps the code short. This greedy method works because each symbol is worth more than what is left after it.',
  ),
  challenge(
    id: 'binary-search',
    title: 'Binary search',
    topic: 'Algorithms',
    difficulty: 'medium',
    functionName: 'search',
    description:
        'Find the position of a value in a sorted array. Return -1 when it is missing. Halve the range in every step.',
    starter:
        'function search(sorted, value) {\n  let low = 0;\n  let high = sorted.length - 1;\n  \n  return -1;\n}',
    tests: [
      [
        [
          [1, 3, 5, 7, 9],
          7,
        ],
        3,
      ],
      [
        [
          [1, 3, 5, 7, 9],
          4,
        ],
        -1,
      ],
      [
        [<int>[], 1],
        -1,
      ],
      [
        [
          [2],
          2,
        ],
        0,
      ],
    ],
    hints: [
      'Look at the middle: Math.floor((low + high) / 2).',
      'Too small? Continue right of the middle. Too large? Left of it.',
      'Repeat while low <= high, or the last element is never checked.',
    ],
    solution:
        'function search(sorted, value) {\n  let low = 0;\n  let high = sorted.length - 1;\n  while (low <= high) {\n    const middle = Math.floor((low + high) / 2);\n    if (sorted[middle] === value) return middle;\n    if (sorted[middle] < value) low = middle + 1;\n    else high = middle - 1;\n  }\n  return -1;\n}',
    lesson:
        'Halving finds one item among a million in about 20 steps. Always move past the middle, or the loop never ends.',
  ),
  challenge(
    id: 'longest-run',
    title: 'Longest unique run',
    topic: 'Algorithms',
    difficulty: 'hard',
    functionName: 'longestUnique',
    description:
        'Return the length of the longest piece of a text without a repeated character.',
    starter: 'function longestUnique(text) {\n  \n}',
    tests: [
      [
        ['abcabcbb'],
        3,
      ],
      [
        ['bbbb'],
        1,
      ],
      [
        ['pwwkew'],
        3,
      ],
      [
        [''],
        0,
      ],
      [
        ['abba'],
        2,
      ],
    ],
    hints: [
      'Keep a window with a start and an end. Move the end one step at a time.',
      'Remember the last position of each character in a Map.',
      'When a character repeats inside the window, move the start behind its last position. Never move it backwards.',
    ],
    solution:
        'function longestUnique(text) {\n  const last = new Map();\n  let start = 0;\n  let best = 0;\n  for (let end = 0; end < text.length; end++) {\n    const c = text[end];\n    if (last.has(c)) start = Math.max(start, last.get(c) + 1);\n    last.set(c, end);\n    best = Math.max(best, end - start + 1);\n  }\n  return best;\n}',
    lesson:
        "A sliding window visits each character once. The test 'abba' catches versions that let the start move backwards.",
  ),
  challenge(
    id: 'coins',
    title: 'Fewest coins',
    topic: 'Dynamic programming',
    difficulty: 'hard',
    functionName: 'fewestCoins',
    description:
        'Return the smallest number of coins that make up an amount, or -1 when it is impossible. Each coin can be used many times.',
    starter: 'function fewestCoins(coins, amount) {\n  \n}',
    tests: [
      [
        [
          [1, 5, 10],
          27,
        ],
        5,
      ],
      [
        [
          [1, 3, 4],
          6,
        ],
        2,
      ],
      [
        [
          [5],
          3,
        ],
        -1,
      ],
      [
        [
          [2],
          0,
        ],
        0,
      ],
    ],
    hints: [
      'Taking the largest coin first fails for [1, 3, 4] and 6.',
      'Work out the answer for every amount from 1 up to the target.',
      'best[a] is 1 + the smallest best[a - coin]. Start with Infinity everywhere except best[0] = 0.',
    ],
    solution:
        'function fewestCoins(coins, amount) {\n  const best = Array(amount + 1).fill(Infinity);\n  best[0] = 0;\n  for (let a = 1; a <= amount; a++) {\n    for (const coin of coins) {\n      if (coin <= a) best[a] = Math.min(best[a], best[a - coin] + 1);\n    }\n  }\n  return best[amount] === Infinity ? -1 : best[amount];\n}',
    lesson:
        'Solving small amounts first and reusing them is dynamic programming. It is right where the greedy choice is not.',
  ),
];
