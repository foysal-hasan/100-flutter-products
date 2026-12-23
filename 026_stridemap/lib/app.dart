import 'package:stridemap/core/core.dart';

import 'data/mappers.dart';
import 'domain/gear.dart';
import 'domain/race.dart';
import 'domain/run.dart';
import 'domain/workout.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/gear_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/progress_page.dart';
import 'presentation/pages/runs_page.dart';
import 'presentation/widgets/intro_art.dart';

class StrideMapApp extends StatelessWidget {
  const StrideMapApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFFF97316),
    accent: Color(0xFF14B8A6),
    font: BrandFont.spaceGrotesk,
    bodyFont: BrandFont.dmSans,
    radius: 22,
    defaultMode: ThemeMode.dark,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'StrideMap',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArt(),
    intro: const [
      IntroSlide(
        icon: Icons.route_rounded,
        artwork: IntroRunArt(),
        title: 'Every run, mapped',
        body: 'Pace-coloured routes, splits and climb for each kilometre.',
      ),
      IntroSlide(
        icon: Icons.event_note_rounded,
        artwork: IntroPlanArt(),
        title: 'Train towards a date',
        body: 'Build a plan for your race and see the time you are on for.',
      ),
      IntroSlide(
        icon: Icons.sports_score_rounded,
        title: 'Race your own best',
        body: 'Repeat a saved route against your fastest time, live.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Run>>(
        lazy: false,
        create: (_) => CollectionCubit<Run>(
          RestRepository<Run>(
            api: services.api,
            path: '/runs',
            fromJson: runFromJson,
            toJson: runToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Shoe>>(
        lazy: false,
        create: (_) => CollectionCubit<Shoe>(
          RestRepository<Shoe>(
            api: services.api,
            path: '/shoes',
            fromJson: shoeFromJson,
            toJson: shoeToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<SavedRoute>>(
        lazy: false,
        create: (_) => CollectionCubit<SavedRoute>(
          RestRepository<SavedRoute>(
            api: services.api,
            path: '/routes',
            fromJson: routeFromJson,
            toJson: routeToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Workout>>(
        lazy: false,
        create: (_) => CollectionCubit<Workout>(
          RestRepository<Workout>(
            api: services.api,
            path: '/workouts',
            fromJson: workoutFromJson,
            toJson: workoutToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Race>>(
        lazy: false,
        create: (_) => CollectionCubit<Race>(
          RestRepository<Race>(
            api: services.api,
            path: '/races',
            fromJson: raceFromJson,
            toJson: raceToJson,
          ),
        ),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.directions_run_rounded,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Runs',
          icon: Icons.route_outlined,
          selectedIcon: Icons.route,
          page: RunsPage(),
        ),
        ShellTab(
          label: 'Progress',
          icon: Icons.insights_rounded,
          page: ProgressPage(),
        ),
        ShellTab(
          label: 'Gear',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2,
          page: GearPage(),
        ),
      ],
    ),
  );
}
