import 'package:taskflow/core/core.dart';

import 'data/mappers.dart';
import 'domain/planning.dart';
import 'domain/project.dart';
import 'domain/task.dart';
import 'domain/task_filter.dart';
import 'presentation/cubits/planner_cubit.dart';
import 'presentation/pages/browse_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/pages/upcoming_page.dart';
import 'presentation/widgets/intro_art.dart';

class TaskflowApp extends StatelessWidget {
  const TaskflowApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFF4F46E5),
    accent: Color(0xFFF59E0B),
    font: BrandFont.inter,
    radius: 14,
  );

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
    title: 'TaskFlow',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const PlannerArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.wb_sunny_rounded,
        title: 'A day that fits',
        body:
            'Give tasks an estimate and see at once whether today is realistic.',
        artwork: PlannerArt(),
      ),
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'Type it like you say it',
        body:
            '"Call Lena tomorrow 14:30 #website" becomes a dated task in the '
            'right project.',
      ),
      IntroSlide(
        icon: Icons.auto_fix_high_rounded,
        title: 'Never carry a stale list',
        body: 'Plan my day walks you through overdue work one card at a time.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Task>>(
        lazy: false,
        create: (_) => _collection<Task>('/tasks', taskFromJson, taskToJson),
      ),
      BlocProvider<CollectionCubit<Project>>(
        lazy: false,
        create: (_) =>
            _collection<Project>('/projects', projectFromJson, projectToJson),
      ),
      BlocProvider<CollectionCubit<Label>>(
        lazy: false,
        create: (_) =>
            _collection<Label>('/labels', labelFromJson, labelToJson),
      ),
      BlocProvider<CollectionCubit<TaskFilter>>(
        lazy: false,
        create: (_) =>
            _collection<TaskFilter>('/filters', filterFromJson, filterToJson),
      ),
      BlocProvider<CollectionCubit<ProjectTemplate>>(
        lazy: false,
        create: (_) => _collection<ProjectTemplate>(
          '/templates',
          templateFromJson,
          templateToJson,
        ),
      ),
      BlocProvider<PlannerCubit>(create: (_) => PlannerCubit(services)),
    ],
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.wb_sunny_outlined,
          selectedIcon: Icons.wb_sunny_rounded,
          page: const TodayPage(),
          badge: (context) => overdueTasks(
            context.watch<CollectionCubit<Task>>().state.items,
            DateTime.now(),
          ).length,
        ),
        const ShellTab(
          label: 'Upcoming',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          page: UpcomingPage(),
        ),
        const ShellTab(
          label: 'Browse',
          icon: Icons.folder_outlined,
          selectedIcon: Icons.folder_rounded,
          page: BrowsePage(),
        ),
        const ShellTab(
          label: 'Insights',
          icon: Icons.insights_outlined,
          selectedIcon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
