/// Course texts use a small line format:
/// `# title | minutes` starts a lesson, `p:`, `key:`, `ex:`, `tip:` and
/// `code:` add blocks, `?` adds the lesson check and `!` a quiz question,
/// both as `question | right | wrong | wrong | explanation`.
const watercolour = '''
# Paper, paint and water | 6
p: Watercolour is transparent. The white of the paper shines through the paint, so light areas are paper you leave alone rather than white paint you add.
p: Heavy cotton paper of about 300 g/m² stays flatter when wet. Thinner sheets buckle, and puddles collect in the valleys.
key: Plan your lights first. Once paper is covered, its white is hard to get back.
ex: Painting a white mug, you would paint the shadow side and the background, and leave the mug itself mostly untouched.
tip: Keep two jars of water: one to rinse the brush and one to stay clean for mixing.
? How do you usually keep an area white in watercolour? | Leave the paper unpainted | Paint it white last | Use thicker paper | The paper itself is the brightest white you have.
# Wet on wet | 7
p: Wet on wet means putting paint on paper that is already damp. The colour spreads and its edges turn soft, which suits skies, mist and distant hills.
p: How far it travels depends on how wet the paper is. A glossy puddle carries paint everywhere. A dull sheen, just before drying, gives you more control.
key: Soft edges come from damp paper, hard edges from dry paper.
ex: Wet the sky with clean water, wait until the shine fades, then touch in blue from the top and let it drift down.
tip: If a spot dries while its neighbour is still wet, water can push the pigment back and leave a cauliflower-shaped mark. Work evenly or let everything dry.
? Which edges do you get on damp paper? | Soft ones | Hard ones | None at all | Water carries the pigment outwards, so edges blur.
# Glazing | 6
p: A glaze is a thin, transparent layer over dry paint. Because light passes through both layers, the colours mix in the eye and gain depth.
p: Yellow glazed with blue looks green, but livelier than the same green mixed on the palette.
key: Let every layer dry completely before the next one.
ex: Glaze a pale violet over the shaded side of an orange. The fruit turns round without any black.
tip: Touch the paper with the back of your hand. If it feels cool, it is still damp.
? When is it time to add a glaze? | When the first layer is dry | While the paper is wet | Before any other paint | A damp layer would lift and turn muddy.
# Lifting and correcting | 5
p: Lifting removes pigment with a damp brush, a sponge or paper tissue. It softens an edge, brings back a highlight or rescues a mistake.
p: Some pigments stain the paper and never leave completely. Others sit on the surface and lift easily. Test a new colour on scrap paper.
key: Blot, do not scrub. Rubbing damages the surface and later washes turn blotchy.
ex: Press a dry tissue into a wet blue sky to form clouds.
? What protects the paper while lifting? | Blotting gently | Scrubbing hard | Using hot water | Scrubbing roughens the fibres.
! What gives watercolour its glow? | Light reflected from the paper | White paint | Varnish | The paint film is transparent.
! What suits a misty background best? | Wet on wet | Dry brush | Masking fluid | Damp paper gives soft edges.
! Why can a glaze turn muddy? | The layer below was still wet | The paint was too thin | The paper was too heavy | Wet layers mix instead of stacking.
! What happens when thin paper gets very wet? | It buckles | It shrinks for good | It turns transparent | Fibres swell unevenly.
''';

const typography = '''
# Hierarchy | 6
p: Readers scan before they read. Hierarchy tells them where to start, what belongs together and what can wait.
p: Size is only one tool. Weight, colour, position and space can separate levels too, often more quietly.
key: Change one or two things at a time. A heading that is bigger, bolder, coloured and underlined shouts.
ex: A calendar entry: the title in semibold, the time in regular, the location in the same size but a softer grey.
tip: Squint at your layout. Whatever you still notice is the top of your hierarchy.
? What should a good hierarchy make obvious first? | Where to start reading | How many fonts you own | The author's name | Order of importance is its whole purpose.
# Choosing and pairing typefaces | 7
p: Pick the text face first, because people spend most of their time with it. Look for clear differences between I, l and 1 and for the weights you will need.
p: A second typeface needs a reason. Pair by contrast: a sturdy serif for headings with a plain sans serif for text works because each has a role.
key: Two similar typefaces look like a mistake. One family in several weights is a safe start.
ex: A magazine might use one serif for headlines and pull quotes, and one sans serif for captions and tables.
? Which pairing tends to work? | Two clearly different faces with clear roles | Two nearly identical sans serifs | A new face for every heading level | Contrast makes the choice look intended.
# Line length and spacing | 6
p: Lines of roughly 45 to 75 characters are comfortable for longer texts. On longer lines the eye loses its place when it jumps back.
p: Line height grows with line length. Around 1.4 to 1.6 times the text size is a common range for body text. Large headings need less.
key: Space groups things. Put a heading closer to the text it introduces than to the text above it.
code: body   16 / 24
code: title  28 / 34
tip: On a phone, side margins of 16 to 24 pixels keep text away from the edge without wasting room.
? Where should a heading sit? | Closer to its own text | Exactly in the middle | Closer to the text above | Nearness signals that things belong together.
! Which tool does not create hierarchy? | Random colour changes | Weight | Size | Without a system, colour is only noise.
! Which line length is comfortable for body text? | About 60 characters | About 15 characters | About 150 characters | 45 to 75 is the usual advice.
! What does large text need compared with small text? | Relatively less line height | More line height | No line height | Big letters already bring their own space.
! Which typeface should you choose first? | The one for body text | The one for the logo | The one for buttons | It carries most of the reading.
''';

const photography = '''
# Reading the light | 6
p: Before you raise the camera, look at the shadows. They show where the light comes from and how hard it is.
p: A small or distant source, such as the midday sun, draws sharp shadows. A large source, such as an overcast sky or a wide window, wraps around the subject.
key: Soft light comes from a source that is large compared with the subject.
ex: For a portrait at noon, step into open shade beside a building. The bright sky turns into a big, gentle light.
tip: In the hour after sunrise and before sunset the sun is low and warm, and shadows stretch across the ground.
? Which light is softest? | An overcast sky | Midday sun | A bare light bulb | The whole sky acts as one large source.
# Exposure | 8
p: Three settings decide how bright a photo is. Aperture is the size of the opening, shutter speed is how long it stays open, and ISO is how strongly the signal is amplified.
p: Each has a side effect. A wide aperture blurs the background. A slow shutter blurs movement. A high ISO adds noise.
key: Choose the side effect you want first, then balance the brightness with the other two.
ex: Children running in a garden: start with a fast shutter of 1/1000 s, open the aperture, and raise ISO only if it is still too dark.
code: f/2.8   blurred background
code: f/11    much of the scene sharp
tip: Smaller f-numbers mean larger openings.
? What does a slow shutter speed show? | Movement as blur | More noise | A sharper background | Anything that moves while the shutter is open leaves a trail.
# Framing | 5
p: A photo gets stronger when you remove things. Check the edges of the frame for bags, poles and bright spots that steal attention.
p: Placing the subject off-centre, for example on a third, leaves room for a gaze or a movement to lead into.
key: Move your feet before you zoom. A new position changes the background, not just the size.
ex: Crouch to a child's eye level and the cluttered floor disappears behind them.
? What should you check before pressing the shutter? | The edges of the frame | The battery | The file format | Distractions usually hide at the borders.
! Which setting mainly controls background blur? | Aperture | ISO | White balance | A wide opening gives a shallow depth of field.
! Which f-number lets in the most light? | f/2 | f/8 | f/16 | Smaller numbers are larger openings.
! What makes shadows hard? | A small light source | A large light source | A low ISO | Small sources cast sharp edges.
! What is the cost of a very high ISO? | Noise | Motion blur | A tilted horizon | Amplifying the signal amplifies noise too.
''';
