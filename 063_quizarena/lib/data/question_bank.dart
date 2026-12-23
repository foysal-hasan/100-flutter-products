/// `difficulty | question | right answer | wrong | wrong | wrong | explanation`
/// per line, grouped by category.
const questionBank = <String, String>{
  'science': '''
easy|Which gas do plants absorb for photosynthesis?|Carbon dioxide|Oxygen|Helium|Nitrogen|Plants turn carbon dioxide and water into sugar and release oxygen.
easy|What is the chemical symbol for gold?|Au|Ag|Go|Gd|It comes from the Latin word aurum. Ag is silver.
easy|Which planet is the largest in our solar system?|Jupiter|Saturn|Neptune|Earth|Jupiter has more than twice the mass of all other planets combined.
easy|At sea level, water boils at how many degrees Celsius?|100|90|120|80|The boiling point drops at higher altitude because air pressure is lower.
easy|What force pulls objects towards Earth?|Gravity|Magnetism|Friction|Tension|Gravity acts between all masses. Earth's is simply large enough to notice.
medium|How many bones does a typical adult human have?|206|186|226|306|Babies have closer to 300. Many fuse during growth.
medium|What part of an animal cell contains most of its DNA?|Nucleus|Membrane|Ribosome|Golgi body|A small amount of DNA is also found in the mitochondria.
medium|Which blood cells carry oxygen?|Red blood cells|White blood cells|Platelets|Plasma cells|Red cells contain haemoglobin, which binds oxygen.
medium|What is the hardest natural mineral on the Mohs scale?|Diamond|Quartz|Topaz|Corundum|Diamond scores 10. Corundum, which includes ruby and sapphire, scores 9.
medium|Which planet has the shortest day?|Jupiter|Mars|Venus|Mercury|Jupiter spins once in just under ten hours.
medium|What does a barometer measure?|Air pressure|Humidity|Wind speed|Temperature|Falling pressure often signals approaching bad weather.
hard|What is the SI unit of electrical resistance?|Ohm|Volt|Tesla|Farad|It is named after the German physicist Georg Ohm.
hard|Which element has the atomic number 1?|Hydrogen|Helium|Lithium|Carbon|Its nucleus has a single proton.
hard|Roughly how long does sunlight take to reach Earth?|8 minutes|8 seconds|1 hour|24 hours|Light covers about 150 million km in around 8 minutes and 20 seconds.
hard|What is the study of fungi called?|Mycology|Phycology|Virology|Ornithology|Phycology is the study of algae.''',
  'geography': '''
easy|What is the capital of Canada?|Ottawa|Toronto|Vancouver|Montreal|Toronto is the largest city, but Ottawa is the capital.
easy|Which is the largest ocean?|Pacific|Atlantic|Indian|Arctic|The Pacific covers about a third of Earth's surface.
easy|Which river flows through Cairo?|Nile|Niger|Congo|Tigris|The Nile reaches the Mediterranean north of Cairo.
easy|Which country is home to Kyoto?|Japan|China|South Korea|Thailand|Kyoto was Japan's imperial capital for more than a thousand years.
easy|On which continent is Egypt mostly located?|Africa|Asia|Europe|South America|The Sinai Peninsula is in Asia, the rest is in Africa.
medium|Mount Kilimanjaro is in which country?|Tanzania|Kenya|Uganda|Ethiopia|At 5,895 m it is the highest mountain in Africa.
medium|What is the capital of Australia?|Canberra|Sydney|Melbourne|Perth|Canberra was built as a compromise between Sydney and Melbourne.
medium|Which is the smallest country by area?|Vatican City|Monaco|San Marino|Malta|It covers less than half a square kilometre.
medium|Which desert covers much of Mongolia and northern China?|Gobi|Sahara|Atacama|Kalahari|The Gobi is a cold desert with freezing winters.
medium|Which strait separates Spain from Morocco?|Gibraltar|Bosporus|Hormuz|Malacca|At its narrowest it is about 13 to 14 km wide.
medium|What is the capital of New Zealand?|Wellington|Auckland|Christchurch|Hamilton|Wellington lies at the southern tip of the North Island.
hard|Which country has Astana as its capital?|Kazakhstan|Uzbekistan|Kyrgyzstan|Mongolia|The city was called Nur-Sultan from 2019 to 2022.
hard|Which is the deepest lake in the world?|Baikal|Superior|Tanganyika|Victoria|Lake Baikal in Siberia is more than 1,600 m deep.
hard|Which two countries completely surround Andorra?|France and Spain|Italy and France|Spain and Portugal|France and Switzerland|Andorra lies high in the eastern Pyrenees.
hard|What is the capital of Bhutan?|Thimphu|Kathmandu|Dhaka|Lhasa|Thimphu is famous for having no traffic lights.''',
  'history': '''
easy|In which year did World War II end?|1945|1939|1918|1950|Germany surrendered in May and Japan in September 1945.
easy|Who was the first person to walk on the Moon?|Neil Armstrong|Buzz Aldrin|Yuri Gagarin|John Glenn|Armstrong stepped out on 20 July 1969 (UTC: 21 July).
easy|Which people built the pyramids of Giza?|Egyptians|Romans|Persians|Greeks|The Great Pyramid was built for the pharaoh Khufu.
easy|Which ship sank on its first voyage in 1912?|Titanic|Lusitania|Mayflower|Bismarck|It struck an iceberg in the North Atlantic.
easy|Who was the first president of the United States?|George Washington|Thomas Jefferson|Abraham Lincoln|John Adams|He served from 1789 to 1797.
medium|Which civilisation built Machu Picchu?|Inca|Maya|Aztec|Olmec|It was built in the 15th century in what is now Peru.
medium|The Berlin Wall fell in which year?|1989|1979|1991|1985|The border opened on the night of 9 November 1989.
medium|Who was the first Roman emperor?|Augustus|Julius Caesar|Nero|Trajan|Julius Caesar was dictator, but his heir Augustus became the first emperor.
medium|Which document did King John seal in 1215?|Magna Carta|Bill of Rights|Domesday Book|Act of Union|It established that the king was subject to the law.
medium|In which country did the Renaissance begin?|Italy|France|England|Germany|Florence was its early centre.
medium|Who led India's campaign of non-violent resistance?|Mahatma Gandhi|Jawaharlal Nehru|Subhas Bose|B. R. Ambedkar|The Salt March of 1930 was one of its best-known actions.
hard|In which year did the French Revolution begin?|1789|1776|1804|1815|The Bastille was stormed on 14 July 1789.
hard|Which city was called Constantinople until modern times?|Istanbul|Athens|Ankara|Alexandria|It was the capital of the Byzantine and later the Ottoman Empire.
hard|Who was the first woman to win a Nobel Prize?|Marie Curie|Rosalind Franklin|Ada Lovelace|Lise Meitner|She shared the physics prize in 1903 and won chemistry in 1911.
hard|The Rosetta Stone helped scholars read which script?|Hieroglyphs|Cuneiform|Linear B|Runes|It carries the same text in hieroglyphic, Demotic and Greek.''',
  'arts': '''
easy|Who painted The Starry Night?|Vincent van Gogh|Claude Monet|Pablo Picasso|Paul Cézanne|He painted it in 1889 while staying in an asylum in Saint-Rémy.
easy|Who wrote Romeo and Juliet?|William Shakespeare|Charles Dickens|Jane Austen|Oscar Wilde|The play was written in the 1590s.
easy|Which museum displays the Mona Lisa?|The Louvre|The Prado|The Uffizi|Tate Modern|Leonardo's portrait hangs in Paris.
easy|What is the Japanese art of paper folding called?|Origami|Ikebana|Kabuki|Haiku|Ikebana is flower arranging and kabuki is theatre.
easy|Which colours mix to make green paint?|Blue and yellow|Red and blue|Red and yellow|White and red|Blue and yellow are traditional primary colours in painting.
medium|How many keys does a standard piano have?|88|76|92|61|There are 52 white keys and 36 black keys.
medium|Who composed The Four Seasons?|Antonio Vivaldi|J. S. Bach|W. A. Mozart|G. F. Handel|It is a set of four violin concertos published in 1725.
medium|Who painted the ceiling of the Sistine Chapel?|Michelangelo|Raphael|Leonardo da Vinci|Donatello|He worked on it from 1508 to 1512.
medium|Who wrote Pride and Prejudice?|Jane Austen|Emily Brontë|Mary Shelley|George Eliot|It was published anonymously in 1813.
medium|Which instrument has pipes, pedals and several keyboards?|Organ|Accordion|Harpsichord|Harp|Church organs can have thousands of pipes.
medium|Guernica was painted by which artist?|Pablo Picasso|Salvador Dalí|Joan Miró|Henri Matisse|It responds to the bombing of the Basque town of Guernica in 1937.
hard|Who wrote One Hundred Years of Solitude?|Gabriel García Márquez|Jorge Luis Borges|Isabel Allende|Pablo Neruda|The Colombian author won the Nobel Prize in 1982.
hard|Which movement is Claude Monet associated with?|Impressionism|Cubism|Surrealism|Baroque|The name comes from his painting Impression, Sunrise.
hard|What does the musical term allegro mean?|Fast and lively|Very slow|Very loud|Smooth|Adagio is slow, fortissimo very loud and legato smooth.
hard|Who sculpted The Thinker?|Auguste Rodin|Constantin Brancusi|Gian Lorenzo Bernini|Henry Moore|It was first conceived as part of The Gates of Hell.''',
  'sports': '''
easy|How many players does a football team have on the pitch?|11|9|10|12|Ten outfield players and one goalkeeper.
easy|How many rings are in the Olympic symbol?|5|4|6|7|They stand for five inhabited parts of the world.
easy|In which sport is a shuttlecock used?|Badminton|Squash|Cricket|Lacrosse|It is traditionally made with 16 feathers.
easy|What is a score of zero called in tennis?|Love|Nil|Duck|Blank|A duck is a score of zero in cricket.
easy|How often are the Summer Olympic Games normally held?|Every 4 years|Every 2 years|Every 5 years|Every year|The Tokyo 2020 Games were an exception, held in 2021.
medium|How long is a marathon, to the nearest kilometre?|42 km|38 km|45 km|50 km|The exact distance is 42.195 km.
medium|How many points is a free throw worth in basketball?|1|2|3|4|Shots from open play are worth two or three points.
medium|Which country won the first football World Cup in 1930?|Uruguay|Brazil|Argentina|Italy|Uruguay beat Argentina 4-2 in Montevideo.
medium|What colour jersey does the leader of the Tour de France wear?|Yellow|Green|White|Red|The green jersey is for the points classification.
medium|How many holes are played in a standard round of golf?|18|9|12|21|Major tournaments are played over four rounds.
medium|In judo, which belt colour is worn by most dan-grade holders?|Black|Brown|Blue|Green|High dan grades may wear red-and-white or red belts.
hard|How many events are in a decathlon?|10|7|5|12|The heptathlon has seven events and the modern pentathlon five.
hard|How long is an Olympic swimming pool?|50 metres|25 metres|100 metres|33 metres|Short-course races use a 25-metre pool.
hard|In which sport do teams compete for the Stanley Cup?|Ice hockey|Baseball|Rugby|Sailing|It has been awarded since the 1890s.
hard|What is the highest score with one dart?|60|50|57|100|Treble 20 is worth 60, more than the bullseye at 50.''',
  'technology': '''
easy|How many bits are in a byte?|8|4|16|10|Four bits are sometimes called a nibble.
easy|What does CPU stand for?|Central processing unit|Core power unit|Computer primary unit|Central print utility|It carries out the instructions of a program.
easy|Which language is used to write Flutter apps?|Dart|Swift|Kotlin|Ruby|Dart compiles to native code and to JavaScript.
easy|What does WWW stand for?|World Wide Web|World Web Wide|Wide World Web|Whole World Wired|It was invented at CERN and opened to the public in the early 1990s.
easy|Which key combination usually copies text on Windows?|Ctrl + C|Ctrl + V|Ctrl + X|Ctrl + Z|Ctrl + V pastes, Ctrl + X cuts and Ctrl + Z undoes.
medium|Which number system has base 2?|Binary|Decimal|Octal|Hexadecimal|It uses only the digits 0 and 1.
medium|What does the S in HTTPS stand for?|Secure|Standard|Server|Simple|The connection is encrypted with TLS.
medium|Who proposed the World Wide Web in 1989?|Tim Berners-Lee|Bill Gates|Vint Cerf|Steve Jobs|He was working at CERN near Geneva.
medium|Which data structure works last in, first out?|Stack|Queue|Tree|Graph|A queue works first in, first out.
medium|What does GPS stand for?|Global Positioning System|General Path Service|Geographic Point Scan|Global Phone Signal|Receivers compare time signals from several satellites.
medium|What does RAM stand for?|Random access memory|Read and modify|Rapid array memory|Remote access module|Its contents are lost when the power goes off.
hard|What is the hexadecimal digit F in decimal?|15|16|14|10|Hexadecimal counts 0 to 9, then A to F for 10 to 15.
hard|Who is often called the first computer programmer?|Ada Lovelace|Grace Hopper|Alan Turing|Charles Babbage|In 1843 she published an algorithm for Babbage's Analytical Engine.
hard|Which sorting algorithm repeatedly swaps neighbouring items?|Bubble sort|Merge sort|Heap sort|Radix sort|It is easy to understand but slow on large lists.
hard|Which HTTP status code means Not Found?|404|200|301|500|200 means success, 301 a permanent redirect and 500 a server error.''',
};
