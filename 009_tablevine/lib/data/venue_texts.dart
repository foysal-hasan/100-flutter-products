/// One block per venue. The header reads `# id|name|cuisine|area|price level|
/// rating|reviews|colour|scene|closed weekdays|lunch|deposit cents|
/// free cancel hours|chef|dress code`, followed by the description,
/// `@ area|in or out|table seats`, `> course|dish|detail|cents` and
/// `* author|stars|days ago|text`.
const venueTexts = '''
# v1|Maison Alder|French|Old Quarter|4|4.9|812|6B2338|bistro|1,2|n|4000|48|Camille Aubert|Smart
Candlelit bistro cooking with a cellar of small growers. The menu changes when the market does, the butter never does.
@ Dining room|in|2,2,2,4,4,6
@ Wine cellar|in|4,6
> To start|Leek vinaigrette|Hazelnut and smoked egg yolk|1900
> To start|Pike quenelle|Crayfish sauce|2400
> Main|Duck for two|Honey, lavender and turnips|7800
> Main|Turbot|Champagne butter, one potato|4600
> To finish|Tarte tatin|Baked to order, takes thirty minutes|1700
* Helena Marsh|5|4|The kind of evening you measure others against. Order the duck.
* Rafael Costa|5|11|They remembered our anniversary and never made a fuss of it.
* Ingrid Solberg|4|26|Superb food. The cellar table is lovely but a little cool, bring a jacket.
# v2|Osteria Filo|Italian|Riverside|2|4.7|1430|8A5A2B|arch|1|y|0|0|Luca Marin|Casual
Hand-rolled pasta and a daily changing blackboard. No printed menu, no foam, no hurry.
@ Dining room|in|2,2,2,2,4,4,4,6,8
@ River terrace|out|2,2,4,4
> To start|Burrata|Grilled peach and basil|1400
> Main|Tagliatelle al ragu|Six hours, three meats|1900
> Main|Ravioli of the day|Ask, it is always a good idea|2100
> Main|Whole sea bream|Lemon leaves, for two|4200
> To finish|Tiramisu|From the big dish|950
* Owen Tran|5|2|Sat by the pass and watched them roll pasta for an hour. Free theatre.
* Beatriz Lima|4|9|Loud on Fridays in the best way.
* Karl Winther|5|17|The ravioli had chestnut in it and I still think about it.
# v3|Kintsu|Japanese|Lantern Row|4|4.9|388|2E3E50|counter|7,1|n|6000|72|Haruka Ito|Smart casual
Twelve seats around a charcoal counter. One menu, one sitting, and a chef who explains exactly as much as you want.
@ Counter|in|2,2,2,2,4
> Omakase|Eleven courses|Whatever the morning brought|14500
> Drinks|Sake pairing|Five pours|6500
> Drinks|Tea pairing|Cold brewed and roasted|4500
* Simone Achterberg|5|6|The eel. Just the eel. Everything else was merely perfect.
* Dev Malhotra|5|20|Quiet, warm and precise. Go hungry.
# v4|The Salt Room|Seafood|Harbour|3|4.6|964|1F6673|harbour|1|y|2000|24|Marcus Teale|Smart casual
Day-boat fish grilled whole over embers, with the harbour lights for company.
@ Dining room|in|2,2,4,4,4,6,8
@ Quay|out|2,2,2,4
> To start|Oysters|Half a dozen, shallot vinegar|2100
> To start|Smoked eel toast|Horseradish and apple|1600
> Main|Whole plaice|Brown shrimp butter|3400
> Main|Monkfish tail|Red wine and bacon|3600
> To finish|Sea salt caramel tart|Creme fraiche|1100
* Nora Whitfield|5|3|Ask for the window. Order the plaice. Say nothing.
* Tobias Reyes|4|14|Great fish, slow bar. We had nowhere to be.
* Aisha Bello|4|30|Lovely on the quay until about nine, then you want a blanket. They have blankets.
# v5|Casa Peral|Spanish|Old Quarter|2|4.5|1187|B3502F|bistro|2|y|0|0|Ines Peral|Casual
Loud, late and built for sharing. The tortilla runs out by nine and nobody apologises.
@ Bar|in|2,2,2,2
@ Long tables|in|4,4,6,8,10
> To share|Tortilla|Soft in the middle|1100
> To share|Charred octopus|Paprika and potato|1900
> To share|Iberico ham|Cut while you watch|2400
> Main|Rice with rabbit|For two, forty minutes|3800
> To finish|Burnt cheesecake|One slice is never enough|900
* Julien Prat|5|5|Came for one drink. Left at midnight.
* Mona Lindgren|4|12|Bring friends, order everything, sort it out later.
# v6|Fern & Field|Vegetarian|Garden District|3|4.8|706|3F6B45|greenhouse|1,2|y|2500|24|Tess Okonjo|Casual
A greenhouse dining room led by its own farm. Nothing on the plate travelled further than you did.
@ Greenhouse|in|2,2,2,4,4,6
@ Kitchen garden|out|2,4,4
> To start|Salt-baked beetroot|Walnut and sour cherry|1400
> Main|Hen of the woods|Barley, egg yolk and thyme|2600
> Main|Celeriac steak|Green peppercorn sauce|2400
> To finish|Bay leaf ice cream|Warm plum cake|1100
* Priya Desai|5|7|My steak-loving father asked for the recipe. Twice.
* Leon Fischer|5|19|Dinner between tomato vines while it rained on the glass. Magic.
# v7|Bombay Verandah|Indian|Riverside|2|4.6|1522|C27A1E|arch||y|0|0|Anil Kapadia|Casual
Coastal curries and copper-pot biryani, served under slow fans.
@ Verandah|out|2,2,4,4,6
@ Dining room|in|2,4,4,6,8,12
> To start|Crab puff|Coconut and curry leaf|1300
> Main|Fish moilee|Turmeric, ginger, coconut milk|2300
> Main|Lamb biryani|Sealed pot, opened at the table|2500
> To finish|Pistachio kulfi|Rose and sea salt|800
* Grace Adeleke|5|1|They crack the biryani open in front of you and the whole room turns around.
* Yannick Moreau|4|15|Properly spiced, kindly served.
# v8|Smoke Ledger|Grill|Foundry|3|4.4|893|4A3A36|bistro|1|n|2000|24|Dale Whitcombe|Smart casual
Dry-aged cuts and a serious martini list in an old counting house.
@ Main floor|in|2,2,4,4,4,6,8
@ Booths|in|4,4,6
> To start|Bone marrow|Parsley salad and toast|1500
> Main|Rib steak|Forty days, for two|9200
> Main|Charred cabbage|Anchovy and breadcrumbs|1900
> To finish|Whisky sour jelly|With cream|900
* Victor Hale|4|8|Booth, martini, rib steak. In that order.
* Jemima Clarke|4|22|Even the cabbage is worth the trip.
# v9|Petit Orage|French|Harbour|3|4.7|541|54407A|harbour|1|n|0|12|Margaux Lenoir|Casual
Natural wine, oysters and a zinc bar that seats exactly as many as it should.
@ Zinc bar|in|2,2,2,2
@ Back room|in|2,4,4,6
> To share|Comte puffs|A dozen, still hot|1200
> To share|Mussels|Cider and leeks|1900
> Main|Steak tartare|Cut by hand, with chips|2500
> To finish|Chocolate mousse|Served from the bowl|900
* Clement Vidal|5|10|The cheese puffs arrive faster than you can say what you wanted.
* Saoirse Doyle|4|24|Trust them on the wine.
# v10|Meze Hour|Lebanese|Foundry|1|4.5|1660|9B6B3D|arch||y|0|0|Rana Khoury|Casual
Warm bread, charred aubergine and long tables. Sit where there is space.
@ Hall|in|2,2,4,4,6,8,12
@ Courtyard|out|2,4,4,6
> To share|Hummus with lamb|Pine nuts and butter|1100
> To share|Smoky aubergine|Pomegranate|900
> Main|Mixed grill|Garlic sauce, pickles|2200
> To finish|Knafeh|Hot, stretchy, sweet|800
* Elif Aydin|5|3|Fed eight of us for the price of two elsewhere.
* Hugo Barlow|4|18|The bread alone.
# v11|Tern|Nordic|Harbour|4|4.8|274|3B5B7A|harbour|1,2,3|n|5000|72|Sanna Lehto|Smart
Nine tables, a wood stove and the shortest days of the year on a plate.
@ Dining room|in|2,2,2,4,4,6
> Tasting|Eight courses|Sea, field, smoke|12000
> Drinks|Juice pairing|Fermented and wild|4800
* Astrid Nygaard|5|13|A plate of burnt onions made me emotional.
* Paul Renner|5|33|The bread course is a course for a reason.
# v12|Good Fortune Club|Chinese|Lantern Row|2|4.6|1098|A62B2B|counter|2|y|0|0|Mei Zhang|Casual
Dim sum until four, roast duck until late, round tables always.
@ Main hall|in|2,2,4,4,6,8,10,12
> To share|Prawn dumplings|Four, translucent|900
> To share|Turnip cake|Crisp edges|800
> Main|Roast duck|Half or whole, from 18:00|3600
> To finish|Egg tarts|Two, warm|600
* Winnie Lau|5|6|Better than my aunt's. Do not tell my aunt.
* Marek Dvorak|4|16|Get the round table and spin everything towards you.
''';
