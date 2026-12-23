import 'package:habitloop/core/core.dart';

import 'data/mappers.dart';
import 'domain/challenge.dart';
import 'domain/habit.dart';
import 'domain/insights.dart';
import 'presentation/cubits/loop_prefs_cubit.dart';
import 'presentation/pages/challenges_page.dart';
import 'presentation/pages/habits_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/celebration.dart';
import 'presentation/widgets/intro_art.dart';

class HabitloopApp extends StatelessWidget {
  const HabitloopApp({super.key, required this.services});

  final AppServices services;

  CollectionCubit<T> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => CollectionCubit<T>(
    RestRepository<T>(
      api: services.api,
      path: path,
      fromJson: fromJson,
      toJson: toJson,
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'HabitLoop',
    brand: const Brand(
      color: Color(0xFF15803D),
      font: BrandFont.outfit,
      radius: 24,
    ),
    requiresAccount: true,
    authArtwork: const LoopArt(),
    intro: const [
      IntroSlide(
        icon: Icons.loop_rounded,
        title: 'Close the loop',
        body: 'Each habit is one arc of your day. Finish them and it closes.',
        artwork: LoopArt(),
      ),
      IntroSlide(
        icon: Icons.favorite_rounded,
        title: 'Built for real life',
        body: 'Ill or away? Excuse a day or take a break and keep your streak.',
      ),
      IntroSlide(
        icon: Icons.insights_rounded,
        title: 'See what helps',
        body: 'A quick check-in shows which habits go with your best days.',
      ),
    ],
    providers: [
      BlocProvider<LoopPrefsCubit>(create: (_) => LoopPrefsCubit(services)),
      BlocProvider<CollectionCubit<Habit>>(
        lazy: false,
        create: (_) =>
            _collection<Habit>('/habits', habitFromJson, habitToJson),
      ),
      BlocProvider<CollectionCubit<Pause>>(
        lazy: false,
        create: (_) =>
            _collection<Pause>('/pauses', pauseFromJson, pauseToJson),
      ),
      BlocProvider<CollectionCubit<CheckIn>>(
        lazy: false,
        create: (_) =>
            _collection<CheckIn>('/checkins', checkInFromJson, checkInToJson),
      ),
      BlocProvider<CollectionCubit<Challenge>>(
        lazy: false,
        create: (_) => _collection<Challenge>(
          '/challenges',
          challengeFromJson,
          challengeToJson,
        ),
      ),
    ],
    home: const CelebrationHost(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Today',
            icon: Icons.donut_large_rounded,
            page: TodayPage(),
          ),
          ShellTab(
            label: 'Habits',
            icon: Icons.loop_rounded,
            page: HabitsPage(),
          ),
          ShellTab(
            label: 'Challenges',
            icon: Icons.flag_outlined,
            selectedIcon: Icons.flag_rounded,
            page: ChallengesPage(),
          ),
          ShellTab(
            label: 'Insights',
            icon: Icons.insights_rounded,
            page: InsightsPage(),
          ),
        ],
      ),
    ),
  );
}
