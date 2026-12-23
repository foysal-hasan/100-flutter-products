import 'package:podwave/core/core.dart';

import 'data/mappers.dart';
import 'domain/library.dart';
import 'domain/listening.dart';
import 'domain/podcast.dart';
import 'domain/smart_playlist.dart';
import 'presentation/cubits/download_cubit.dart';
import 'presentation/cubits/player_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/queue_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class PodwaveApp extends StatelessWidget {
  const PodwaveApp({super.key, required this.services});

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
    title: 'PodWave',
    brand: const Brand(
      color: Color(0xFF8B5CF6),
      accent: Color(0xFFF59E0B),
      font: BrandFont.sora,
      radius: 22,
      darkBackground: Color(0xFF120E1C),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Show>('/shows', showFromJson, showToJson),
      _collection<Episode>('/episodes', episodeFromJson, episodeToJson),
      _collection<ShowSettings>(
        '/showSettings',
        showSettingsFromJson,
        showSettingsToJson,
      ),
      _collection<EpisodeState>(
        '/episodeStates',
        episodeStateFromJson,
        episodeStateToJson,
      ),
      _collection<ListenSession>('/sessions', sessionFromJson, sessionToJson),
      _collection<Bookmark>('/bookmarks', bookmarkFromJson, bookmarkToJson),
      _collection<SmartPlaylist>(
        '/playlists',
        playlistFromJson,
        playlistToJson,
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<DownloadCubit>(
        create: (context) =>
            DownloadCubit(context.read<CollectionCubit<EpisodeState>>()),
      ),
      BlocProvider<PlayerCubit>(
        create: (context) => PlayerCubit(
          services,
          episodes: context.read<CollectionCubit<Episode>>(),
          states: context.read<CollectionCubit<EpisodeState>>(),
          sessions: context.read<CollectionCubit<ListenSession>>(),
          settings: context.read<CollectionCubit<ShowSettings>>(),
          preferences: context.read<PreferencesCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.podcasts_rounded,
        artwork: CoverWallArtwork(),
        title: 'Good voices, everywhere you go',
        body:
            'Follow shows and PodWave keeps your place in every single episode.',
      ),
      IntroSlide(
        icon: Icons.bookmark_rounded,
        artwork: ChapterArtwork(),
        title: 'Jump to the good part',
        body: 'Skip by chapter, bookmark a moment and fall asleep to a timer.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CoverWallArtwork(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Listen',
          icon: Icons.headphones_outlined,
          selectedIcon: Icons.headphones_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Discover',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: DiscoverPage(),
        ),
        ShellTab(
          label: 'Queue',
          icon: Icons.queue_music_rounded,
          page: const QueuePage(),
          badge: (context) =>
              context.select<PlayerCubit, int>((c) => c.state.queue.length),
        ),
        const ShellTab(
          label: 'Library',
          icon: Icons.video_library_outlined,
          selectedIcon: Icons.video_library_rounded,
          page: LibraryPage(),
        ),
      ],
    ),
  );
}
