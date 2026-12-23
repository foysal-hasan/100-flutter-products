import '../domain/map_layout.dart';

/// Compact description of a seeded map. `@+3` is a due date in three days.
typedef SeedMap = ({
  String id,
  String folder,
  bool favourite,
  MapLayout layout,
  int? deletedDaysAgo,
  String outline,
});

SeedMap _map(
  String id,
  String folder,
  String outline, {
  bool favourite = false,
  MapLayout layout = MapLayout.compact,
  int? deletedDaysAgo,
}) => (
  id: id,
  folder: folder,
  favourite: favourite,
  layout: layout,
  deletedDaysAgo: deletedDaysAgo,
  outline: outline,
);

final List<SeedMap> seedMaps = [
  _map('podcast', 'creative', favourite: true, '''
Launch a podcast
  Topic list
    Repair culture
    Small museums
    [ ] Pick season theme @+0
  Guests
    > Aim for six guests, half of them outside the industry.
    [x] Shortlist ten names
    [ ] Write invitation @-1
  Microphone
    [x] Compare three kits
    [ ] Order cables @+2
  Cover art
    Hand-drawn logo
  First episode
    > Twenty minutes, one story, no intro music longer than ten seconds.
    [ ] Outline @+4
    [ ] Record @+9
    [ ] Edit'''),
  _map('strategy', 'work', favourite: true, layout: MapLayout.balanced, '''
Product strategy
  Users
    Studio owners
    Solo makers
  Pricing
    [ ] Test annual plan @+6
    Free tier limits
  Channels
    Launch podcast
    Workshops
  Risks
    > Two suppliers share one warehouse.
    Supply delays
  Metrics
    [ ] Weekly report @+1
    Retention'''),
  _map('offsite', 'work', '''
Team offsite
  Venue
    [x] Visit the mill
    [ ] Sign contract @+0
  Workshops
    Customer stories
    Prototype hour
  Travel
    [ ] Collect train times @+3
  Evening plans
    Boat dinner
  Budget
    > Ceiling agreed with finance: 8,400 in total.'''),
  _map('thesis', 'work', layout: MapLayout.rightTree, '''
Thesis outline
  Question
    Why repair fades
  Literature
    [x] Read core papers
    [ ] Add 2026 studies @-3
  Method
    Diary study
    Interviews
  Findings
  Limits
  Conclusion'''),
  _map('garden', 'home', '''
Garden redesign
  Raised beds
    [x] Measure plot
    [ ] Buy larch boards @+12
  Water feature
  Shade plants
    Ferns
    Hostas
  Budget'''),
  _map('novel', 'creative', '''
Novel: Salt Harbour
  Mara
    > Keeps the lighthouse log. Never writes down the real reason.
    Hides the letters
  The lighthouse
  Storm chapter
    [ ] Rewrite opening @+5
  Ending
    Open or closed?
  Themes
    Debt
    Homecoming'''),
  _map('kitchen', 'home', '''
Kitchen renovation
  Layout
    Island or table
  Cabinets
    [ ] Request samples @+2
  Lighting
  Contractor
    [x] Get three quotes
    [ ] Check references @+8
  Timeline'''),
  _map('lisbon', 'home', layout: MapLayout.balanced, '''
Trip to Lisbon
  Tram route
  Tile museum
    [ ] Book tickets @+15
  Day in Sintra
    Palace early
    Picnic
  Food list
    Custard tarts
    Grilled sardines'''),
  _map('cello', 'creative', '''
Learn the cello
  Teacher
    [x] Trial lesson
  Daily scales
  Rental
  First recital'''),
  _map('week', '', '''
Healthy week
  Meal prep
    [ ] Sunday soup
  Sleep by eleven
  Swim
  Less screen time'''),
  _map('pitch', 'work', deletedDaysAgo: 4, '''
Old pitch deck
  Problem
  Demo
  Team'''),
  _map('party', 'home', deletedDaysAgo: 19, '''
Garden party
  Guests
  Playlist
  Lanterns'''),
];
