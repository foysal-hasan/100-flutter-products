/// Course vocabulary. One entry per lesson, one line per word:
/// `spanish | english | article | example | translation | note`.
const lessonContent = <(String, String, String, String)>[
  (
    'u1',
    'Greetings',
    'wave',
    '''
hola|hello||¡Hola, buenos días!|Hello, good morning!|
adiós|goodbye||Adiós, hasta mañana.|Goodbye, see you tomorrow.|The accent marks the stressed syllable: a-DIÓS.
por favor|please||Un café, por favor.|A coffee, please.|
gracias|thank you||Muchas gracias, amigo.|Thank you very much, friend.|The reply is "de nada", you are welcome.
buenas noches|good night||Buenas noches, mamá.|Good night, mum.|Also used to greet people in the evening.''',
  ),
  (
    'u1',
    'People',
    'people',
    '''
hombre|man|el|El hombre es alto.|The man is tall.|
mujer|woman|la|La mujer es doctora.|The woman is a doctor.|Professions take no article after ser.
niño|boy|el|El niño come pan.|The boy eats bread.|
niña|girl|la|La niña lee un libro.|The girl reads a book.|
amigo|friend|el|Mi amigo vive en Madrid.|My friend lives in Madrid.|A female friend is "una amiga".''',
  ),
  (
    'u1',
    'Food',
    'food',
    '''
pan|bread|el|Compro pan fresco.|I buy fresh bread.|
agua|water|el|Yo bebo agua fría.|I drink cold water.|A feminine noun that takes "el" in the singular: el agua fría.
manzana|apple|la|Quiero una manzana roja.|I want a red apple.|
leche|milk|la|El gato bebe leche.|The cat drinks milk.|
queso|cheese|el|El queso es muy bueno.|The cheese is very good.|''',
  ),
  (
    'u1',
    'Animals',
    'pets',
    '''
perro|dog|el|Mi perro se llama Bruno.|My dog is called Bruno.|
gato|cat|el|El gato duerme mucho.|The cat sleeps a lot.|
pájaro|bird|el|El pájaro canta por la mañana.|The bird sings in the morning.|
caballo|horse|el|El caballo corre rápido.|The horse runs fast.|
pez|fish|el|El pez nada en el agua.|The fish swims in the water.|"Pez" is a living fish; on a plate it is "pescado".''',
  ),
  (
    'u2',
    'Places',
    'city',
    '''
calle|street|la|La calle es muy larga.|The street is very long.|
tienda|shop|la|La tienda abre a las diez.|The shop opens at ten.|
escuela|school|la|La escuela está cerca.|The school is nearby.|
playa|beach|la|Vamos a la playa.|We are going to the beach.|
mercado|market|el|El mercado está en el centro.|The market is in the centre.|''',
  ),
  (
    'u2',
    'Transport',
    'train',
    '''
tren|train|el|El tren sale a las ocho.|The train leaves at eight.|
coche|car|el|Mi coche es azul.|My car is blue.|In much of Latin America: "carro" or "auto".
avión|plane|el|El avión llega tarde.|The plane arrives late.|The plural "aviones" loses the accent.
bicicleta|bicycle|la|Voy al trabajo en bicicleta.|I go to work by bicycle.|
billete|ticket|el|Necesito un billete de tren.|I need a train ticket.|In Latin America: "boleto".''',
  ),
  (
    'u2',
    'Café',
    'coffee',
    '''
café|coffee|el|Quiero un café con leche.|I want a coffee with milk.|
té|tea|el|El té está muy caliente.|The tea is very hot.|The accent separates "té" (tea) from "te" (you).
taza|cup|la|La taza está vacía.|The cup is empty.|
azúcar|sugar|el|Sin azúcar, por favor.|Without sugar, please.|
cuenta|bill|la|La cuenta, por favor.|The bill, please.|''',
  ),
  (
    'u2',
    'Shopping',
    'bag',
    '''
camisa|shirt|la|La camisa es roja.|The shirt is red.|
zapato|shoe|el|Este zapato es pequeño.|This shoe is small.|
precio|price|el|El precio es muy alto.|The price is very high.|
dinero|money|el|No tengo dinero.|I do not have money.|
barato|cheap||El vestido es barato.|The dress is cheap.|The opposite is "caro", expensive.''',
  ),
  (
    'u3',
    'Family',
    'home',
    '''
madre|mother|la|Mi madre trabaja aquí.|My mother works here.|
padre|father|el|Su padre es profesor.|Her father is a teacher.|"Su" can mean his, her, your or their.
hermano|brother|el|Mi hermano tiene un perro.|My brother has a dog.|
hermana|sister|la|Mi hermana vive en Sevilla.|My sister lives in Seville.|
abuela|grandmother|la|La abuela cocina muy bien.|The grandmother cooks very well.|''',
  ),
  (
    'u3',
    'Time',
    'clock',
    '''
hoy|today||Hoy es lunes.|Today is Monday.|Days of the week are not capitalised.
mañana|tomorrow||Mañana trabajo en casa.|Tomorrow I work at home.|"La mañana" with an article means the morning.
noche|night|la|La noche es tranquila.|The night is quiet.|
semana|week|la|La semana tiene siete días.|The week has seven days.|
ahora|now||Ahora no tengo tiempo.|I do not have time now.|''',
  ),
  (
    'u3',
    'Weather',
    'sun',
    '''
sol|sun|el|Hoy hace sol.|It is sunny today.|Weather often uses "hace", literally it makes.
lluvia|rain|la|Me gusta la lluvia.|I like the rain.|
nieve|snow|la|La nieve es blanca.|The snow is white.|
viento|wind|el|Hace mucho viento.|It is very windy.|
frío|cold|el|En invierno hace frío.|It is cold in winter.|"Tengo frío" means I feel cold.''',
  ),
  (
    'u3',
    'Hobbies',
    'music',
    '''
música|music|la|Escucho música todos los días.|I listen to music every day.|
libro|book|el|Leo un libro interesante.|I am reading an interesting book.|
juego|game|el|Este juego es divertido.|This game is fun.|
película|film|la|Vemos una película esta noche.|We are watching a film tonight.|
bailar|to dance||Me gusta bailar.|I like to dance.|''',
  ),
  (
    'u4',
    'The house',
    'house',
    '''
cocina|kitchen|la|La cocina es grande.|The kitchen is big.|
cama|bed|la|El gato está en la cama.|The cat is on the bed.|
mesa|table|la|El libro está en la mesa.|The book is on the table.|
puerta|door|la|La puerta está abierta.|The door is open.|
ventana|window|la|Abre la ventana, por favor.|Open the window, please.|''',
  ),
  (
    'u4',
    'Colours',
    'palette',
    '''
rojo|red||El coche rojo es nuevo.|The red car is new.|Changes with the noun: rojo, roja, rojos, rojas.
azul|blue||El cielo es azul.|The sky is blue.|Same form for masculine and feminine.
verde|green||La puerta verde está cerrada.|The green door is closed.|
negro|black||Tengo un gato negro.|I have a black cat.|
blanco|white||El papel es blanco.|The paper is white.|''',
  ),
  (
    'u4',
    'Daily routine',
    'routine',
    '''
comer|to eat||Vamos a comer juntos.|We are going to eat together.|
dormir|to sleep||Necesito dormir más.|I need to sleep more.|Irregular in the present: duermo, I sleep.
trabajar|to work||No quiero trabajar hoy.|I do not want to work today.|
hablar|to speak||Quiero hablar español.|I want to speak Spanish.|
escribir|to write||Voy a escribir una carta.|I am going to write a letter.|''',
  ),
  (
    'u4',
    'Health',
    'health',
    '''
cabeza|head|la|Me duele la cabeza.|My head hurts.|Spanish uses the article for body parts, not "my".
mano|hand|la|Dame la mano.|Give me your hand.|Feminine although it ends in -o.
médico|doctor|el|El médico está ocupado.|The doctor is busy.|
enfermo|ill||Mi hermano está enfermo.|My brother is ill.|
farmacia|pharmacy|la|La farmacia está cerrada.|The pharmacy is closed.|''',
  ),
  (
    'u5',
    'Directions',
    'map',
    '''
izquierda|left|la|Gira a la izquierda.|Turn left.|
derecha|right|la|El banco está a la derecha.|The bank is on the right.|Do not confuse with "derecho", straight on.
cerca|near||El hotel está cerca de aquí.|The hotel is near here.|
lejos|far||La estación está lejos.|The station is far away.|
esquina|corner|la|La tienda está en la esquina.|The shop is on the corner.|''',
  ),
  (
    'u5',
    'Hotel',
    'hotel',
    '''
habitación|room|la|Quiero una habitación doble.|I want a double room.|
llave|key|la|Aquí está su llave.|Here is your key.|
reserva|booking|la|Tengo una reserva para hoy.|I have a booking for today.|
baño|bathroom|el|¿Dónde está el baño?|Where is the bathroom?|
maleta|suitcase|la|Mi maleta es pesada.|My suitcase is heavy.|''',
  ),
  (
    'u5',
    'Restaurant',
    'restaurant',
    '''
mesero|waiter|el|El mesero trae el menú.|The waiter brings the menu.|Latin America; in Spain it is "camarero".
sopa|soup|la|La sopa está fría.|The soup is cold.|
pescado|fish (food)|el|El pescado es fresco.|The fish is fresh.|
postre|dessert|el|El postre es muy dulce.|The dessert is very sweet.|
propina|tip|la|Dejamos una buena propina.|We leave a good tip.|''',
  ),
  (
    'u5',
    'Past trips',
    'plane',
    '''
ayer|yesterday||Ayer visité el museo.|Yesterday I visited the museum.|
viaje|trip|el|El viaje fue increíble.|The trip was incredible.|From the verb viajar, to travel.
viajé|I travelled||Viajé a México en mayo.|I travelled to Mexico in May.|Preterite of viajar.
comí|I ate||Comí tacos en la calle.|I ate tacos in the street.|Preterite of comer.
vi|I saw||Vi el mar por primera vez.|I saw the sea for the first time.|Preterite of ver, written without an accent.''',
  ),
];
