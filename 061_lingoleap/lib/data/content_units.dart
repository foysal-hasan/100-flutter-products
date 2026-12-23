import 'package:lingoleap/core/core.dart';

Json _tip(String title, String body, String examples) => {
  'title': title,
  'body': body,
  'examples': [
    for (final line in examples.trim().split('\n'))
      {'es': line.split('|')[0], 'en': line.split('|')[1]},
  ],
};

final List<Json> unitContent = [
  {
    'id': 'u1',
    'number': 1,
    'title': 'First words',
    'goal': 'Greet people and name everyday things',
    'tips': [
      _tip(
        'Every noun has a gender',
        'Spanish nouns are masculine or feminine. Most nouns ending in -o are masculine and take "el". Most ending in -a are feminine and take "la". Learn the article together with the word.',
        'el gato|the cat\nla manzana|the apple\nel pan|the bread\nla leche|the milk',
      ),
      _tip(
        'A and an: un, una',
        'Use "un" with masculine nouns and "una" with feminine nouns.',
        'un niño|a boy\nuna niña|a girl\nun perro|a dog',
      ),
      _tip(
        'Who you are: ser',
        '"Ser" describes identity, profession and lasting qualities. You can usually leave out the pronoun, because the verb already shows who.',
        'soy|I am\neres|you are\nes|he, she, it is\nsomos|we are\nson|they are',
      ),
    ],
  },
  {
    'id': 'u2',
    'number': 2,
    'title': 'Around town',
    'goal': 'Get around, order a drink and go shopping',
    'tips': [
      _tip(
        'Where it is: estar',
        'Use "estar" for location and for states that can change. A cup is empty now, so it takes "estar".',
        'estoy|I am\nestás|you are\nestá|he, she, it is\nestamos|we are\nestán|they are',
      ),
      _tip(
        'Going places: ir a',
        '"Ir" means to go and is followed by "a". When "a" meets "el" they merge into "al".',
        'voy a la playa|I go to the beach\nvamos al mercado|we go to the market\nvan a la escuela|they go to school',
      ),
      _tip(
        'More than one',
        'Add -s after a vowel and -es after a consonant. The article changes too: el becomes los, la becomes las.',
        'el coche, los coches|the car, the cars\nla taza, las tazas|the cup, the cups\nel tren, los trenes|the train, the trains',
      ),
    ],
  },
  {
    'id': 'u3',
    'number': 3,
    'title': 'Daily life',
    'goal': 'Talk about family, time, weather and free time',
    'tips': [
      _tip(
        'Saying what you like',
        '"Me gusta" literally means it pleases me. Use "gusta" for one thing or an action, and "gustan" for several things.',
        'me gusta la música|I like music\nme gusta leer|I like to read\nme gustan los libros|I like books',
      ),
      _tip(
        'My, your, his',
        'Possessives agree with the thing owned in number, not with the owner.',
        'mi hermano|my brother\nmis hermanos|my brothers\ntu libro|your book\nsu madre|his or her mother',
      ),
      _tip(
        'Weather with hacer',
        'Spanish uses "hace" for most weather. Rain and snow have their own verbs.',
        'hace sol|it is sunny\nhace frío|it is cold\nllueve|it is raining\nnieva|it is snowing',
      ),
    ],
  },
  {
    'id': 'u4',
    'number': 4,
    'title': 'At home',
    'goal': 'Describe your home, your day and how you feel',
    'tips': [
      _tip(
        'Regular verbs in the present',
        'Drop -ar, -er or -ir and add the ending. These are the forms for I, you and he or she.',
        'hablo, hablas, habla|speak (hablar)\ncomo, comes, come|eat (comer)\nescribo, escribes, escribe|write (escribir)',
      ),
      _tip(
        'Adjectives follow and agree',
        'Colours and most adjectives come after the noun and match its gender and number.',
        'el coche rojo|the red car\nla puerta roja|the red door\nlos gatos negros|the black cats',
      ),
      _tip(
        'What hurts: me duele',
        '"Doler" works like "gustar". Use "duele" for one part and "duelen" for several.',
        'me duele la cabeza|my head hurts\nme duelen los pies|my feet hurt',
      ),
    ],
  },
  {
    'id': 'u5',
    'number': 5,
    'title': 'Travel',
    'goal': 'Find your way, check in and tell a travel story',
    'tips': [
      _tip(
        'Finished actions: preterite',
        'Use the preterite for completed past actions. Regular -ar verbs end in -é, -aste, -ó; -er and -ir verbs end in -í, -iste, -ió.',
        'viajé, viajaste, viajó|travelled (viajar)\ncomí, comiste, comió|ate (comer)\nfui, fuiste, fue|went (ir, irregular)',
      ),
      _tip(
        'Asking politely',
        '"Quisiera" is softer than "quiero" and is ideal in hotels and restaurants.',
        'quisiera una habitación|I would like a room\n¿me trae la cuenta?|could you bring me the bill?',
      ),
      _tip(
        'Giving directions',
        'Commands to someone you address as "tú" often look like the he or she form of the present tense.',
        'gira a la derecha|turn right\nsigue todo recto|go straight on\ncruza la calle|cross the street',
      ),
    ],
  },
];
