import 'package:trailmark/core/core.dart';

import 'data/repositories.dart';
import 'domain/community.dart';
import 'domain/hike.dart';
import 'domain/plan.dart';
import 'domain/trail.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/cubits/walk_cubit.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/lists_page.dart';
import 'presentation/pages/log_page.dart';
import 'presentation/pages/plans_page.dart';
import 'presentation/widgets/intro_art.dart';

const _brand = Brand(
  color: Color(0xFF3F6212),
  accent: Color(0xFFEA580C),
  font: BrandFont.outfit,
  radius: 22,
  lightBackground: Color(0xFFF8F7EF),
  darkBackground: Color(0xFF12160D),
);

class TrailMarkApp extends StatelessWidget {
  const TrailMarkApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'TrailMark',
    brand: _brand,
    providers: [
      BlocProvider<CollectionCubit<Trail>>(
        lazy: false,
        create: (_) => CollectionCubit(trailRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TrailList>>(
        lazy: false,
        create: (_) => CollectionCubit(listRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PlannedHike>>(
        lazy: false,
        create: (_) => CollectionCubit(planRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Hike>>(
        lazy: false,
        create: (_) => CollectionCubit(hikeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Challenge>>(
        lazy: false,
        create: (_) => CollectionCubit(challengeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<ConditionReport>>(
        lazy: false,
        create: (_) => CollectionCubit(conditionRepository(services.api)),
      ),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<WalkCubit>(create: (_) => WalkCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.terrain_rounded,
        artwork: SummitArtwork(),
        title: 'Read the climb before you go',
        body:
            'Elevation, water, shelter and hazards for every kilometre of '
            'the trail.',
      ),
      IntroSlide(
        icon: Icons.wb_twilight_rounded,
        artwork: DaylightArtwork(),
        title: 'Be back before dark',
        body: 'Plans compare your pace with sunset and pack your bag to match.',
      ),
      IntroSlide(
        icon: Icons.emoji_events_rounded,
        artwork: TopoArtwork(),
        title: 'Every hike adds up',
        body: 'Follow the route, log the day, and collect trophies on the way.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const SummitArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Explore',
          icon: Icons.terrain_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Plans',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event_rounded,
          page: PlansPage(),
        ),
        ShellTab(label: 'Log', icon: Icons.hiking_rounded, page: LogPage()),
        ShellTab(
          label: 'Lists',
          icon: Icons.bookmarks_outlined,
          selectedIcon: Icons.bookmarks_rounded,
          page: ListsPage(),
        ),
      ],
    ),
  );
}
