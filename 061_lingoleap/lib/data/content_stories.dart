import 'package:lingoleap/core/core.dart';

/// Lines are `speaker | spanish | english`; questions are
/// `prompt | right answer | wrong | wrong`, shown with the right answer moved
/// to position `index % 3`.
Json _story(
  String unit,
  String title,
  String summary,
  String icon,
  String lines,
  String questions,
) => {
  'id': 'story-$unit',
  'unitId': unit,
  'title': title,
  'summary': summary,
  'icon': icon,
  'lines': [
    for (final line in lines.trim().split('\n'))
      {
        'speaker': line.split('|')[0],
        'es': line.split('|')[1],
        'en': line.split('|')[2],
      },
  ],
  'questions': [
    for (final (i, line) in questions.trim().split('\n').indexed)
      () {
        final [prompt, right, ...wrong] = line.split('|');
        return {
          'prompt': prompt,
          'options': [...wrong]..insert(i % 3, right),
          'answer': i % 3,
        };
      }(),
  ],
};

final List<Json> storyContent = [
  _story(
    'u1',
    'El perro de Lucía',
    'A walk in the park and one very hungry dog.',
    'pets',
    '''
|Lucía está en el parque con su perro.|Lucía is in the park with her dog.
Mateo|¡Hola! ¿Cómo se llama tu perro?|Hello! What is your dog called?
Lucía|Se llama Bruno. Es muy bueno.|He is called Bruno. He is very good.
Mateo|Tengo pan y queso. ¿Quieres?|I have bread and cheese. Do you want some?
Lucía|Sí, gracias.|Yes, thank you.
|Bruno come el queso de Mateo.|Bruno eats Mateo's cheese.
Mateo|¡Bruno, mi queso!|Bruno, my cheese!
Lucía|Lo siento. ¡Bruno no es muy bueno!|I am sorry. Bruno is not very good!''',
    '''
Where is Lucía?|In the park|At school|At home
What does Mateo offer?|Bread and cheese|Milk and apples|Water
What does Bruno do?|He eats the cheese|He runs away|He sleeps''',
  ),
  _story(
    'u2',
    'Dos cafés',
    'Ordering coffee goes well until the bill comes.',
    'coffee',
    '''
|Carmen entra en un café.|Carmen walks into a café.
Camarero|Buenos días. ¿Qué quiere tomar?|Good morning. What would you like to have?
Carmen|Un café con leche, por favor. Sin azúcar.|A coffee with milk, please. Without sugar.
Camarero|¿Algo más?|Anything else?
Carmen|Sí, un té para mi amiga.|Yes, a tea for my friend.
|Una hora después, Carmen busca su dinero.|An hour later, Carmen looks for her money.
Carmen|¡No tengo dinero!|I do not have any money!
Amiga|Tranquila. Hoy pago yo.|Relax. I am paying today.''',
    '''
How does Carmen take her coffee?|With milk, no sugar|Black|With sugar
What does her friend drink?|Tea|Coffee|Water
Who pays?|Her friend|Carmen|Nobody''',
  ),
  _story(
    'u3',
    'La película',
    'Two sisters, one evening and a change in the weather.',
    'music',
    '''
Ana|¿Qué hacemos hoy?|What are we doing today?
Eva|Hace sol. Vamos a la playa.|It is sunny. Let us go to the beach.
|Media hora después, llueve mucho.|Half an hour later, it is raining a lot.
Ana|¡Qué lluvia! Tengo frío.|What rain! I am cold.
Eva|Entonces vemos una película en casa.|Then we will watch a film at home.
Ana|¿Con la abuela?|With grandma?
Eva|Claro. Le gustan las películas de miedo.|Of course. She likes horror films.
|La abuela ve la película. Ana y Eva cierran los ojos.|Grandma watches the film. Ana and Eva close their eyes.''',
    '''
What was the first plan?|Go to the beach|Watch a film|Visit grandma
Why do they change it?|It rains|It is late|The car breaks down
Who enjoys the film?|Grandma|Ana|Eva''',
  ),
  _story(
    'u4',
    'La cocina verde',
    'Painting a kitchen is easy. Choosing the colour is not.',
    'palette',
    '''
Diego|La cocina es blanca. Es aburrida.|The kitchen is white. It is boring.
Marta|Me gusta el azul.|I like blue.
Diego|A mí me gusta el verde.|I like green.
|Trabajan todo el día.|They work all day.
Marta|Me duelen las manos.|My hands hurt.
Diego|A mí me duele la cabeza.|My head hurts.
Marta|Mira la puerta. ¿Quién es verde ahora?|Look at the door. Who is green now?
|El gato blanco está en la puerta. Ahora es verde.|The white cat is at the door. Now it is green.''',
    '''
What colour was the kitchen?|White|Blue|Green
What hurts Marta?|Her hands|Her head|Her feet
Who ends up green?|The cat|Diego|The door''',
  ),
  _story(
    'u5',
    'La maleta equivocada',
    'A suitcase that looks just like yours, but is not.',
    'hotel',
    '''
Recepción|Buenas tardes. ¿Tiene una reserva?|Good afternoon. Do you have a booking?
Pablo|Sí, una habitación para dos noches.|Yes, a room for two nights.
Recepción|Aquí está su llave. Habitación doce.|Here is your key. Room twelve.
|Pablo abre la maleta y ve veinte zapatos rojos.|Pablo opens the suitcase and sees twenty red shoes.
Pablo|¡Esta no es mi maleta!|This is not my suitcase!
|Alguien llama a la puerta.|Someone knocks at the door.
Bailarina|Perdón. Creo que tiene mis zapatos.|Excuse me. I think you have my shoes.
Pablo|Y usted tiene mis libros.|And you have my books.''',
    '''
How long is the stay?|Two nights|One night|A week
What is in the suitcase?|Red shoes|Books|Keys
What did the dancer have?|Pablo's books|Pablo's key|Pablo's shoes''',
  ),
];
