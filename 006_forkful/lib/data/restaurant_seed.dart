import 'package:forkful/core/core.dart';

import 'menu_seed.dart';

/// Fictional restaurants. The first line of each entry reads
/// `id|name|cuisine|rating|ratings|minutes|km|price tier|delivery cents|
/// minimum cents|opens|closes|colour|about|street`; dishes follow, one per line.
final List<Json> restaurantSeed = [
  _place('''
r1|Ember & Bun|Burgers|4.8|1240|25|1.2|2|249|1200|11|23|C8452D|Oak-fired burgers from a two-person kitchen on the quay. Buns baked every morning.|8 Quay Lane
Smoky Ember Burger|Oak-smoked beef, aged cheddar, burnt onion jam and pickles|1350|Burgers|burger|780|hp
Crispy Hen Bun|Buttermilk chicken, fermented chilli and cabbage slaw|1250|Burgers|burger|720|hp
Halloumi Stack|Grilled halloumi, roast pepper and basil mayo|1175|Burgers|burger|640|v
Black Bean Smash|Double black bean patty, avocado and lime|1150|Burgers|burger|590|V
Rosemary Fries|Twice cooked with sea salt|450|Sides|fries|380|Vgp
Charred Corn Salad|Lime, coriander and chilli|550|Sides|salad|240|Vg
Salted Caramel Slice|Brown butter biscuit base|625|Desserts|cake|460|v
Yuzu Lemonade|Sparkling and lightly sweet|375|Drinks|drink|90|Vg'''),
  _place('''
r2|Napoli Corner|Pizza|4.7|2105|30|1.8|2|199|1000|12|23|2F7D4F|Sourdough pizza proved for 48 hours and baked in a wood oven at 450 degrees.|21 Mercer Row
Margherita|San Marzano tomato, fior di latte and basil|1150|Pizza|pizza|820|vp
Spicy Salami|Fennel salami, nduja and hot honey|1395|Pizza|pizza|980|p
Truffle Mushroom|Roast mushrooms, taleggio and truffle oil|1450|Pizza|pizza|910|v
Marinara Verde|Tomato, garlic, oregano and green olives|995|Pizza|pizza|690|V
Burrata Plate|Heritage tomato and basil oil|975|Starters|salad|410|vg
Garlic Dough Balls|Eight pieces with herb butter|595|Starters|bao|520|v
Tiramisu|Espresso soaked, dusted with cocoa|650|Desserts|cake|430|vp
Blood Orange Soda|Bottled in Sicily style|350|Drinks|drink|120|Vg'''),
  _place('''
r3|Koi Kitchen|Japanese|4.9|1876|35|2.4|3|349|1500|12|22|28527A|Slow broths, precise rice and a short menu that changes with the fish market.|3 Lantern Court
Salmon Donburi|Seared salmon, sushi rice, pickled ginger and sesame|1650|Bowls|bowl|640|p
Tonkotsu Ramen|Eighteen-hour pork broth, chashu and marinated egg|1575|Noodles|ramen|860|p
Miso Vegetable Ramen|Red miso, corn, bok choy and tofu|1425|Noodles|ramen|620|V
Chicken Katsu Curry|Panko chicken with fruity curry sauce|1495|Curry|curry|890|h
Pork Gyoza|Six pan-fried dumplings|750|Small plates|bao|330|
Edamame|Smoked salt and lemon|525|Small plates|salad|180|Vg
Matcha Cheesecake|Black sesame crust|725|Desserts|cake|410|v
Iced Hojicha|Roasted green tea|395|Drinks|drink|40|Vg'''),
  _place('''
r4|Saffron Lane|Indian|4.6|1532|40|3.1|2|299|1500|16|23|D4801F|Family recipes from Lucknow, cooked slowly with whole spices ground in house.|55 Saffron Lane
Butter Chicken|Tandoori chicken in tomato, butter and fenugreek|1495|Curries|curry|760|ghp
Paneer Tikka Masala|Charred paneer, onion and warm spice|1375|Curries|curry|690|vg
Lamb Biryani|Layered basmati, saffron and slow lamb|1625|Rice|curry|880|ghp
Chana Masala|Chickpeas, amchur and ginger|1125|Curries|curry|480|Vg
Onion Bhaji|Crisp, with tamarind dip|575|Starters|bao|310|V
Kachumber Salad|Cucumber, tomato and mint|450|Starters|salad|90|Vg
Mango Lassi|Alphonso mango and yoghurt|425|Drinks|drink|210|vg'''),
  _place('''
r5|Verde Bowls|Healthy|4.5|968|20|0.9|2|149|1000|9|21|5B9A3C|Grain bowls and greens, built to be good three hours later at your desk.|14 Orchard Street
Harvest Bowl|Roast squash, kale, apple and pumpkin seeds|1250|Bowls|bowl|520|Vgp
Citrus Quinoa|Orange, fennel, feta and dill|1175|Bowls|bowl|460|vg
Tahini Greens|Broccoli, edamame and lemon tahini|1195|Bowls|bowl|430|Vg
Teriyaki Chicken Bowl|Pickled carrot, sesame and spring onion|1350|Bowls|bowl|610|p
Beetroot Hummus|Seeded crackers|575|Sides|salad|260|V
Green Juice|Apple, celery, spinach and ginger|550|Drinks|drink|110|Vg
Raw Cacao Slice|Dates, almond and sea salt|475|Desserts|cake|290|Vg'''),
  _place('''
r6|Taqueria Luna|Mexican|4.7|1389|25|1.5|1|229|1000|12|2|B23A67|Late-night tacos on corn tortillas pressed to order. Open until two.|9 Luna Yard
Birria Tacos|Three beef tacos with consomme for dipping|1295|Tacos|taco|740|gp
Carnitas Tacos|Slow pork, pickled onion and coriander|1195|Tacos|taco|690|g
Mushroom Al Pastor|Achiote mushrooms and pineapple|1095|Tacos|taco|480|Vgp
Street Corn Bowl|Grilled corn, cotija, chilli and lime|1050|Bowls|bowl|520|vg
Loaded Nachos|Black beans, queso and jalapeno|895|Sides|fries|810|v
Churros|Cinnamon sugar and dark chocolate|595|Desserts|fries|450|v
Hibiscus Agua Fresca|Tart, cold and very pink|375|Drinks|drink|80|Vg'''),
  _place('''
r7|Bao Bureau|Asian|4.4|742|30|2.0|1|279|1200|11|22|8C4A9E|Fluffy bao, hand-folded dumplings and noodles with real wok breath.|40 Paper Street
Pork Belly Bao|Two buns, hoisin and crushed peanut|1050|Bao|bao|620|p
Crispy Tofu Bao|Two buns, sweet chilli and slaw|950|Bao|bao|510|V
Sesame Noodles|Cold noodles, cucumber and chilli oil|1125|Noodles|ramen|640|Vp
Chilli Dumplings|Eight prawn dumplings in red oil|995|Small plates|bao|420|
Smacked Cucumber|Black vinegar and garlic|525|Small plates|salad|90|V
Egg Custard Tart|Two warm tarts|450|Desserts|cake|320|v
Oolong Milk Tea|With brown sugar pearls|495|Drinks|drink|280|vg'''),
  _place('''
r8|Smash Theory|Burgers|4.3|1658|20|0.7|1|199|800|11|1|9A5B2C|Thin patties, crisp edges, American cheese. Nothing else to explain.|2 Foundry Walk
Double Smash|Two patties, cheese, pickles and burger sauce|1095|Burgers|burger|810|hp
Blue Cheese Smash|Blue cheese, crispy onion and rocket|1195|Burgers|burger|860|
Bean Smash|Kidney bean patty and smoked paprika mayo|995|Burgers|burger|540|v
Loaded Fries|Cheese sauce, jalapeno and crispy onion|695|Sides|fries|690|vp
Plain Fries|Skin on|375|Sides|fries|340|Vg
Cookie Shake|Vanilla ice cream and cookie crumb|625|Drinks|drink|580|v'''),
  _place('''
r9|Forno Rosso|Pizza|4.5|1104|35|2.7|2|249|1200|17|23|A93226|Roman-style thin crust by the red oven. Dinner only.|77 Vine Terrace
Quattro Formaggi|Mozzarella, gorgonzola, taleggio and pecorino|1475|Pizza|pizza|1010|vp
Diavola|Spicy salami, chilli and red onion|1425|Pizza|pizza|960|p
Garden Veg|Courgette, pepper, artichoke and pesto|1325|Pizza|pizza|780|v
Rocket and Parmesan|Lemon dressing|650|Sides|salad|190|vg
Panna Cotta|Vanilla with raspberry|595|Desserts|cake|350|g
Limonata|Amalfi-style lemon|350|Drinks|drink|110|Vg'''),
  _place('''
r10|Olive Grove|Mediterranean|4.8|1290|25|1.6|2|219|1200|11|22|4C8C7D|Charcoal grill, warm flatbread and mezze made for sharing.|18 Grove Hill
Falafel Plate|Herb falafel, hummus, pickles and flatbread|1250|Plates|plate|680|Vp
Chicken Souvlaki|Two skewers, tzatziki and lemon potatoes|1475|Plates|plate|740|hp
Lamb Kofta|Smoked yoghurt and pomegranate|1595|Plates|plate|790|gh
Mezze Box|Five dips, olives and warm bread for two|1850|Sharing|bowl|980|v
Greek Salad|Barrel-aged feta and oregano|795|Sides|salad|310|vg
Baklava|Pistachio and orange blossom|550|Desserts|cake|380|v
Mint Lemonade|Blended with ice|395|Drinks|drink|100|Vg'''),
  _place('''
r11|Seoul Signal|Korean|4.6|874|30|2.2|2|259|1200|12|23|D1495B|Double-fried chicken and stone-bowl bibimbap from a third-generation cook.|61 Signal Road
Gochujang Chicken|Double fried, sticky and hot, with pickled radish|1450|Chicken|plate|890|p
Beef Bibimbap|Marinated beef, vegetables and fried egg|1525|Rice|bowl|720|p
Tofu Bibimbap|Crisp tofu, sesame spinach and mushroom|1395|Rice|bowl|610|v
Kimchi Ramyun|Spicy noodle soup with spring onion|1295|Noodles|ramen|640|
House Kimchi|Fermented for three weeks|425|Sides|salad|60|g
Citron Tea|Hot or iced|375|Drinks|drink|120|Vg'''),
  _place('''
r12|Morning Ritual|Breakfast|4.7|2230|20|1.1|2|199|900|7|15|E0A030|Breakfast until three. Eggs, pancakes and good coffee, delivered hot.|5 Harbour Street
Ricotta Pancakes|Blueberries, maple and lemon|1195|Breakfast|cake|690|vp
Shakshuka|Baked eggs, peppers, feta and sourdough|1250|Breakfast|curry|540|vp
Avocado Toast|Chilli, seeds and poached egg|1095|Breakfast|plate|480|v
Granola Bowl|Coconut yoghurt and berries|895|Breakfast|bowl|420|V
Orange Juice|Squeezed this morning|450|Drinks|drink|130|Vg'''),
  _place('''
r13|Golden Hour Grill|Mediterranean|4.2|418|45|4.3|3|399|2000|17|24|B7791F|Whole fish and big cuts over charcoal, packed so they arrive the way we plate them.|101 Lighthouse Road
Charcoal Sea Bass|Whole fish, fennel and salsa verde|2450|Grill|plate|620|gp
Flat Iron Steak|Herb butter and grilled onion|2350|Grill|plate|780|gx
Charred Cauliflower|Tahini, dates and almond|1595|Grill|plate|460|Vg
Hand-cut Chips|Beef dripping, malt salt|595|Sides|fries|480|g
Olive Oil Cake|Citrus syrup|695|Desserts|cake|420|v'''),
  _place('''
r14|Slurp Society|Asian|4.5|1011|25|1.4|1|199|1000|11|24|3C6E91|One long counter, twelve noodle soups. The queue outside is optional now.|33 Paper Street
Beef Pho|Star anise broth, rare beef and herbs|1250|Noodles|ramen|560|gp
Tom Yum Noodles|Prawn, lemongrass and lime leaf|1325|Noodles|ramen|540|
Dan Dan Noodles|Sesame, chilli oil and minced pork|1195|Noodles|ramen|780|p
Tofu Laksa|Coconut curry broth and puffed tofu|1225|Noodles|ramen|670|V
Summer Rolls|Four rolls with peanut dip|695|Small plates|bao|240|Vg
Iced Lemon Tea|Strong and sour|350|Drinks|drink|90|Vg'''),
];

Json _place(String table) {
  final split = table.indexOf('\n');
  final c = table.substring(0, split).split('|');
  return {
    'id': c[0],
    'name': c[1],
    'cuisine': c[2],
    'rating': double.parse(c[3]),
    'ratingCount': int.parse(c[4]),
    'minutes': int.parse(c[5]),
    'distanceKm': double.parse(c[6]),
    'priceTier': int.parse(c[7]),
    'deliveryFee': int.parse(c[8]),
    'minOrder': int.parse(c[9]),
    'opensAt': int.parse(c[10]) * 60,
    'closesAt': int.parse(c[11]) * 60,
    'color': int.parse('FF${c[12]}', radix: 16),
    'about': c[13],
    'street': c[14],
    'favourite': const {'r3', 'r6', 'r10'}.contains(c[0]),
    'menu': buildMenu(c[0], table.substring(split + 1)),
  };
}
