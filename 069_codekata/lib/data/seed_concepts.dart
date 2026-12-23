import 'package:codekata/core/core.dart';

Json _concept(
  String id,
  String title,
  String summary,
  String code,
  List<String> points,
) => {
  'id': id,
  'title': title,
  'summary': summary,
  'code': code,
  'points': points,
};

/// Notes on topics. The title matches the topic of challenges and questions.
/// All snippets run in the playground.
final seedConcepts = [
  _concept(
    'functions',
    'Functions',
    'A function takes values in and gives one value back.',
    'function area(width, height = width) {\n  return width * height;\n}\n\nconst half = n => n / 2;\n\nconsole.log(area(4, 3));\nconsole.log(area(5));\nconsole.log(half(9));',
    [
      'Without return the result is undefined.',
      'Defaults are used when an argument is missing.',
      'An arrow with one expression returns it without the word return.',
    ],
  ),
  _concept(
    'conditions',
    'Conditions',
    'Choose between paths with if, the ternary operator, && and ||.',
    "const age = 17;\nconst ticket = age < 18 ? 'child' : 'adult';\nconsole.log(ticket);\n\nconst name = '';\nconsole.log(name || 'guest');\nconsole.log(0 ?? 5);",
    [
      "Falsy values are false, 0, '', null, undefined and NaN.",
      '|| replaces every falsy value, ?? only null and undefined.',
      'Use === to compare without conversions.',
    ],
  ),
  _concept(
    'loops',
    'Loops',
    'Repeat work with for, for...of and while.',
    "for (const letter of 'abc') {\n  console.log(letter);\n}\n\nlet n = 100;\nlet steps = 0;\nwhile (n > 1) {\n  n = Math.floor(n / 2);\n  steps++;\n}\nconsole.log(steps);",
    [
      'Use for...of when you do not need the index.',
      'break leaves the loop, continue skips to the next round.',
      'Something in a while loop must bring it closer to its end.',
    ],
  ),
  _concept(
    'strings',
    'Strings',
    'Text cannot be changed. Every method returns a new string.',
    "const text = 'Hello';\nconsole.log(text.length);\nconsole.log(text.slice(1, 3));\nconsole.log(text.split('').reverse().join(''));\nconsole.log(`\${text}, kata!`);",
    [
      'slice takes a start and an end. The end is not included.',
      'Negative positions count from the end.',
      'Backticks insert values with \${ }.',
    ],
  ),
  _concept(
    'arrays',
    'Arrays',
    'Ordered lists with powerful helpers.',
    'const n = [5, 1, 10];\nconsole.log(n.map(x => x * 2));\nconsole.log(n.filter(x => x > 3));\nconsole.log(n.reduce((a, b) => a + b, 0));\nconsole.log([...n].sort((a, b) => a - b));',
    [
      'map keeps the length, filter keeps some elements, reduce makes one value.',
      'sort changes the array. Copy it first with [...array].',
      'Numbers need a comparator, or they sort as text.',
    ],
  ),
  _concept(
    'objects',
    'Objects',
    'Values with names, good for records and for counting.',
    "const user = { name: 'Kim', age: 30 };\nconst { name } = user;\nconsole.log(name);\nconsole.log({ ...user, age: 31 });\n\nconst votes = {};\nfor (const v of ['a', 'b', 'a']) {\n  votes[v] = (votes[v] ?? 0) + 1;\n}\nconsole.log(votes);",
    [
      'A missing key gives undefined.',
      'Object.entries turns an object into [key, value] pairs.',
      'Spread copies only the first level.',
    ],
  ),
  _concept(
    'recursion',
    'Recursion',
    'A function that calls itself on a smaller problem.',
    'function factorial(n) {\n  if (n <= 1) return 1;\n  return n * factorial(n - 1);\n}\n\nconsole.log(factorial(5));',
    [
      'Write the base case first. It stops the calls.',
      'Every call must get closer to the base case.',
      'It fits nested data such as folders, comments and trees.',
    ],
  ),
  _concept(
    'stacks',
    'Stacks',
    'Last in, first out. An array with push and pop is a stack.',
    "const history = [];\nhistory.push('home');\nhistory.push('shop');\nhistory.push('cart');\nconsole.log(history.pop());\nconsole.log(history.at(-1));",
    [
      'Think of plates: you take the one on top.',
      'Undo, back buttons and bracket matching all use stacks.',
      'pop on an empty array gives undefined.',
    ],
  ),
  _concept(
    'algorithms',
    'Algorithms',
    'How the work grows matters more than how fast one step is.',
    'const n = 1000000;\nconst linear = n;\nconst halving = Math.ceil(Math.log2(n));\nconst pairs = n * (n - 1) / 2;\nconsole.log(linear, halving, pairs);',
    [
      'One pass is O(n), halving is O(log n), all pairs is O(n squared).',
      'A Map or Set often turns a nested loop into one pass.',
      'Test the edges: empty, one element, repeats.',
    ],
  ),
  _concept(
    'dynamic-programming',
    'Dynamic programming',
    'Solve small versions first and reuse their answers.',
    'const ways = [1, 1];\nfor (let i = 2; i <= 10; i++) {\n  ways[i] = ways[i - 1] + ways[i - 2];\n}\nconsole.log(ways[10]);',
    [
      'Ask: which smaller answer would help me here?',
      'Fill a table from small to large.',
      'It pays off when the same sub-problem comes up again and again.',
    ],
  ),
];
