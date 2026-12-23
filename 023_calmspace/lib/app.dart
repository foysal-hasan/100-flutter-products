import 'package:calmspace/core/core.dart';

import 'data/prefs_store.dart';
import 'data/repositories.dart';
import 'domain/breathing.dart';
import 'domain/course.dart';
import 'domain/meditation.dart';
import 'domain/practice.dart';
import 'domain/wellbeing.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/breathe_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/journey_page.dart';
import 'presentation/widgets/intro_art.dart';

class CalmspaceApp extends StatelessWidget {
  const CalmspaceApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Calmspace',
    brand: const Brand(
      color: Color(0xFF5B7DB1),
      accent: Color(0xFFE3A587),
      font: BrandFont.dmSans,
      radius: 26,
      lightBackground: Color(0xFFF5F3EF),
      darkBackground: Color(0xFF11161F),
    ),
    requiresAccount: true,
    authArtwork: const DuskArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.spa_rounded,
        title: 'Start from how you feel',
        body:
            'Tell Calmspace where you are and it finds a practice to meet you.',
        artwork: DuskArt(),
      ),
      IntroSlide(
        icon: Icons.insights_rounded,
        title: 'Learn what lifts you',
        body:
            'Note your mood before and after. Over time you see which sessions really help.',
        artwork: LiftArt(),
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(PrefsStore(services))),
      BlocProvider<CollectionCubit<Meditation>>(
        lazy: false,
        create: (_) => CollectionCubit(meditationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Guide>>(
        lazy: false,
        create: (_) => CollectionCubit(guideRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Course>>(
        lazy: false,
        create: (_) => CollectionCubit(courseRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Sitting>>(
        lazy: false,
        create: (_) => CollectionCubit(sittingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CheckIn>>(
        lazy: false,
        create: (_) => CollectionCubit(checkInRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<JournalEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(journalRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<BreathPattern>>(
        lazy: false,
        create: (_) => CollectionCubit(patternRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TimerPreset>>(
        lazy: false,
        create: (_) => CollectionCubit(timerRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.spa_outlined,
          selectedIcon: Icons.spa,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Explore',
          icon: Icons.landscape_outlined,
          selectedIcon: Icons.landscape,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Breathe',
          icon: Icons.air_rounded,
          page: BreathePage(),
        ),
        ShellTab(
          label: 'Journey',
          icon: Icons.timeline_rounded,
          page: JourneyPage(),
        ),
      ],
    ),
  );
}
