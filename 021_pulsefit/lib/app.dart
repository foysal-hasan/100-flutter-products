import 'package:pulsefit/core/core.dart';

import 'data/local_store.dart';
import 'data/repositories.dart';
import 'domain/body.dart';
import 'domain/movement.dart';
import 'domain/plan.dart';
import 'domain/workout.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/progress_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class PulsefitApp extends StatelessWidget {
  const PulsefitApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'PulseFit',
    brand: const Brand(
      color: Color(0xFFFF4D4D),
      accent: Color(0xFFFFB020),
      font: BrandFont.sora,
      radius: 22,
      darkBackground: Color(0xFF0F0D0E),
      defaultMode: ThemeMode.dark,
    ),
    requiresAccount: true,
    authArtwork: const IntroArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.accessibility_new_rounded,
        title: 'Train every muscle on purpose',
        body:
            'A weekly plan and a live muscle map show what you hit and what you missed.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.trending_up_rounded,
        title: 'Know what to lift next',
        body:
            'Log each set in two taps. PulseFit tells you when to add weight and when to back off.',
        artwork: LogArt(),
      ),
      IntroSlide(
        icon: Icons.workspace_premium_rounded,
        title: 'See proof of progress',
        body:
            'Strength curves, records and streaks from every workout you finish.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(LocalStore(services))),
      BlocProvider<DraftCubit>(create: (_) => DraftCubit(LocalStore(services))),
      BlocProvider<CollectionCubit<Movement>>(
        lazy: false,
        create: (_) => CollectionCubit(movementRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PlanDay>>(
        lazy: false,
        create: (_) => CollectionCubit(planRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<BodyEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(bodyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Program>>(
        lazy: false,
        create: (_) => CollectionCubit(programRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WorkoutLog>>(
        lazy: false,
        create: (_) => CollectionCubit(workoutRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Train',
          icon: Icons.bolt_outlined,
          selectedIcon: Icons.bolt,
          page: TodayPage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_repeat_rounded,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Library',
          icon: Icons.fitness_center_rounded,
          page: LibraryPage(),
        ),
        ShellTab(
          label: 'Progress',
          icon: Icons.insights_rounded,
          page: ProgressPage(),
        ),
      ],
    ),
  );
}
