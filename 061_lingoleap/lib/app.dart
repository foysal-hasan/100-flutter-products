import 'package:lingoleap/core/core.dart';

import 'data/mappers.dart';
import 'domain/league.dart';
import 'domain/lesson.dart';
import 'domain/learner.dart';
import 'domain/session.dart';
import 'domain/story.dart';
import 'domain/word.dart';
import 'presentation/cubits/learner_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/league_page.dart';
import 'presentation/pages/path_page.dart';
import 'presentation/pages/practice_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/words_page.dart';
import 'presentation/widgets/intro_artwork.dart';

const _brand = Brand(
  color: Color(0xFF22C55E),
  accent: Color(0xFFF59E0B),
  font: BrandFont.outfit,
  radius: 22,
);

class LingoLeapApp extends StatelessWidget {
  const LingoLeapApp({super.key, required this.services});

  final AppServices services;

  /// App-wide collection, loaded at start because sessions write to several.
  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson, [
    Json Function(T item) toJson = readOnly,
  ]) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'LingoLeap',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.school_rounded,
        title: 'Spanish in small leaps',
        body:
            'Four-minute lessons with Lupo take you from hola to telling '
            'stories about your trip.',
        artwork: LessonArtwork(),
      ),
      IntroSlide(
        icon: Icons.psychology_rounded,
        title: 'Remember for good',
        body:
            'Every word returns just before you would forget it, so reviews '
            'stay short.',
        artwork: MemoryArtwork(),
      ),
      IntroSlide(
        icon: Icons.local_fire_department_rounded,
        title: 'Keep the streak alive',
        body:
            'Daily quests, medals and a weekly league give you a reason to '
            'come back.',
        artwork: LeagueArtwork(),
      ),
    ],
    providers: [
      _collection<CourseUnit>('/units', unitFromJson),
      _collection<Lesson>('/lessons', lessonFromJson),
      _collection<Word>('/words', wordFromJson),
      _collection<Story>('/stories', storyFromJson),
      _collection<Rival>('/rivals', rivalFromJson),
      _collection<WordMemory>('/memories', memoryFromJson, memoryToJson),
      _collection<SessionRecord>('/sessions', sessionFromJson, sessionToJson),
      BlocProvider<LearnerCubit>(
        lazy: false,
        create: (_) => LearnerCubit(
          RestRepository<Learner>(
            api: services.api,
            path: '/learners',
            fromJson: learnerFromJson,
            toJson: learnerToJson,
          ),
        ),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(label: 'Learn', icon: Icons.route_outlined, page: PathPage()),
        ShellTab(
          label: 'Practise',
          icon: Icons.fitness_center_rounded,
          page: PracticePage(),
        ),
        ShellTab(
          label: 'Words',
          icon: Icons.translate_rounded,
          page: WordsPage(),
        ),
        ShellTab(
          label: 'League',
          icon: Icons.shield_outlined,
          selectedIcon: Icons.shield_rounded,
          page: LeaguePage(),
        ),
        ShellTab(
          label: 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
