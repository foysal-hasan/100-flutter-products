import 'package:quizarena/core/core.dart';

import 'data/mappers.dart';
import 'domain/duel.dart';
import 'domain/game_record.dart';
import 'domain/player.dart';
import 'domain/question.dart';
import 'domain/quiz.dart';
import 'presentation/cubits/player_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/arena_page.dart';
import 'presentation/pages/duels_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/ranks_page.dart';
import 'presentation/pages/studio_page.dart';
import 'presentation/widgets/intro_artwork.dart';

const _brand = Brand(
  color: Color(0xFF9333EA),
  accent: Color(0xFFFACC15),
  font: BrandFont.sora,
  radius: 14,
  darkBackground: Color(0xFF140A24),
  defaultMode: ThemeMode.dark,
);

class QuizArenaApp extends StatelessWidget {
  const QuizArenaApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => BlocProvider<CollectionCubit<T>>(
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
    title: 'QuizArena',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const CategoriesArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'Think fast',
        body:
            'Quick answers and hot streaks score more. Every question comes '
            'with a fact worth keeping.',
        artwork: QuestionArtwork(),
      ),
      IntroSlide(
        icon: Icons.sports_mma_rounded,
        title: 'Challenge your friends',
        body:
            'Same five questions, 48 hours each. Play your half on the bus and '
            'see who knew more.',
        artwork: DuelArtwork(),
      ),
    ],
    providers: [
      _collection<Question>('/questions', questionFromJson, questionToJson),
      _collection<Quiz>('/quizzes', quizFromJson, quizToJson),
      _collection<GameRecord>('/games', gameFromJson, gameToJson),
      _collection<Duel>('/duels', duelFromJson, duelToJson),
      _collection<Rival>('/rivals', rivalFromJson, rivalToJson),
      BlocProvider<PlayerCubit>(
        lazy: false,
        create: (_) => PlayerCubit(
          RestRepository<Player>(
            api: services.api,
            path: '/players',
            fromJson: playerFromJson,
            toJson: playerToJson,
          ),
        ),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(label: 'Arena', icon: Icons.bolt_rounded, page: ArenaPage()),
        ShellTab(
          label: 'Duels',
          icon: Icons.sports_mma_rounded,
          page: DuelsPage(),
        ),
        ShellTab(
          label: 'Ranks',
          icon: Icons.leaderboard_rounded,
          page: RanksPage(),
        ),
        ShellTab(
          label: 'Studio',
          icon: Icons.edit_note_rounded,
          page: StudioPage(),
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
