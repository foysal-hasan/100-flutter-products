import 'package:newswire/core/core.dart';

import 'data/article_mapper.dart';
import 'data/reader_mappers.dart';
import 'domain/alerts.dart';
import 'domain/article.dart';
import 'domain/comment.dart';
import 'domain/follow.dart';
import 'domain/library.dart';
import 'domain/live_story.dart';
import 'domain/reading.dart';
import 'domain/reporter.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/for_you_page.dart';
import 'presentation/pages/front_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/you_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class NewswireApp extends StatelessWidget {
  const NewswireApp({super.key, required this.services});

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
    title: 'Newswire',
    brand: const Brand(
      color: Color(0xFFB91C1C),
      accent: Color(0xFF1E3A5F),
      font: BrandFont.playfairDisplay,
      radius: 4,
      lightBackground: Color(0xFFFBF8F3),
    ),
    providers: [
      _collection<Article>('/articles', articleFromJson, articleToJson),
      _collection<Reporter>('/reporters', reporterFromJson, reporterToJson),
      _collection<LiveStory>(
        '/liveStories',
        liveStoryFromJson,
        liveStoryToJson,
      ),
      _collection<Follow>('/follows', followFromJson, followToJson),
      _collection<Reading>('/readings', readingFromJson, readingToJson),
      _collection<ReadingList>(
        '/readingLists',
        readingListFromJson,
        readingListToJson,
      ),
      _collection<Highlight>('/highlights', highlightFromJson, highlightToJson),
      _collection<Comment>('/comments', commentFromJson, commentToJson),
      _collection<KeywordAlert>(
        '/keywordAlerts',
        keywordFromJson,
        keywordToJson,
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.newspaper_rounded,
        artwork: FrontPageArtwork(),
        title: 'News worth sitting down for',
        body:
            'Careful reporting from twelve correspondents, and a briefing that '
            'ends when you are up to date.',
      ),
      IntroSlide(
        icon: Icons.border_color_rounded,
        artwork: HighlightArtwork(),
        title: 'Keep the good lines',
        body: 'Highlight a paragraph, add a note and find it again in seconds.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const FrontPageArtwork(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Today',
          icon: Icons.newspaper_rounded,
          page: FrontPage(),
        ),
        const ShellTab(
          label: 'For you',
          icon: Icons.auto_awesome_outlined,
          selectedIcon: Icons.auto_awesome_rounded,
          page: ForYouPage(),
        ),
        const ShellTab(
          label: 'Search',
          icon: Icons.search_rounded,
          page: SearchPage(),
        ),
        ShellTab(
          label: 'Library',
          icon: Icons.bookmark_outline_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: const LibraryPage(),
          badge: (context) => context.select<CollectionCubit<Article>, int>(
            (c) => c.items.where((a) => a.isSaved).length,
          ),
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: YouPage(),
        ),
      ],
    ),
  );
}
