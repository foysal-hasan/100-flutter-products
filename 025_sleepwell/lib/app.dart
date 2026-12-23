import 'package:sleepwell/core/core.dart';

import 'data/local_store.dart';
import 'data/repositories.dart';
import 'domain/night.dart';
import 'domain/schedule.dart';
import 'presentation/cubits/sleep_cubits.dart';
import 'presentation/pages/bedtime_page.dart';
import 'presentation/pages/diary_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/trends_page.dart';
import 'presentation/widgets/intro_art.dart';

class SleepwellApp extends StatelessWidget {
  const SleepwellApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'SleepWell',
    brand: const Brand(
      color: Color(0xFF4338CA),
      accent: Color(0xFFF2C879),
      font: BrandFont.plusJakartaSans,
      radius: 24,
      darkBackground: Color(0xFF0B0B1E),
      defaultMode: ThemeMode.dark,
    ),
    requiresAccount: true,
    authArtwork: const MoonArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.nightlight_rounded,
        title: 'Every night, a moon',
        body:
            'A great night is a full moon. See at a glance how your month really went.',
        artwork: MoonArt(),
      ),
      IntroSlide(
        icon: Icons.science_rounded,
        title: 'Find out what keeps you up',
        body:
            'Tag your evenings and SleepWell compares the nights with and without each habit.',
        artwork: HabitArt(),
      ),
    ],
    providers: [
      BlocProvider<PlanCubit>(create: (_) => PlanCubit(LocalStore(services))),
      BlocProvider<SleepSessionCubit>(
        create: (_) => SleepSessionCubit(LocalStore(services)),
      ),
      BlocProvider<NoticesSeenCubit>(
        create: (_) => NoticesSeenCubit(LocalStore(services)),
      ),
      BlocProvider<CollectionCubit<Night>>(
        lazy: false,
        create: (_) => CollectionCubit(nightRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Nap>>(
        lazy: false,
        create: (_) => CollectionCubit(napRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Dream>>(
        lazy: false,
        create: (_) => CollectionCubit(dreamRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RoutineStep>>(
        lazy: false,
        create: (_) => CollectionCubit(routineRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RoutineLog>>(
        lazy: false,
        create: (_) => CollectionCubit(routineLogRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Night',
          icon: Icons.nightlight_outlined,
          selectedIcon: Icons.nightlight,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Diary',
          icon: Icons.menu_book_rounded,
          page: DiaryPage(),
        ),
        ShellTab(
          label: 'Bedtime',
          icon: Icons.alarm_rounded,
          page: BedtimePage(),
        ),
        ShellTab(
          label: 'Trends',
          icon: Icons.show_chart_rounded,
          page: TrendsPage(),
        ),
      ],
    ),
  );
}
