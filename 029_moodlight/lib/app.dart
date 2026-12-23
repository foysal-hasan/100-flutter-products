import 'package:moodlight/core/core.dart';

import 'data/mappers.dart';
import 'domain/activity.dart';
import 'domain/calm.dart';
import 'domain/mood_entry.dart';
import 'domain/reflection.dart';
import 'presentation/cubits/lock_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/calendar_page.dart';
import 'presentation/pages/calm_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/journal_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'presentation/widgets/lock_gate.dart';

class MoodlightApp extends StatelessWidget {
  const MoodlightApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFFD6558A),
    accent: Color(0xFF8B7CF6),
    font: BrandFont.outfit,
    radius: 28,
    lightBackground: Color(0xFFFFF7FA),
    darkBackground: Color(0xFF17111A),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Moodlight',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArt(),
    intro: const [
      IntroSlide(
        icon: Icons.mood_rounded,
        artwork: IntroFacesArt(),
        title: 'Name how you feel',
        body: 'A face, a few words, what you did. Ten seconds is enough.',
      ),
      IntroSlide(
        icon: Icons.grid_view_rounded,
        artwork: IntroPixelsArt(),
        title: 'See the year in colour',
        body: 'Every day becomes a pixel, and patterns begin to show.',
      ),
      IntroSlide(
        icon: Icons.self_improvement_rounded,
        title: 'Take a breath',
        body: 'Guided breathing and your own support plan for heavier days.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<LockCubit>(create: (_) => LockCubit(services)),
      BlocProvider<CollectionCubit<MoodEntry>>(
        lazy: false,
        create: (_) => CollectionCubit<MoodEntry>(
          RestRepository<MoodEntry>(
            api: services.api,
            path: '/moods',
            fromJson: moodFromJson,
            toJson: moodToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Activity>>(
        lazy: false,
        create: (_) => CollectionCubit<Activity>(
          RestRepository<Activity>(
            api: services.api,
            path: '/activities',
            fromJson: activityFromJson,
            toJson: activityToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Goal>>(
        lazy: false,
        create: (_) => CollectionCubit<Goal>(
          RestRepository<Goal>(
            api: services.api,
            path: '/goals',
            fromJson: goalFromJson,
            toJson: goalToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Reflection>>(
        lazy: false,
        create: (_) => CollectionCubit<Reflection>(
          RestRepository<Reflection>(
            api: services.api,
            path: '/reflections',
            fromJson: reflectionFromJson,
            toJson: reflectionToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<CalmSession>>(
        lazy: false,
        create: (_) => CollectionCubit<CalmSession>(
          RestRepository<CalmSession>(
            api: services.api,
            path: '/sessions',
            fromJson: sessionFromJson,
            toJson: sessionToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<SupportItem>>(
        lazy: false,
        create: (_) => CollectionCubit<SupportItem>(
          RestRepository<SupportItem>(
            api: services.api,
            path: '/support',
            fromJson: supportFromJson,
            toJson: supportToJson,
          ),
        ),
      ),
    ],
    home: const LockGate(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Today',
            icon: Icons.wb_twilight_rounded,
            page: TodayPage(),
          ),
          ShellTab(
            label: 'Calendar',
            icon: Icons.grid_view_rounded,
            page: CalendarPage(),
          ),
          ShellTab(
            label: 'Journal',
            icon: Icons.menu_book_rounded,
            page: JournalPage(),
          ),
          ShellTab(
            label: 'Insights',
            icon: Icons.auto_graph_rounded,
            page: InsightsPage(),
          ),
          ShellTab(
            label: 'Calm',
            icon: Icons.self_improvement_rounded,
            page: CalmPage(),
          ),
        ],
      ),
    ),
  );
}
