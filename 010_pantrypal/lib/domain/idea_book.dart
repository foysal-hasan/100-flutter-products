import 'idea.dart';

/// `# id|title|artwork|minutes|main ingredients|basics`, then one step per
/// line.
const _table = '''
# frittata|Clear-the-fridge frittata|pan|20|egg,spinach,cheddar,feta,tomato,onion,peas|Oil, salt, pepper
Soften any vegetables in an oven-safe pan.
Beat the eggs with salt, pour over and cook gently for five minutes.
Top with cheese and grill until puffed and golden.
# soup|Whatever-you-have soup|soup|30|carrot,onion,tomato,chickpea,spinach,peas|Stock, oil, garlic
Sweat the chopped vegetables with garlic for ten minutes.
Cover with stock and simmer until soft.
Blend half of it, season well, and stir in greens at the end.
# pancakes|Banana pancakes|stack|15|banana,egg,oat,milk|Butter, cinnamon
Mash the bananas with the eggs, oats and a splash of milk.
Fry small spoonfuls in butter, two minutes per side.
Eat with yoghurt or berries.
# bake|Creamy pasta bake|pan|35|penne,milk,cheddar,spinach,tomato,chicken|Flour, butter, mustard
Boil the pasta two minutes less than the packet says.
Whisk flour into melted butter, add milk and most of the cheese.
Fold everything together, top with cheese and bake at 200 C for 20 minutes.
# curry|Quick chickpea curry|soup|25|chickpea,tomato,spinach,onion,rice,yoghurt|Curry powder, oil
Fry the onion with curry powder until it smells good.
Add chickpeas and tomatoes and simmer for fifteen minutes.
Stir in spinach and serve on rice with yoghurt.
# toast|Loaded toast|toast|10|sourdough,egg,feta,tomato,spinach,cheddar|Oil, chilli flakes
Toast thick slices in a dry pan.
Pile on tomatoes, greens and cheese.
Finish with a fried egg and chilli.
# smoothie|Green breakfast smoothie|glass|5|spinach,banana,berries,yoghurt,milk,apple,juice|Honey
Put everything in a blender, greens first.
Blend for a full minute until there are no flecks.
Freeze what you do not drink as ice lollies.
# rice|Egg fried rice|bowl|15|rice,egg,peas,carrot,onion,chicken|Soy sauce, oil
Cook the rice ahead, or use yesterday's.
Fry the vegetables hard and fast, push aside and scramble the eggs.
Add rice and soy sauce and leave it alone until it catches.
# crumble|Fruit crumble|pan|40|apple,berries,banana,butter,oat,flour|Sugar, cinnamon
Slice the fruit into a dish with a little sugar.
Rub butter into flour and oats until it looks like gravel.
Bake at 190 C until it bubbles at the edges.
# salmon|Lemon salmon tray|plate|25|salmon,lemon,carrot,spinach|Oil, salt, pepper
Roast sliced carrots at 210 C for ten minutes.
Add the salmon and lemon slices and roast ten more.
Wilt the spinach on the hot tray for a minute.
''';

final List<Idea> ideaBook = [
  for (final block in _table.trim().split('\n# '))
    _parse(block.replaceFirst('# ', '').split('\n')),
];

Idea _parse(List<String> lines) {
  final c = lines.first.split('|');
  return Idea(
    id: c[0],
    title: c[1],
    art: c[2],
    minutes: int.parse(c[3]),
    uses: c[4].split(','),
    alsoNeeds: c[5],
    steps: lines.skip(1).toList(),
  );
}
