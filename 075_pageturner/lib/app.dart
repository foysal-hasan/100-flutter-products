import 'package:pageturner/core/core.dart';

import 'data/mappers.dart';
import 'domain/annotations.dart';
import 'domain/book.dart';
import 'domain/habit.dart';
import 'domain/progress.dart';
import 'domain/vocabulary.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/notebook_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class PageturnerApp extends StatelessWidget {
  const PageturnerApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json) fromJson,
    Json Function(T) toJson,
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
    title: 'PageTurner',
    brand: const Brand(
      color: Color(0xFF92400E),
      accent: Color(0xFF4A8560),
      font: BrandFont.dmSans,
      radius: 14,
      lightBackground: Color(0xFFFAF5EC),
    ),
    providers: [
      _collection<Book>('/books', bookFromJson, bookToJson),
      _collection<ReadingProgress>(
        '/progress',
        progressFromJson,
        progressToJson,
      ),
      _collection<Bookmark>('/bookmarks', bookmarkFromJson, bookmarkToJson),
      _collection<Highlight>('/highlights', highlightFromJson, highlightToJson),
      _collection<Shelf>('/shelves', shelfFromJson, shelfToJson),
      _collection<Word>('/words', wordFromJson, wordToJson),
      _collection<ReadingDay>('/days', dayFromJson, dayToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.auto_stories_rounded,
        artwork: ShelfArtwork(),
        title: 'A quiet place for good stories',
        body:
            'Pages that fit your eyes, and a place that is kept on every line.',
      ),
      IntroSlide(
        icon: Icons.border_color_rounded,
        artwork: PageArtwork(),
        title: 'Hold on to a sentence',
        body:
            'Press and hold to highlight, add a note or look up a word, then '
            'practise the words you kept.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ShelfArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Read',
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories_rounded,
          page: HomePage(),
        ),
        ShellTab(label: 'Library', icon: Icons.shelves, page: LibraryPage()),
        ShellTab(
          label: 'Discover',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: DiscoverPage(),
        ),
        ShellTab(
          label: 'Notebook',
          icon: Icons.edit_note_rounded,
          page: NotebookPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
