import 'package:focusdial/core/core.dart';

import 'data/mappers.dart';
import 'data/timer_store.dart';
import 'domain/focus.dart';
import 'domain/plan.dart';
import 'presentation/cubits/last_session_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/cubits/timer_cubit.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/tasks_page.dart';
import 'presentation/pages/timer_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'presentation/widgets/timer_host.dart';

class FocusdialApp extends StatelessWidget {
  const FocusdialApp({
    super.key,
    required this.services,
    this.clock = DateTime.now,
  });

  final AppServices services;

  /// Time source of the timer. Replaced in tests.
  final DateTime Function() clock;

  static const _brand = Brand(
    color: Color(0xFFDC2626),
    font: BrandFont.spaceGrotesk,
    radius: 10,
    defaultMode: ThemeMode.dark,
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

  TimerCubit _timer(BuildContext context) {
    final sessions = context.read<CollectionCubit<FocusSession>>();
    final last = context.read<LastSessionCubit>();
    final prefs = context.read<PrefsCubit>();
    return TimerCubit(
      onSession: (session) {
        sessions.add(session);
        last.show(session);
      },
      onChanged: TimerStore(services).write,
      now: clock,
      autoStart: (phase) =>
          phase == Phase.focus ? prefs.state.autoFocus : prefs.state.autoBreaks,
    );
  }

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'FocusDial',
    brand: _brand,
    intro: const [
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'Turn, and begin',
        body: 'Set the dial like a kitchen timer and give one task your time.',
        artwork: DialArt(),
      ),
      IntroSlide(
        icon: Icons.event_rounded,
        title: 'Plan in rounds, not hours',
        body: 'Book tasks into your day and see when it really ends.',
      ),
      IntroSlide(
        icon: Icons.insights_rounded,
        title: 'Learn how you focus',
        body: 'Find your best hours and the things that pull you away.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<LastSessionCubit>(create: (_) => LastSessionCubit()),
      BlocProvider<CollectionCubit<TimerPreset>>(
        lazy: false,
        create: (_) =>
            _collection<TimerPreset>('/presets', presetFromJson, presetToJson),
      ),
      BlocProvider<CollectionCubit<Project>>(
        lazy: false,
        create: (_) =>
            _collection<Project>('/projects', projectFromJson, projectToJson),
      ),
      BlocProvider<CollectionCubit<FocusTask>>(
        lazy: false,
        create: (_) =>
            _collection<FocusTask>('/tasks', taskFromJson, taskToJson),
      ),
      BlocProvider<CollectionCubit<PlanBlock>>(
        lazy: false,
        create: (_) =>
            _collection<PlanBlock>('/plan', blockFromJson, blockToJson),
      ),
      BlocProvider<CollectionCubit<FocusSession>>(
        lazy: false,
        create: (_) => _collection<FocusSession>(
          '/sessions',
          sessionFromJson,
          sessionToJson,
        ),
      ),
      BlocProvider<TimerCubit>(create: _timer),
    ],
    home: TimerHost(
      store: TimerStore(services),
      child: const AppShell(
        tabs: [
          ShellTab(
            label: 'Focus',
            icon: Icons.timer_outlined,
            selectedIcon: Icons.timer_rounded,
            page: TimerPage(),
          ),
          ShellTab(
            label: 'Plan',
            icon: Icons.event_note_outlined,
            selectedIcon: Icons.event_note_rounded,
            page: PlanPage(),
          ),
          ShellTab(
            label: 'Tasks',
            icon: Icons.checklist_rounded,
            page: TasksPage(),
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
