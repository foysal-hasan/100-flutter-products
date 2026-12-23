import 'package:wordsmith/core/core.dart';

import 'data/mappers.dart';
import 'domain/progress.dart';
import 'domain/quiz.dart';
import 'domain/review.dart';
import 'domain/sentence.dart';
import 'domain/word.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/lists_page.dart';
import 'presentation/pages/practice_page.dart';
import 'presentation/pages/progress_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class WordsmithApp extends StatelessWidget {
  const WordsmithApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Wordsmith',
    brand: const Brand(
      color: Color(0xFFB45309),
      accent: Color(0xFF3F6212),
      font: BrandFont.playfairDisplay,
      radius: 6,
      lightBackground: Color(0xFFFBF6EC),
      darkBackground: Color(0xFF191510),
    ),
    requiresAccount: true,
    authArtwork: const MastheadArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.menu_book_rounded,
        title: 'One good word a day',
        body: 'With its sound, its story and a sentence worth stealing.',
        artwork: EntryArtwork(),
      ),
      IntroSlide(
        icon: Icons.insights_rounded,
        title: 'Remember them for good',
        body: 'Reviews come back at growing intervals, just before you forget.',
        artwork: IntervalArtwork(),
      ),
      IntroSlide(
        icon: Icons.edit_note_rounded,
        title: 'Make them yours',
        body: 'Collect words in lists and write your own sentences with them.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Word>>(
        lazy: false,
        create: (_) => CollectionCubit(wordRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Root>>(
        lazy: false,
        create: (_) => CollectionCubit(rootRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WordList>>(
        lazy: false,
        create: (_) => CollectionCubit(wordListRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<StudyDay>>(
        lazy: false,
        create: (_) => CollectionCubit(dayRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Sentence>>(
        lazy: false,
        create: (_) => CollectionCubit(sentenceRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<QuizResult>>(
        lazy: false,
        create: (_) => CollectionCubit(resultRepository(services.api)),
      ),
      BlocProvider<ReaderSettingsCubit>(
        create: (_) => ReaderSettingsCubit(services),
      ),
      BlocProvider<RecentWordsCubit>(create: (_) => RecentWordsCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories_rounded,
          page: TodayPage(),
        ),
        ShellTab(
          label: 'Dictionary',
          icon: Icons.search_rounded,
          page: SearchPage(),
        ),
        ShellTab(
          label: 'Practice',
          icon: Icons.style_outlined,
          selectedIcon: Icons.style_rounded,
          page: PracticePage(),
        ),
        ShellTab(
          label: 'Lists',
          icon: Icons.bookmarks_outlined,
          selectedIcon: Icons.bookmarks_rounded,
          page: ListsPage(),
        ),
        ShellTab(
          label: 'Progress',
          icon: Icons.insights_rounded,
          page: ProgressPage(),
        ),
      ],
    ),
  );
}
