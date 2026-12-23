import 'package:hydrate/core/core.dart';

import 'data/prefs_store.dart';
import 'data/repositories.dart';
import 'domain/hydration.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/drinks_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class HydrateApp extends StatelessWidget {
  const HydrateApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Hydrate',
    brand: const Brand(
      color: Color(0xFF0EA5E9),
      accent: Color(0xFFF97316),
      font: BrandFont.outfit,
      radius: 28,
      lightBackground: Color(0xFFF1FAFE),
      darkBackground: Color(0xFF06141F),
    ),
    intro: const [
      IntroSlide(
        icon: Icons.water_drop_rounded,
        title: 'Watch the day fill up',
        body:
            'One tap per glass. The orange mark shows where you should be by now.',
        artwork: VesselArt(),
      ),
      IntroSlide(
        icon: Icons.coffee_rounded,
        title: 'Every drink counts, fairly',
        body:
            'Coffee, tea and juice add their real share, with caffeine and sugar tracked for you.',
        artwork: DrinksArt(),
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(PrefsStore(services))),
      BlocProvider<CollectionCubit<Drink>>(
        lazy: false,
        create: (_) => CollectionCubit(drinkRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Beverage>>(
        lazy: false,
        create: (_) => CollectionCubit(beverageRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Cup>>(
        lazy: false,
        create: (_) => CollectionCubit(cupRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<GoalChange>>(
        lazy: false,
        create: (_) => CollectionCubit(goalRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<DayBoost>>(
        lazy: false,
        create: (_) => CollectionCubit(boostRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.water_drop_outlined,
          selectedIcon: Icons.water_drop,
          page: TodayPage(),
        ),
        ShellTab(
          label: 'History',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: HistoryPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.bar_chart_rounded,
          page: InsightsPage(),
        ),
        ShellTab(
          label: 'Drinks',
          icon: Icons.local_cafe_outlined,
          selectedIcon: Icons.local_cafe,
          page: DrinksPage(),
        ),
      ],
    ),
  );
}
