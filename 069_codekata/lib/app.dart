import 'package:codekata/core/core.dart';

import 'data/mappers.dart';
import 'domain/challenge.dart';
import 'domain/kata.dart';
import 'domain/progress.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/challenges_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/progress_page.dart';
import 'presentation/pages/quizzes_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class CodekataApp extends StatelessWidget {
  const CodekataApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'CodeKata',
    brand: const Brand(
      color: Color(0xFF10B981),
      accent: Color(0xFFA78BFA),
      font: BrandFont.spaceGrotesk,
      radius: 8,
      darkBackground: Color(0xFF0B1210),
      defaultMode: ThemeMode.dark,
    ),
    requiresAccount: true,
    authArtwork: const EditorArtwork(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.terminal_rounded,
        title: 'Write code on the bus',
        body:
            'Small functions, real tests. Everything runs on your phone, even offline.',
        artwork: EditorArtwork(),
      ),
      IntroSlide(
        icon: Icons.psychology_rounded,
        title: 'Predict, then learn why',
        body:
            'Questions on Dart, Python, JavaScript and SQL come back just before you forget them.',
      ),
      IntroSlide(
        icon: Icons.workspace_premium_rounded,
        title: 'From 8 kyu to black belt',
        body:
            'Earn points for solving things on your own and watch your rank rise.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Challenge>>(
        lazy: false,
        create: (_) => CollectionCubit(challengeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Attempt>>(
        lazy: false,
        create: (_) => CollectionCubit(attemptRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Kata>>(
        lazy: false,
        create: (_) => CollectionCubit(questionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Recall>>(
        lazy: false,
        create: (_) => CollectionCubit(recallRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Concept>>(
        lazy: false,
        create: (_) => CollectionCubit(conceptRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PracticeDay>>(
        lazy: false,
        create: (_) => CollectionCubit(dayRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Snippet>>(
        lazy: false,
        create: (_) => CollectionCubit(snippetRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SprintResult>>(
        lazy: false,
        create: (_) => CollectionCubit(sprintRepository(services.api)),
      ),
      BlocProvider<DojoSettingsCubit>(
        create: (_) => DojoSettingsCubit(services),
      ),
    ],
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Start',
          icon: Icons.terminal_rounded,
          page: const HomePage(),
          badge: (context) => context
              .watch<CollectionCubit<Recall>>()
              .items
              .where((r) => r.isDue(DateTime.now()))
              .length,
        ),
        const ShellTab(
          label: 'Challenges',
          icon: Icons.code_rounded,
          page: ChallengesPage(),
        ),
        const ShellTab(
          label: 'Quizzes',
          icon: Icons.quiz_outlined,
          selectedIcon: Icons.quiz_rounded,
          page: QuizzesPage(),
        ),
        const ShellTab(
          label: 'Library',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          page: LibraryPage(),
        ),
        const ShellTab(
          label: 'Progress',
          icon: Icons.insights_rounded,
          page: ProgressPage(),
        ),
      ],
    ),
  );
}
