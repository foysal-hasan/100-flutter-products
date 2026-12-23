import 'package:tuneloft/core/core.dart';

/// Original lyrics by song title. A blank line is an instrumental break.
const _lyrics = {
  'Paper Moons': '''
We cut the moon from yesterday's news
Hung it on thread above the stairs
You said the real one never moves
But this one turns when someone cares

Paper moons, paper moons
Lighting up our rented rooms
We don't need the sky to shine
You bring yours and I'll bring mine

There's a word on the darker side
Half a headline, upside down
Something found and something wide
Something lost outside of town

Paper moons, paper moons
Folding into afternoons
When the morning comes to call
Leave them hanging in the hall''',
  'Low Lantern': '''
Low lantern on the water
Nobody rowing it home
I counted seven windows
And every one had a stone

Keep it low, keep it low
So the big ships never know
There's a small light down below
Keep it low

My sister sang the harbour
I sang the rope and the chain
The echo learned our names
And said them back in the rain''',
  'Bus 49': '''
Six oh five and the doors fold wide
Same green coat on the left-hand side
She's got a cake in a cardboard box
He's got odd socks, he's got odd socks

Bus forty-nine, take your time
Every red light's a friend of mine
If you're running I will wait
Better a minute, better a minute late

Rain on Mill Road, sun on the hill
Somebody's crying, everyone's still
Somebody's hand finds somebody's sleeve
Nobody gets up, nobody leaves

Bus forty-nine, end of the line
Tell your mother I said you were fine''',
  'Concrete Bloom': '''
There's a crack by the depot wall
Where the rain likes to stay
Something green about two inches tall
Didn't ask, grew anyway

Concrete bloom
Didn't need no room
Give it one good afternoon
Concrete bloom

They poured the street in seventy-three
Said nothing here would grow
Well, you should've told the seed
'Cause the seed don't know''',
  'Ferry': '''
The ferry goes at ten to nine
With half the island's bread
And letters in a canvas bag
For the living and the dead

Oh, carry me over
Slowly, slowly over
There's no one on the other side
But the other side is mine

My grandfather would stand up here
And never hold the rail
He said the sea is just a road
That hasn't got the mail''',
  'Slow Fireworks': '''
You light them one by one by one
And count them on your hand
The whole town leaving when it's done
And us still on the sand

Slow fireworks
Falling like they mean it
Slow fireworks
You nearly didn't see it

Green for the year we didn't talk
Gold for the year we did
White for the long way home we walked
And everything we hid''',
  'Second Sun': '''
Wake up, wake up, there's two of them now
One for the morning, one for the crowd
Mama put a chair in the middle of the street
Everybody's shoes have forgotten their feet

Second sun, second sun
Day is over, day's begun
If you've only danced to one
Come and meet the second sun''',
};

/// Spreads the lines of [title] over the song, leaving an intro and an outro.
List<Json> timedLyrics(String title, int seconds) {
  final text = _lyrics[title];
  if (text == null) return const [];
  final lines = text.split('\n');
  const introMs = 9000;
  final step = (seconds * 1000 - introMs - 12000) ~/ lines.length;
  return [
    for (final (i, line) in lines.indexed)
      if (line.isNotEmpty) {'ms': introMs + step * i, 'text': line},
  ];
}
