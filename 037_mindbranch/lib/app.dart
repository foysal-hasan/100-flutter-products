import 'package:mindbranch/core/core.dart';

import 'data/map_repository.dart';
import 'domain/library.dart';
import 'domain/mind_map.dart';
import 'presentation/cubits/history_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/ideas_page.dart';
import 'presentation/pages/maps_page.dart';
import 'presentation/pages/tasks_page.dart';
import 'presentation/pages/templates_page.dart';
import 'presentation/widgets/brand_artwork.dart';

class MindBranchApp extends StatelessWidget {
  const MindBranchApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'MindBranch',
    brand: const Brand(
      color: Color(0xFF9333EA),
      accent: Color(0xFFF59E0B),
      font: BrandFont.sora,
      radius: 24,
    ),
    providers: [
      BlocProvider<CollectionCubit<MindMap>>(
        lazy: false,
        create: (_) => CollectionCubit(mapRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<MapFolder>>(
        lazy: false,
        create: (_) => CollectionCubit(folderRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<MapVersion>>(
        lazy: false,
        create: (_) => CollectionCubit(versionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<MapTemplate>>(
        lazy: false,
        create: (_) => CollectionCubit(templateRepository(services.api)),
      ),
      BlocProvider<HistoryCubit>(
        create: (context) =>
            HistoryCubit(context.read<CollectionCubit<MindMap>>()),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.hub_rounded,
        title: 'Think in branches, not lines',
        body:
            'Start with one idea and let the rest grow around it. The map '
            'arranges itself.',
        artwork: SampleMapArtwork(),
      ),
      IntroSlide(
        icon: Icons.timer_outlined,
        title: 'Empty your head in five minutes',
        body: 'Brainstorm against the clock, then sort the result on a map.',
      ),
      IntroSlide(
        icon: Icons.task_alt_rounded,
        title: 'Ideas that get done',
        body:
            'Give any idea a due date and follow it from one list across all '
            'your maps.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const SampleMapArtwork(radius: 28),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Maps',
          icon: Icons.hub_outlined,
          selectedIcon: Icons.hub,
          page: MapsPage(),
        ),
        ShellTab(
          label: 'Tasks',
          icon: Icons.task_alt_outlined,
          page: TasksPage(),
          badge: TasksPage.urgentCount,
        ),
        ShellTab(
          label: 'Ideas',
          icon: Icons.lightbulb_outline_rounded,
          selectedIcon: Icons.lightbulb_rounded,
          page: IdeasPage(),
        ),
        ShellTab(
          label: 'Templates',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          page: TemplatesPage(),
        ),
      ],
    ),
  );
}
