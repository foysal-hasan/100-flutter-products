import 'package:starchart/core/core.dart';

import 'data/mappers.dart';
import 'data/record_mappers.dart';
import 'domain/constellation.dart';
import 'domain/deep_sky.dart';
import 'domain/events.dart';
import 'domain/observation.dart';
import 'domain/planet.dart';
import 'domain/site.dart';
import 'domain/sky_settings.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/events_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/log_page.dart';
import 'presentation/pages/sky_page.dart';
import 'presentation/pages/tonight_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class StarchartApp extends StatelessWidget {
  const StarchartApp({super.key, required this.services});

  final AppServices services;

  /// Keeps only red light, which leaves night vision intact.
  static const _redLight = ColorFilter.matrix([
    0.35, 0.45, 0.30, 0, 0, //
    0.03, 0.03, 0, 0, 0, //
    0, 0, 0, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) => BlocProvider<SkySettingsCubit>(
    create: (_) => SkySettingsCubit(services),
    child: BlocSelector<SkySettingsCubit, SkySettings, bool>(
      selector: (s) => s.isRedLight,
      builder: (context, isRed) => ColorFiltered(
        colorFilter: isRed
            ? _redLight
            : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
        child: _app,
      ),
    ),
  );

  Widget get _app => BrandedApp(
    services: services,
    title: 'StarChart',
    brand: const Brand(
      color: Color(0xFF312E81),
      accent: Color(0xFFFBBF24),
      font: BrandFont.spaceGrotesk,
      radius: 24,
      darkBackground: Color(0xFF090A1A),
      defaultMode: ThemeMode.dark,
    ),
    intro: const [
      IntroSlide(
        icon: Icons.auto_awesome_rounded,
        title: 'Look up and know',
        body:
            'A live map of the stars, planets and Moon above the place where you stand.',
        artwork: DomeArtwork(),
      ),
      IntroSlide(
        icon: Icons.schedule_rounded,
        title: 'Never miss the moment',
        body:
            'When it gets dark, what is up and exactly when each object is at its best.',
      ),
      IntroSlide(
        icon: Icons.visibility_rounded,
        title: 'Keep every sighting',
        body: 'Plan a night, log what you saw and watch your collection grow.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Planet>>(
        lazy: false,
        create: (_) => CollectionCubit(planetRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Constellation>>(
        lazy: false,
        create: (_) => CollectionCubit(constellationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<DeepSkyObject>>(
        lazy: false,
        create: (_) => CollectionCubit(deepSkyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<MeteorShower>>(
        lazy: false,
        create: (_) => CollectionCubit(showerRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Eclipse>>(
        lazy: false,
        create: (_) => CollectionCubit(eclipseRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Site>>(
        lazy: false,
        create: (_) => CollectionCubit(siteRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Observation>>(
        lazy: false,
        create: (_) => CollectionCubit(observationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PlanItem>>(
        lazy: false,
        create: (_) => CollectionCubit(planRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Tonight',
          icon: Icons.nights_stay_outlined,
          selectedIcon: Icons.nights_stay_rounded,
          page: TonightPage(),
        ),
        ShellTab(
          label: 'Sky map',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: SkyPage(),
        ),
        ShellTab(
          label: 'Explore',
          icon: Icons.travel_explore_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Events',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event_rounded,
          page: EventsPage(),
        ),
        ShellTab(
          label: 'Log',
          icon: Icons.visibility_outlined,
          selectedIcon: Icons.visibility_rounded,
          page: LogPage(),
        ),
      ],
    ),
  );
}
