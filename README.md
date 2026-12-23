# 100 Flutter Products

One hundred complete mobile products built with Flutter: 2,555 documented screens and about
665,000 lines of product code. Every folder is a standalone project with its own
dependencies, design, tests and documentation. Copy one out and it runs on its own.

## Run any app

```bash
cd 001_solemate
flutter pub get
flutter run
```

Apps with accounts fill in a demo login: `alex@example.com` / `demo1234`.

## What every product includes

- Onboarding, settings with light, dark and automatic themes, data export and reset
- Sign-up, sign-in, password reset and account deletion where the product needs an account
- `domain / data / presentation` layers with Bloc and Cubit; business rules are plain, tested Dart
- A REST data layer. A mock server answers by default and keeps your changes on the device
- Unit tests, flow tests, and a tour that opens every documented screen on two phone sizes
- A GitHub Actions workflow that formats, analyses and tests, active once a project is its own repository

## Connect a real backend

```bash
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each project's README lists its collections and fields.

## Refresh the screenshots

```bash
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limits

These products run on sample data. Payments, maps, audio, delivery and other people are simulated,
and there are no push notifications. Each README has a Limitations section with the details.

## Products

[E-commerce](#e-commerce) (5) · [Food](#food) (5) · [Finance](#finance) (10) · [Health & Fitness](#health--fitness) (10) · [Productivity](#productivity) (10) · [Travel](#travel) (10) · [Social](#social) (10) · [Education](#education) (10) · [Media](#media) (10) · [Utilities](#utilities) (10) · [Business](#business) (10)

### E-commerce

#### 001. [Solemate](001_solemate)

A sneaker shop built around fair drops: one free ticket per person, a held pair for winners, and alerts for the size you missed.

<a href="001_solemate#screenshots"><img src="screenshots/001_solemate.jpg" alt="Solemate screens" width="100%"></a>

<sub>27 screenshots in [the project README](001_solemate#screenshots)</sub>

#### 002. [Plantora](002_plantora)

A plant shop that keeps looking after what it sells: placement advice before you buy, a care schedule after it arrives, and a 14-day healthy-arrival guarantee.

<a href="002_plantora#screenshots"><img src="screenshots/002_plantora.jpg" alt="Plantora screens" width="100%"></a>

<sub>31 screenshots in [the project README](002_plantora#screenshots)</sub>

#### 003. [Velour](003_velour)

A fashion house in your pocket: build looks, try pieces at home for a week, and see what every wear really costs.

<a href="003_velour#screenshots"><img src="screenshots/003_velour.jpg" alt="Velour screens" width="100%"></a>

<sub>32 screenshots in [the project README](003_velour#screenshots)</sub>

#### 004. [Gadgetry](004_gadgetry)

An electronics store that helps you choose, protects the price you paid and stays around for repairs.

<a href="004_gadgetry#screenshots"><img src="screenshots/004_gadgetry.jpg" alt="Gadgetry screens" width="100%"></a>

<sub>29 screenshots in [the project README](004_gadgetry#screenshots)</sub>

#### 005. [Nestling](005_nestling)

A furniture shop with a tape measure: plan the room at real size, check the way in, choose who builds it.

<a href="005_nestling#screenshots"><img src="screenshots/005_nestling.jpg" alt="Nestling screens" width="100%"></a>

<sub>30 screenshots in [the project README](005_nestling#screenshots)</sub>

### Food

#### 006. [Forkful](006_forkful)

Food delivery with real ordering rules: opening hours, offers, scheduled slots, live tracking, refunds and rewards.

<a href="006_forkful#screenshots"><img src="screenshots/006_forkful.jpg" alt="Forkful screens" width="100%"></a>

<sub>30 screenshots in [the project README](006_forkful#screenshots)</sub>

#### 007. [Simmer](007_simmer)

A cookbook that follows you from "what's for dinner?" to a full shopping bag, a calm kitchen and a journal of what worked.

<a href="007_simmer#screenshots"><img src="screenshots/007_simmer.jpg" alt="Simmer screens" width="100%"></a>

<sub>25 screenshots in [the project README](007_simmer#screenshots)</sub>

#### 008. [Brewhouse](008_brewhouse)

Order-ahead coffee with drinks you build yourself, a prepaid card, stamps, passes and an honest caffeine meter.

<a href="008_brewhouse#screenshots"><img src="screenshots/008_brewhouse.jpg" alt="Brewhouse screens" width="100%"></a>

<sub>26 screenshots in [the project README](008_brewhouse#screenshots)</sub>

#### 009. [TableVine](009_tablevine)

Restaurant reservations for people who plan evenings: real availability, table alerts, ticketed nights and a dining diary.

<a href="009_tablevine#screenshots"><img src="screenshots/009_tablevine.jpg" alt="TableVine screens" width="100%"></a>

<sub>27 screenshots in [the project README](009_tablevine#screenshots)</sub>

#### 010. [PantryPal](010_pantrypal)

A kitchen inventory that knows what to eat first, writes the shopping list and shows what waste really costs.

<a href="010_pantrypal#screenshots"><img src="screenshots/010_pantrypal.jpg" alt="PantryPal screens" width="100%"></a>

<sub>25 screenshots in [the project README](010_pantrypal#screenshots)</sub>

### Finance

#### 011. [Coinwise](011_coinwise)

A personal finance app that shows where money goes, warns before a budget runs out and keeps bills on schedule.

<a href="011_coinwise#screenshots"><img src="screenshots/011_coinwise.jpg" alt="Coinwise screens" width="100%"></a>

<sub>28 screenshots in [the project README](011_coinwise#screenshots)</sub>

#### 012. [VaultBank](012_vaultbank)

A digital bank that keeps every plan in its own vault and looks twice before money leaves.

<a href="012_vaultbank#screenshots"><img src="screenshots/012_vaultbank.jpg" alt="VaultBank screens" width="100%"></a>

<sub>31 screenshots in [the project README](012_vaultbank#screenshots)</sub>

#### 013. [Tickerly](013_tickerly)

A stock market simulator with real order types, live prices and an honest look at your own decisions.

<a href="013_tickerly#screenshots"><img src="screenshots/013_tickerly.jpg" alt="Tickerly screens" width="100%"></a>

<sub>25 screenshots in [the project README](013_tickerly#screenshots)</sub>

#### 014. [Satoshi View](014_satoshi_view)

A crypto portfolio tracker that knows where every coin is, what it cost and what the tax office will ask.

<a href="014_satoshi_view#screenshots"><img src="screenshots/014_satoshi_view.jpg" alt="Satoshi View screens" width="100%"></a>

<sub>26 screenshots in [the project README](014_satoshi_view#screenshots)</sub>

#### 015. [Splitly](015_splitly)

Shared costs without the spreadsheet: split any bill fairly, settle with the fewest payments and stay friends.

<a href="015_splitly#screenshots"><img src="screenshots/015_splitly.jpg" alt="Splitly screens" width="100%"></a>

<sub>25 screenshots in [the project README](015_splitly#screenshots)</sub>

#### 016. [BudgetBee](016_budgetbee)

Envelope budgeting that tells you what is safe to spend before you spend it.

<a href="016_budgetbee#screenshots"><img src="screenshots/016_budgetbee.jpg" alt="BudgetBee screens" width="100%"></a>

<sub>26 screenshots in [the project README](016_budgetbee#screenshots)</sub>

#### 017. [Invoicely](017_invoicely)

Estimates, time, invoices and payments for people who work for themselves.

<a href="017_invoicely#screenshots"><img src="screenshots/017_invoicely.jpg" alt="Invoicely screens" width="100%"></a>

<sub>30 screenshots in [the project README](017_invoicely#screenshots)</sub>

#### 018. [LoanLens](018_loanlens)

Understand a loan before you sign it, and get rid of the ones you have.

<a href="018_loanlens#screenshots"><img src="screenshots/018_loanlens.jpg" alt="LoanLens screens" width="100%"></a>

<sub>21 screenshots in [the project README](018_loanlens#screenshots)</sub>

#### 019. [SubTrack](019_subtrack)

Every subscription in one place, with a warning before the money is gone.

<a href="019_subtrack#screenshots"><img src="screenshots/019_subtrack.jpg" alt="SubTrack screens" width="100%"></a>

<sub>21 screenshots in [the project README](019_subtrack#screenshots)</sub>

#### 020. [GoalPot](020_goalpot)

Savings goals as jars you can watch fill up, with a straight answer to "will I make it in time?".

<a href="020_goalpot#screenshots"><img src="screenshots/020_goalpot.jpg" alt="GoalPot screens" width="100%"></a>

<sub>23 screenshots in [the project README](020_goalpot#screenshots)</sub>

### Health & Fitness

#### 021. [PulseFit](021_pulsefit)

A strength coach in your pocket: plan the week, log every set, and know exactly what to lift next.

<a href="021_pulsefit#screenshots"><img src="screenshots/021_pulsefit.jpg" alt="PulseFit screens" width="100%"></a>

<sub>25 screenshots in [the project README](021_pulsefit#screenshots)</sub>

#### 022. [Hydrate](022_hydrate)

A hydration coach that fills up with you: log in one tap, stay on pace, and see what your drinks really do.

<a href="022_hydrate#screenshots"><img src="screenshots/022_hydrate.jpg" alt="Hydrate screens" width="100%"></a>

<sub>19 screenshots in [the project README](022_hydrate#screenshots)</sub>

#### 023. [Calmspace](023_calmspace)

Meditation that starts from how you feel, and learns what actually helps you.

<a href="023_calmspace#screenshots"><img src="screenshots/023_calmspace.jpg" alt="Calmspace screens" width="100%"></a>

<sub>24 screenshots in [the project README](023_calmspace#screenshots)</sub>

#### 024. [NutriLog](024_nutrilog)

A calorie and macro diary that also plans the week, writes the shopping list and learns what you eat.

<a href="024_nutrilog#screenshots"><img src="screenshots/024_nutrilog.jpg" alt="NutriLog screens" width="100%"></a>

<sub>26 screenshots in [the project README](024_nutrilog#screenshots)</sub>

#### 025. [SleepWell](025_sleepwell)

A sleep diary where every night is a moon, and your own habits explain why some are fuller than others.

<a href="025_sleepwell#screenshots"><img src="screenshots/025_sleepwell.jpg" alt="SleepWell screens" width="100%"></a>

<sub>22 screenshots in [the project README](025_sleepwell#screenshots)</sub>

#### 026. [StrideMap](026_stridemap)

Running log, training plan and shoe tracker for people who train towards a date.

<a href="026_stridemap#screenshots"><img src="screenshots/026_stridemap.jpg" alt="StrideMap screens" width="100%"></a>

<sub>26 screenshots in [the project README](026_stridemap#screenshots)</sub>

#### 027. [MediMate](027_medimate)

Medication schedule, stock and health log for you and the people you look after.

<a href="027_medimate#screenshots"><img src="screenshots/027_medimate.jpg" alt="MediMate screens" width="100%"></a>

<sub>24 screenshots in [the project README](027_medimate#screenshots)</sub>

#### 028. [Clinicly](028_clinicly)

Find a doctor, book the visit and keep everything that follows, for the whole family.

<a href="028_clinicly#screenshots"><img src="screenshots/028_clinicly.jpg" alt="Clinicly screens" width="100%"></a>

<sub>27 screenshots in [the project README](028_clinicly#screenshots)</sub>

#### 029. [Moodlight](029_moodlight)

A mood journal that turns ten-second check-ins into patterns you can use.

<a href="029_moodlight#screenshots"><img src="screenshots/029_moodlight.jpg" alt="Moodlight screens" width="100%"></a>

<sub>25 screenshots in [the project README](029_moodlight#screenshots)</sub>

#### 030. [FastWindow](030_fastwindow)

A calm fasting timer with a food and water diary. No calories, no weight.

<a href="030_fastwindow#screenshots"><img src="screenshots/030_fastwindow.jpg" alt="FastWindow screens" width="100%"></a>

<sub>23 screenshots in [the project README](030_fastwindow#screenshots)</sub>

### Productivity

#### 031. [TaskFlow](031_taskflow)

A task planner that tells you whether your day actually fits.

<a href="031_taskflow#screenshots"><img src="screenshots/031_taskflow.jpg" alt="TaskFlow screens" width="100%"></a>

<sub>25 screenshots in [the project README](031_taskflow#screenshots)</sub>

#### 032. [Kanbanly](032_kanbanly)

Kanban boards that show where work gets stuck, and stop it from piling up.

<a href="032_kanbanly#screenshots"><img src="screenshots/032_kanbanly.jpg" alt="Kanbanly screens" width="100%"></a>

<sub>25 screenshots in [the project README](032_kanbanly#screenshots)</sub>

#### 033. [Inkpad](033_inkpad)

Notes on coloured paper that link to each other, remind you and remember their past.

<a href="033_inkpad#screenshots"><img src="screenshots/033_inkpad.jpg" alt="Inkpad screens" width="100%"></a>

<sub>24 screenshots in [the project README](033_inkpad#screenshots)</sub>

#### 034. [FocusDial](034_focusdial)

A kitchen-timer style focus timer that plans your day in rounds and learns when you work best.

<a href="034_focusdial#screenshots"><img src="screenshots/034_focusdial.jpg" alt="FocusDial screens" width="100%"></a>

<sub>22 screenshots in [the project README](034_focusdial#screenshots)</sub>

#### 035. [HabitLoop](035_habitloop)

A habit tracker that treats each day as a loop to close, and keeps your streak when life gets in the way.

<a href="035_habitloop#screenshots"><img src="screenshots/035_habitloop.jpg" alt="HabitLoop screens" width="100%"></a>

<sub>23 screenshots in [the project README](035_habitloop#screenshots)</sub>

#### 036. [Calendo](036_calendo)

A personal calendar that understands plain sentences, handles repeating events properly and finds an hour that suits everyone.

<a href="036_calendo#screenshots"><img src="screenshots/036_calendo.jpg" alt="Calendo screens" width="100%"></a>

<sub>25 screenshots in [the project README](036_calendo#screenshots)</sub>

#### 037. [MindBranch](037_mindbranch)

Mind maps that arrange themselves, turn ideas into tasks and read just as well as an outline.

<a href="037_mindbranch#screenshots"><img src="screenshots/037_mindbranch.jpg" alt="MindBranch screens" width="100%"></a>

<sub>25 screenshots in [the project README](037_mindbranch#screenshots)</sub>

#### 038. [Timesheet Pro](038_timesheet_pro)

Time tracking for freelancers and small studios, from the first minute to the paid invoice.

<a href="038_timesheet_pro#screenshots"><img src="screenshots/038_timesheet_pro.jpg" alt="Timesheet Pro screens" width="100%"></a>

<sub>24 screenshots in [the project README](038_timesheet_pro#screenshots)</sub>

#### 039. [Daybook](039_daybook)

A private diary that feels like paper and remembers like a friend.

<a href="039_daybook#screenshots"><img src="screenshots/039_daybook.jpg" alt="Daybook screens" width="100%"></a>

<sub>27 screenshots in [the project README](039_daybook#screenshots)</sub>

#### 040. [Meetly](040_meetly)

Meetings with a clock, a memory and a to-do list that gets done.

<a href="040_meetly#screenshots"><img src="screenshots/040_meetly.jpg" alt="Meetly screens" width="100%"></a>

<sub>24 screenshots in [the project README](040_meetly#screenshots)</sub>

### Travel

#### 041. [Wanderly](041_wanderly)

A trip planner that keeps the itinerary, the bookings and the shared bill of every journey in one place.

<a href="041_wanderly#screenshots"><img src="screenshots/041_wanderly.jpg" alt="Wanderly screens" width="100%"></a>

<sub>25 screenshots in [the project README](041_wanderly#screenshots)</sub>

#### 042. [Stayza](042_stayza)

Home rentals with the parts guests worry about up front: the full price, the refund terms and how to get in.

<a href="042_stayza#screenshots"><img src="screenshots/042_stayza.jpg" alt="Stayza screens" width="100%"></a>

<sub>26 screenshots in [the project README](042_stayza#screenshots)</sub>

#### 043. [Skybound](043_skybound)

Flight booking from the first search to the boarding pass, with fares you can read like a calendar.

<a href="043_skybound#screenshots"><img src="screenshots/043_skybound.jpg" alt="Skybound screens" width="100%"></a>

<sub>28 screenshots in [the project README](043_skybound#screenshots)</sub>

#### 044. [PackLight](044_packlight)

Packing lists that weigh your bags, check them against airline rules and learn what you never use.

<a href="044_packlight#screenshots"><img src="screenshots/044_packlight.jpg" alt="PackLight screens" width="100%"></a>

<sub>22 screenshots in [the project README](044_packlight#screenshots)</sub>

#### 045. [RailMate](045_railmate)

Train travel from the first search to the money back: a planner that knows its connections, live trains and a wallet for tickets and passes.

<a href="045_railmate#screenshots"><img src="screenshots/045_railmate.jpg" alt="RailMate screens" width="100%"></a>

<sub>25 screenshots in [the project README](045_railmate#screenshots)</sub>

#### 046. [RideWave](046_ridewave)

Ride hailing with upfront itemised fares, reservations, favourite drivers and a business expense report.

<a href="046_ridewave#screenshots"><img src="screenshots/046_ridewave.jpg" alt="RideWave screens" width="100%"></a>

<sub>32 screenshots in [the project README](046_ridewave#screenshots)</sub>

#### 047. [CurrencyGo](047_currencygo)

Travel money companion: convert with a calculator, see what each card really costs, and keep a trip on budget.

<a href="047_currencygo#screenshots"><img src="screenshots/047_currencygo.jpg" alt="CurrencyGo screens" width="100%"></a>

<sub>22 screenshots in [the project README](047_currencygo#screenshots)</sub>

#### 048. [TrailMark](048_trailmark)

Hiking companion that reads the climb, plans around daylight, follows the route and remembers every hike.

<a href="048_trailmark#screenshots"><img src="screenshots/048_trailmark.jpg" alt="TrailMark screens" width="100%"></a>

<sub>23 screenshots in [the project README](048_trailmark#screenshots)</sub>

#### 049. [CampNest](049_campnest)

Campsite booking down to the exact plot, with honest prices, a packing list that knows the site, and a camp kitchen planner.

<a href="049_campnest#screenshots"><img src="screenshots/049_campnest.jpg" alt="CampNest screens" width="100%"></a>

<sub>25 screenshots in [the project README](049_campnest#screenshots)</sub>

#### 050. [Museo](050_museo)

Museum companion: an audio guide you can read along with, tours that take the shortest way, timed tickets and a passport of everything you have seen.

<a href="050_museo#screenshots"><img src="screenshots/050_museo.jpg" alt="Museo screens" width="100%"></a>

<sub>27 screenshots in [the project README](050_museo#screenshots)</sub>

### Social

#### 051. [Chatterbox](051_chatterbox)

A messenger for plans that actually get made: chats, polls, places and scheduled messages in one place.

<a href="051_chatterbox#screenshots"><img src="screenshots/051_chatterbox.jpg" alt="Chatterbox screens" width="100%"></a>

<sub>31 screenshots in [the project README](051_chatterbox#screenshots)</sub>

#### 052. [SnapGrid](052_snapgrid)

A photo-sharing app where the feed ends, comments stay kind and the editor is one tap away.

<a href="052_snapgrid#screenshots"><img src="screenshots/052_snapgrid.jpg" alt="SnapGrid screens" width="100%"></a>

<sub>28 screenshots in [the project README](052_snapgrid#screenshots)</sub>

#### 053. [Threadly](053_threadly)

A text network for people who like sentences: notes, threads and a feed you can finish.

<a href="053_threadly#screenshots"><img src="screenshots/053_threadly.jpg" alt="Threadly screens" width="100%"></a>

<sub>31 screenshots in [the project README](053_threadly#screenshots)</sub>

#### 054. [MeetCircle](054_meetcircle)

Local events with real seats, honest waitlists and people you meet more than once.

<a href="054_meetcircle#screenshots"><img src="screenshots/054_meetcircle.jpg" alt="MeetCircle screens" width="100%"></a>

<sub>26 screenshots in [the project README](054_meetcircle#screenshots)</sub>

#### 055. [Amora](055_amora)

Calm, grown-up dating: fewer people, better reasons, and a plan for an actual date.

<a href="055_amora#screenshots"><img src="screenshots/055_amora.jpg" alt="Amora screens" width="100%"></a>

<sub>27 screenshots in [the project README](055_amora#screenshots)</sub>

#### 056. [Forumly](056_forumly)

A community forum where branching conversations stay readable and good answers rise.

<a href="056_forumly#screenshots"><img src="screenshots/056_forumly.jpg" alt="Forumly screens" width="100%"></a>

<sub>23 screenshots in [the project README](056_forumly#screenshots)</sub>

#### 057. [Pollster](057_pollster)

Quick polls worth answering: vote first, then see where you stand.

<a href="057_pollster#screenshots"><img src="screenshots/057_pollster.jpg" alt="Pollster screens" width="100%"></a>

<sub>21 screenshots in [the project README](057_pollster#screenshots)</sub>

#### 058. [BookClub](058_bookclub)

Read a book together, keep your own pace, and talk about it without spoilers.

<a href="058_bookclub#screenshots"><img src="screenshots/058_bookclub.jpg" alt="BookClub screens" width="100%"></a>

<sub>24 screenshots in [the project README](058_bookclub#screenshots)</sub>

#### 059. [Volunteerly](059_volunteerly)

Find shifts that fit your week, show up, and see what your time achieved.

<a href="059_volunteerly#screenshots"><img src="screenshots/059_volunteerly.jpg" alt="Volunteerly screens" width="100%"></a>

<sub>24 screenshots in [the project README](059_volunteerly#screenshots)</sub>

#### 060. [PetPals](060_petpals)

Find a shelter pet that fits your home, then keep every tablet, vaccine and weigh-in on track.

<a href="060_petpals#screenshots"><img src="screenshots/060_petpals.jpg" alt="PetPals screens" width="100%"></a>

<sub>29 screenshots in [the project README](060_petpals#screenshots)</sub>

### Education

#### 061. [LingoLeap](061_lingoleap)

A Spanish course that fits in a coffee break: short lessons, spaced reviews and a frog called Lupo.

<a href="061_lingoleap#screenshots"><img src="screenshots/061_lingoleap.jpg" alt="LingoLeap screens" width="100%"></a>

<sub>26 screenshots in [the project README](061_lingoleap#screenshots)</sub>

#### 062. [FlashWise](062_flashwise)

Spaced-repetition flashcards that know when your exam is.

<a href="062_flashwise#screenshots"><img src="screenshots/062_flashwise.jpg" alt="FlashWise screens" width="100%"></a>

<sub>27 screenshots in [the project README](062_flashwise#screenshots)</sub>

#### 063. [QuizArena](063_quizarena)

Fast trivia with duels, a daily challenge and quizzes you write yourself.

<a href="063_quizarena#screenshots"><img src="screenshots/063_quizarena.jpg" alt="QuizArena screens" width="100%"></a>

<sub>29 screenshots in [the project README](063_quizarena#screenshots)</sub>

#### 064. [Courseway](064_courseway)

Short written courses with real projects, a study plan that adapts and certificates that mean something.

<a href="064_courseway#screenshots"><img src="screenshots/064_courseway.jpg" alt="Courseway screens" width="100%"></a>

<sub>30 screenshots in [the project README](064_courseway#screenshots)</sub>

#### 065. [MathSprint](065_mathsprint)

Mental maths in one-minute sprints, with a map of every times-table fact you know.

<a href="065_mathsprint#screenshots"><img src="screenshots/065_mathsprint.jpg" alt="MathSprint screens" width="100%"></a>

<sub>24 screenshots in [the project README](065_mathsprint#screenshots)</sub>

#### 066. [ClassMate](066_classmate)

A student planner that knows your week, your marks and what the final exam has to be.

<a href="066_classmate#screenshots"><img src="screenshots/066_classmate.jpg" alt="ClassMate screens" width="100%"></a>

<sub>25 screenshots in [the project README](066_classmate#screenshots)</sub>

#### 067. [Wordsmith](067_wordsmith)

A literary vocabulary trainer: one good word a day, and a review schedule that makes it stick.

<a href="067_wordsmith#screenshots"><img src="screenshots/067_wordsmith.jpg" alt="Wordsmith screens" width="100%"></a>

<sub>22 screenshots in [the project README](067_wordsmith#screenshots)</sub>

#### 068. [StarChart](068_starchart)

A pocket planetarium and observing log: what is up tonight, when to look, and what you have already seen.

<a href="068_starchart#screenshots"><img src="screenshots/068_starchart.jpg" alt="StarChart screens" width="100%"></a>

<sub>24 screenshots in [the project README](068_starchart#screenshots)</sub>

#### 069. [CodeKata](069_codekata)

A pocket dojo for programmers: write small functions, run real tests on the phone, and remember what you learn.

<a href="069_codekata#screenshots"><img src="screenshots/069_codekata.jpg" alt="CodeKata screens" width="100%"></a>

<sub>20 screenshots in [the project README](069_codekata#screenshots)</sub>

#### 070. [KidsCount](070_kidscount)

First maths for children from 3 to 7: gentle games, a map to explore, and a clear report for parents.

<a href="070_kidscount#screenshots"><img src="screenshots/070_kidscount.jpg" alt="KidsCount screens" width="100%"></a>

<sub>21 screenshots in [the project README](070_kidscount#screenshots)</sub>

### Media

#### 071. [Newswire](071_newswire)

A calm news reader: a briefing that ends, rolling live coverage, highlights you can find again, and a feed built only from the interests you choose.

<a href="071_newswire#screenshots"><img src="screenshots/071_newswire.jpg" alt="Newswire screens" width="100%"></a>

<sub>27 screenshots in [the project README](071_newswire#screenshots)</sub>

#### 072. [PodWave](072_podwave)

A podcast player that remembers your place in every episode, fills playlists by rule and lets you jump straight to the good part.

<a href="072_podwave#screenshots"><img src="screenshots/072_podwave.jpg" alt="PodWave screens" width="100%"></a>

<sub>24 screenshots in [the project README](072_podwave#screenshots)</sub>

#### 073. [TuneLoft](073_tuneloft)

A music player with mixes built from what you play, lyrics that follow the song and a queue that never loses its order.

<a href="073_tuneloft#screenshots"><img src="screenshots/073_tuneloft.jpg" alt="TuneLoft screens" width="100%"></a>

<sub>25 screenshots in [the project README](073_tuneloft#screenshots)</sub>

#### 074. [CineLog](074_cinelog)

A film diary with half-star ratings, rewatches and friends whose taste you can measure.

<a href="074_cinelog#screenshots"><img src="screenshots/074_cinelog.jpg" alt="CineLog screens" width="100%"></a>

<sub>26 screenshots in [the project README](074_cinelog#screenshots)</sub>

#### 075. [PageTurner](075_pageturner)

An e-reader for good stories: real pages in the type you like, highlights that stay put, and a word list that teaches itself to you.

<a href="075_pageturner#screenshots"><img src="screenshots/075_pageturner.jpg" alt="PageTurner screens" width="100%"></a>

<sub>22 screenshots in [the project README](075_pageturner#screenshots)</sub>

#### 076. [ComicVerse](076_comicverse)

Read comics, track what your longbox is worth, and never miss a release Wednesday.

<a href="076_comicverse#screenshots"><img src="screenshots/076_comicverse.jpg" alt="ComicVerse screens" width="100%"></a>

<sub>25 screenshots in [the project README](076_comicverse#screenshots)</sub>

#### 077. [ShowTime](077_showtime)

Find a film, grab the best seats together, and skip the snack queue.

<a href="077_showtime#screenshots"><img src="screenshots/077_showtime.jpg" alt="ShowTime screens" width="100%"></a>

<sub>25 screenshots in [the project README](077_showtime#screenshots)</sub>

#### 078. [RadioDial](078_radiogarden)

Turn an analogue dial through stations from around the world, record what you would miss, and wake up to it.

<a href="078_radiogarden#screenshots"><img src="screenshots/078_radiogarden.jpg" alt="RadioDial screens" width="100%"></a>

<sub>24 screenshots in [the project README](078_radiogarden#screenshots)</sub>

#### 079. [Artfolio](079_artfolio)

Make generative art from a seed, hang it in a show, and see it above your sofa.

<a href="079_artfolio#screenshots"><img src="screenshots/079_artfolio.jpg" alt="Artfolio screens" width="100%"></a>

<sub>28 screenshots in [the project README](079_artfolio#screenshots)</sub>

#### 080. [RecordBox](080_recordbox)

Know every record you own, who has borrowed it, what it is worth, and when it last played.

<a href="080_recordbox#screenshots"><img src="screenshots/080_recordbox.jpg" alt="RecordBox screens" width="100%"></a>

<sub>28 screenshots in [the project README](080_recordbox#screenshots)</sub>

### Utilities

#### 081. [HomeHub](081_homehub)

Smart home controller that knows which doors are open, what the month will cost and what should happen next.

<a href="081_homehub#screenshots"><img src="screenshots/081_homehub.jpg" alt="HomeHub screens" width="100%"></a>

<sub>23 screenshots in [the project README](081_homehub#screenshots)</sub>

#### 082. [SkyCast](082_skycast)

Weather that answers the question: when does the rain start, when should I run, and what do I pack?

<a href="082_skycast#screenshots"><img src="screenshots/082_skycast.jpg" alt="SkyCast screens" width="100%"></a>

<sub>21 screenshots in [the project README](082_skycast#screenshots)</sub>

#### 083. [Calcify](083_calcify)

A calculator that remembers: named values, sheets that add up as you write, graphs and your own formulas.

<a href="083_calcify#screenshots"><img src="screenshots/083_calcify.jpg" alt="Calcify screens" width="100%"></a>

<sub>24 screenshots in [the project README](083_calcify#screenshots)</sub>

#### 084. [Unitly](084_unitly)

A unit converter you can talk to: type "5 ft 11 in to cm", turn cups into grams, and add up mixed measurements.

<a href="084_unitly#screenshots"><img src="screenshots/084_unitly.jpg" alt="Unitly screens" width="100%"></a>

<sub>20 screenshots in [the project README](084_unitly#screenshots)</sub>

#### 085. [KeySafe](085_keysafe)

A password manager demo: strong passwords, one-time codes and a report that shows what to fix first.

<a href="085_keysafe#screenshots"><img src="screenshots/085_keysafe.jpg" alt="KeySafe screens" width="100%"></a>

<sub>20 screenshots in [the project README](085_keysafe#screenshots)</sub>

#### 086. [WorldClock](086_worldclock)

Know what time it is, who is awake and when to meet, in 61 cities.

<a href="086_worldclock#screenshots"><img src="screenshots/086_worldclock.jpg" alt="WorldClock screens" width="100%"></a>

<sub>24 screenshots in [the project README](086_worldclock#screenshots)</sub>

#### 087. [ParkSpot](087_parkspot)

Find a car park, hold the exact bay and pay only for the time you use.

<a href="087_parkspot#screenshots"><img src="screenshots/087_parkspot.jpg" alt="ParkSpot screens" width="100%"></a>

<sub>22 screenshots in [the project README](087_parkspot#screenshots)</sub>

#### 088. [FuelMate](088_fuelmate)

A vehicle log that tells you what your car really costs, and what it needs next.

<a href="088_fuelmate#screenshots"><img src="screenshots/088_fuelmate.jpg" alt="FuelMate screens" width="100%"></a>

<sub>25 screenshots in [the project README](088_fuelmate#screenshots)</sub>

#### 089. [Parcelo](089_parcelo)

Every parcel on one list, with the next step always clear.

<a href="089_parcelo#screenshots"><img src="screenshots/089_parcelo.jpg" alt="Parcelo screens" width="100%"></a>

<sub>23 screenshots in [the project README](089_parcelo#screenshots)</sub>

#### 090. [ScanVault](090_scanvault)

Turn paper into clean pages you can find by any word.

<a href="090_scanvault#screenshots"><img src="screenshots/090_scanvault.jpg" alt="ScanVault screens" width="100%"></a>

<sub>28 screenshots in [the project README](090_scanvault#screenshots)</sub>

### Business

#### 091. [Pipeline CRM](091_pipeline_crm)

A sales workspace that shows what every deal is worth, what it is waiting for and who acts next.

<a href="091_pipeline_crm#screenshots"><img src="screenshots/091_pipeline_crm.jpg" alt="Pipeline CRM screens" width="100%"></a>

<sub>32 screenshots in [the project README](091_pipeline_crm#screenshots)</sub>

#### 092. [StockRoom](092_stockroom)

Inventory for small warehouses: what is on each shelf, what runs low, what is on its way, and who moved it.

<a href="092_stockroom#screenshots"><img src="screenshots/092_stockroom.jpg" alt="StockRoom screens" width="100%"></a>

<sub>29 screenshots in [the project README](092_stockroom#screenshots)</sub>

#### 093. [Hirely](093_hirely)

A job search you can keep in your head: see why a role fits, apply in minutes and track every conversation, interview and offer.

<a href="093_hirely#screenshots"><img src="screenshots/093_hirely.jpg" alt="Hirely screens" width="100%"></a>

<sub>30 screenshots in [the project README](093_hirely#screenshots)</sub>

#### 094. [Staffly](094_staffly)

People management for small companies: who is in, who is off, how many hours, and what a new colleague still needs.

<a href="094_staffly#screenshots"><img src="screenshots/094_staffly.jpg" alt="Staffly screens" width="100%"></a>

<sub>28 screenshots in [the project README](094_staffly#screenshots)</sub>

#### 095. [POSly](095_posly)

A point of sale for cafés and small shops: fast register, honest cash drawer, and numbers you can act on.

<a href="095_posly#screenshots"><img src="screenshots/095_posly.jpg" alt="POSly screens" width="100%"></a>

<sub>27 screenshots in [the project README](095_posly#screenshots)</sub>

#### 096. [HelpDesk](096_helpdesk)

A support desk for small teams: a deadline-sorted queue, real SLA clocks, reusable answers and reports.

<a href="096_helpdesk#screenshots"><img src="screenshots/096_helpdesk.jpg" alt="HelpDesk screens" width="100%"></a>

<sub>27 screenshots in [the project README](096_helpdesk#screenshots)</sub>

#### 097. [Salonly](097_salonly)

Salon booking for guests, with a front desk mode for the team that runs the day.

<a href="097_salonly#screenshots"><img src="screenshots/097_salonly.jpg" alt="Salonly screens" width="100%"></a>

<sub>29 screenshots in [the project README](097_salonly#screenshots)</sub>

#### 098. [PropertyPro](098_propertypro)

Find a home, check whether the price is fair, view it and negotiate, with a desk for the agency on the other side.

<a href="098_propertypro#screenshots"><img src="screenshots/098_propertypro.jpg" alt="PropertyPro screens" width="100%"></a>

<sub>27 screenshots in [the project README](098_propertypro#screenshots)</sub>

#### 099. [FleetView](099_fleetview)

Dispatch, maintenance and running costs of a mixed fleet, from the live map to the last fuel receipt.

<a href="099_fleetview#screenshots"><img src="screenshots/099_fleetview.jpg" alt="FleetView screens" width="100%"></a>

<sub>27 screenshots in [the project README](099_fleetview#screenshots)</sub>

#### 100. [Metricly](100_metricly)

Shop analytics that says what changed, why, and whether you will reach the goal.

<a href="100_metricly#screenshots"><img src="screenshots/100_metricly.jpg" alt="Metricly screens" width="100%"></a>

<sub>25 screenshots in [the project README](100_metricly#screenshots)</sub>
