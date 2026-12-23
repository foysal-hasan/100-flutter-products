import 'package:cinelog/core/core.dart';

import 'data/mappers.dart';
import 'domain/community.dart';
import 'domain/film.dart';
import 'domain/film_list.dart';
import 'domain/viewing.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/diary_page.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/friends_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/watchlist_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class CinelogApp extends StatelessWidget {
  const CinelogApp({super.key, required this.services});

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
    title: 'CineLog',
    brand: const Brand(
      color: Color(0xFFE50914),
      accent: Color(0xFFF5C518),
      font: BrandFont.outfit,
      radius: 12,
      darkBackground: Color(0xFF101014),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Film>('/films', filmFromJson, filmToJson),
      _collection<Viewing>('/viewings', viewingFromJson, viewingToJson),
      _collection<FilmList>('/lists', listFromJson, listToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<MemberReview>('/reviews', reviewFromJson, reviewToJson),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.local_movies_rounded,
        artwork: PosterWallArtwork(),
        title: 'Remember every film',
        body:
            'Keep a diary of what you watched, where, with whom, and how it felt.',
      ),
      IntroSlide(
        icon: Icons.star_rounded,
        artwork: EntryArtwork(),
        title: 'Half stars, whole opinions',
        body:
            'Rate, review and rewatch. Compare notes with friends who share your '
            'taste, or do not.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const PosterWallArtwork(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Diary',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          page: DiaryPage(),
        ),
        const ShellTab(
          label: 'Films',
          icon: Icons.movie_outlined,
          selectedIcon: Icons.movie_rounded,
          page: DiscoverPage(),
        ),
        ShellTab(
          label: 'Watchlist',
          icon: Icons.bookmark_outline_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: const WatchlistPage(),
          badge: (context) => context.select<CollectionCubit<Film>, int>(
            (c) => c.items.where((f) => f.onWatchlist).length,
          ),
        ),
        const ShellTab(
          label: 'Friends',
          icon: Icons.group_outlined,
          selectedIcon: Icons.group_rounded,
          page: FriendsPage(),
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
