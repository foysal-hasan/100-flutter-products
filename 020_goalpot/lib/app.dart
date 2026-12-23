import 'package:goalpot/core/core.dart';

import 'data/repositories.dart';
import 'domain/goal.dart';
import 'domain/rule.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/autosave_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/pots_page.dart';
import 'presentation/widgets/autosave_runner.dart';
import 'presentation/widgets/intro_art.dart';

class GoalPotApp extends StatelessWidget {
  const GoalPotApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'GoalPot',
    brand: const Brand(
      color: Color(0xFF7C3AED),
      accent: Color(0xFFF59E0B),
      font: BrandFont.plusJakartaSans,
      radius: 28,
      lightBackground: Color(0xFFF7F3FF),
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Goal>>(
        lazy: false,
        create: (_) => CollectionCubit(goalRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Entry>>(
        lazy: false,
        create: (_) => CollectionCubit(entryRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SaveRule>>(
        lazy: false,
        create: (_) => CollectionCubit(ruleRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.savings_rounded,
        title: 'A jar for every dream',
        body: 'Give each goal its own pot and a date, then watch it fill up.',
        artwork: ShelfArt(),
      ),
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'Small change, big jars',
        body:
            'Fixed amounts, rounded-up purchases and skipped treats add up on their own.',
        artwork: RulesArt(),
      ),
      IntroSlide(
        icon: Icons.flag_rounded,
        title: 'Know if you will make it',
        body:
            'GoalPot compares your pace with your date and shows what to change.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ShelfArt(),
    home: const AutosaveRunner(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Pots',
            icon: Icons.savings_outlined,
            selectedIcon: Icons.savings,
            page: PotsPage(),
          ),
          ShellTab(
            label: 'Plan',
            icon: Icons.flag_outlined,
            selectedIcon: Icons.flag,
            page: PlanPage(),
          ),
          ShellTab(
            label: 'Autosave',
            icon: Icons.bolt_outlined,
            selectedIcon: Icons.bolt_rounded,
            page: AutosavePage(),
          ),
          ShellTab(
            label: 'Insights',
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            page: InsightsPage(),
          ),
        ],
      ),
    ),
  );
}
