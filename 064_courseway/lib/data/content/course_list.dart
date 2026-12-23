import 'code_courses.dart';
import 'design_courses.dart';
import 'people_courses.dart';

/// Name, role and biography.
const teacherContent = [
  (
    'Ines Calder',
    'Illustrator and workshop leader',
    'Ines has painted botanical plates for museums and teaches evening '
        'classes for people who believe they cannot paint.',
  ),
  (
    'Marcus Obi',
    'Backend engineer',
    'Marcus writes data tools for hospitals. He likes small programs, clear '
        'names and lessons without jargon.',
  ),
  (
    'Dana Whitlock',
    'Speaking coach',
    'A former radio host, Dana helps engineers and nurses give talks that '
        'people remember.',
  ),
  (
    'Rafael Nunes',
    'Type and interface designer',
    'Rafael designs reading apps and photographs shop signs on every trip.',
  ),
  (
    'Leila Farouk',
    'Finance lead at three start-ups',
    'Leila explains numbers to founders who would rather build products.',
  ),
  (
    'Hana Petrov',
    'Mediator',
    'Hana has settled disputes between neighbours, suppliers and one string '
        'quartet.',
  ),
];

/// Everything about a course except its lessons.
typedef CourseMeta = ({
  String title,
  int teacher,
  String category,
  String level,
  int color,
  String about,
  String outcomes,
  String text,
  String project,
  String brief,
  String rubric,
  int learners,
  int updated,
});

const List<CourseMeta> courseContent = [
  (
    title: 'Watercolour Foundations',
    teacher: 0,
    category: 'Design',
    level: 'beginner',
    color: 0xFF0E7490,
    about:
        'Learn how water, paper and pigment behave, and paint with them '
        'instead of against them. Four short lessons and one small painting.',
    outcomes:
        'Keep highlights by planning ahead|Choose between soft and hard '
        'edges|Build depth with glazes|Rescue a wash that went wrong',
    text: watercolour,
    project: 'Paint one piece of fruit',
    brief:
        'Paint a single fruit beside a window. Then describe what you did in '
        'each layer and what you would change next time.',
    rubric:
        'The highlight is unpainted paper|At least one glaze over dry '
        'paint|One soft and one hard edge',
    learners: 12840,
    updated: 12,
  ),
  (
    title: 'Practical Python',
    teacher: 1,
    category: 'Code',
    level: 'beginner',
    color: 0xFF1D4ED8,
    about:
        'The parts of Python you use every day, explained with programs short '
        'enough to type yourself.',
    outcomes:
        'Read and write small scripts|Work with lists and dictionaries|Write '
        'functions with defaults|Avoid the usual beginner errors',
    text: python,
    project: 'A shopping list tool',
    brief:
        'Write a script that keeps items and prices in a dictionary and '
        'prints the total with tax. Describe how it works and which case was '
        'the hardest.',
    rubric:
        'Uses a dictionary for the prices|Has a function with a default '
        'argument|Handles an item that is missing',
    learners: 31250,
    updated: 5,
  ),
  (
    title: 'SQL for Everyone',
    teacher: 1,
    category: 'Code',
    level: 'intermediate',
    color: 0xFF6D28D9,
    about:
        'Ask questions of real tables: select, join, group and keep it fast. '
        'No programming experience needed.',
    outcomes:
        'Filter and sort rows|Join tables without losing data|Summarise with '
        'groups|Know when an index helps',
    text: sql,
    project: 'Three questions about a shop',
    brief:
        'Take a shop with customers and orders. Write three queries that a '
        'manager would want, and explain what each result tells them.',
    rubric:
        'One query joins two tables|One query groups and counts|Every query '
        'answers a stated question',
    learners: 22410,
    updated: 41,
  ),
  (
    title: 'Typography that Works',
    teacher: 3,
    category: 'Design',
    level: 'beginner',
    color: 0xFFBE185D,
    about:
        'Make text easy to scan and pleasant to read, in documents, slides '
        'and apps.',
    outcomes:
        'Build a clear hierarchy|Pair typefaces for a reason|Set comfortable '
        'line lengths',
    text: typography,
    project: 'Redesign a notice',
    brief:
        'Find a notice in your building or office. Set it again with one or '
        'two typefaces and explain each decision.',
    rubric:
        'Three levels at most|Heading sits close to its text|Line length '
        'suits the reading distance',
    learners: 9720,
    updated: 66,
  ),
  (
    title: 'Photography by Daylight',
    teacher: 3,
    category: 'Design',
    level: 'beginner',
    color: 0xFF4D7C0F,
    about:
        'Better pictures with any camera, using nothing but the light that is '
        'already there.',
    outcomes:
        'Find soft light at any hour|Balance aperture, shutter and '
        'ISO|Compose without distractions',
    text: photography,
    project: 'One subject, three lights',
    brief:
        'Photograph the same object in hard sun, open shade and window light. '
        'Compare the three pictures in your own words.',
    rubric:
        'Three different light sources|Settings are noted for each '
        'photo|Edges of the frame are clean',
    learners: 15300,
    updated: 20,
  ),
  (
    title: 'Calm Public Speaking',
    teacher: 2,
    category: 'Personal',
    level: 'beginner',
    color: 0xFFB45309,
    about:
        'Prepare a short talk, open it well and stay calm enough to enjoy it.',
    outcomes:
        'Settle nerves with breathing|Open with a promise|Use pauses instead '
        'of fillers',
    text: speaking,
    project: 'A two-minute talk',
    brief:
        'Record a two-minute talk about something you do every week. Listen '
        'to it once and write down what you notice.',
    rubric:
        'The opening tells listeners what they gain|At least two deliberate '
        'pauses|You noted one thing to improve',
    learners: 18990,
    updated: 33,
  ),
  (
    title: 'Startup Finance Basics',
    teacher: 4,
    category: 'Business',
    level: 'intermediate',
    color: 0xFF0F766E,
    about:
        'The handful of numbers that decide whether a young company lives, '
        'and how to read them without an accountant.',
    outcomes:
        'Tell profit from cash|Calculate margins|Know your runway|Build a '
        'forecast you can check',
    text: finance,
    project: 'Runway for a small bakery',
    brief:
        'Invent monthly costs and income for a bakery with 40,000 in the '
        'bank. Calculate margin, burn and runway, and suggest one decision.',
    rubric:
        'Margin is based on the price|Runway uses net burn|A cautious '
        'scenario is included',
    learners: 7430,
    updated: 8,
  ),
  (
    title: 'Everyday Negotiation',
    teacher: 5,
    category: 'Business',
    level: 'beginner',
    color: 0xFF9A3412,
    about:
        'Rent, salary, suppliers and family holidays: a calm method for '
        'talks where both sides want something.',
    outcomes:
        'Know when to walk away|Find the interest behind a demand|Handle the '
        'first number|Trade instead of giving',
    text: negotiation,
    project: 'Prepare one real talk',
    brief:
        'Choose a negotiation you expect this year. Write down your '
        'alternative, the interests of both sides and three things to trade.',
    rubric:
        'The alternative is realistic|Interests are listed for both '
        'sides|Each offer has a condition',
    learners: 11060,
    updated: 27,
  ),
];
