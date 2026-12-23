import 'package:skycast/core/core.dart';

import 'data/repositories.dart';
import 'domain/activity.dart';
import 'domain/alerts.dart';
import 'domain/trip.dart';
import 'domain/weather.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/places_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/pages/week_page.dart';
import 'presentation/widgets/intro_art.dart';

class SkycastApp extends StatelessWidget {
  const SkycastApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'SkyCast',
    brand: const Brand(
      color: Color(0xFF2F73E0),
      accent: Color(0xFFFBBF24),
      font: BrandFont.outfit,
      radius: 22,
    ),
    providers: [
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<CollectionCubit<City>>(
        lazy: false,
        create: (_) => CollectionCubit<City>(cityRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Forecast>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Forecast>(forecastRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WatchRule>>(
        lazy: false,
        create: (_) => CollectionCubit<WatchRule>(ruleRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Activity>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Activity>(activityRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Trip>>(
        lazy: false,
        create: (_) => CollectionCubit<Trip>(tripRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.wb_sunny_rounded,
        title: 'The answer before the numbers',
        body:
            'See at a glance when rain starts, how it feels outside and what '
            'to wear.',
        artwork: SkyArtwork(),
      ),
      IntroSlide(
        icon: Icons.directions_bike_rounded,
        title: 'The best hour for your plans',
        body:
            'Tell SkyCast what you like doing. It finds the right window for '
            'a run, a picnic or a clear night sky.',
        artwork: PlannerArtwork(),
      ),
      IntroSlide(
        icon: Icons.luggage_rounded,
        title: 'Pack for the real weather',
        body: 'Add a trip and get its forecast with a packing list to match.',
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.wb_sunny_outlined,
          selectedIcon: Icons.wb_sunny_rounded,
          page: TodayPage(),
        ),
        ShellTab(
          label: '10 days',
          icon: Icons.calendar_view_week_rounded,
          page: WeekPage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_available_outlined,
          selectedIcon: Icons.event_available_rounded,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Places',
          icon: Icons.location_on_outlined,
          selectedIcon: Icons.location_on_rounded,
          page: PlacesPage(),
        ),
      ],
    ),
  );
}
