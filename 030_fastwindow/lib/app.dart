import 'package:fastwindow/core/core.dart';

import 'data/mappers.dart';
import 'domain/challenge.dart';
import 'domain/fast.dart';
import 'domain/intake.dart';
import 'domain/schedule.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/diary_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/schedule_page.dart';
import 'presentation/pages/timer_page.dart';
import 'presentation/widgets/intro_art.dart';

class FastWindowApp extends StatelessWidget {
  const FastWindowApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFFEA580C),
    accent: Color(0xFF6D5BD0),
    font: BrandFont.sora,
    bodyFont: BrandFont.dmSans,
    radius: 18,
    lightBackground: Color(0xFFFFFAF5),
    darkBackground: Color(0xFF14100D),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'FastWindow',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArt(),
    intro: const [
      IntroSlide(
        icon: Icons.timelapse_rounded,
        artwork: IntroTimerArt(),
        title: 'A calm fasting timer',
        body: 'See how far you are and end whenever it feels right.',
      ),
      IntroSlide(
        icon: Icons.restaurant_rounded,
        artwork: IntroDialArt(),
        title: 'Your whole day on one dial',
        body: 'Fasting, meals and water together. No calories, no weight.',
      ),
      IntroSlide(
        icon: Icons.event_repeat_rounded,
        title: 'A week that fits your life',
        body: 'Plan each day on its own, with rest days that keep your streak.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Fast>>(
        lazy: false,
        create: (_) => CollectionCubit<Fast>(
          RestRepository<Fast>(
            api: services.api,
            path: '/fasts',
            fromJson: fastFromJson,
            toJson: fastToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<FastNote>>(
        lazy: false,
        create: (_) => CollectionCubit<FastNote>(
          RestRepository<FastNote>(
            api: services.api,
            path: '/notes',
            fromJson: noteFromJson,
            toJson: noteToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<DayPlan>>(
        lazy: false,
        create: (_) => CollectionCubit<DayPlan>(
          RestRepository<DayPlan>(
            api: services.api,
            path: '/schedule',
            fromJson: planFromJson,
            toJson: planToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Drink>>(
        lazy: false,
        create: (_) => CollectionCubit<Drink>(
          RestRepository<Drink>(
            api: services.api,
            path: '/drinks',
            fromJson: drinkFromJson,
            toJson: drinkToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Meal>>(
        lazy: false,
        create: (_) => CollectionCubit<Meal>(
          RestRepository<Meal>(
            api: services.api,
            path: '/meals',
            fromJson: mealFromJson,
            toJson: mealToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Challenge>>(
        lazy: false,
        create: (_) => CollectionCubit<Challenge>(
          RestRepository<Challenge>(
            api: services.api,
            path: '/challenges',
            fromJson: challengeFromJson,
            toJson: challengeToJson,
          ),
        ),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Timer',
          icon: Icons.timelapse_rounded,
          page: TimerPage(),
        ),
        ShellTab(
          label: 'Diary',
          icon: Icons.restaurant_outlined,
          selectedIcon: Icons.restaurant_rounded,
          page: DiaryPage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_repeat_rounded,
          page: SchedulePage(),
        ),
        ShellTab(
          label: 'History',
          icon: Icons.history_rounded,
          page: HistoryPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
