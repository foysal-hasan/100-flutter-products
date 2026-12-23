import 'package:tuneloft/core/core.dart';

import 'data/mappers.dart';
import 'domain/listening.dart';
import 'domain/music.dart';
import 'domain/playlist.dart';
import 'presentation/cubits/player_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/replay_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class TuneloftApp extends StatelessWidget {
  const TuneloftApp({super.key, required this.services});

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
    title: 'TuneLoft',
    brand: const Brand(
      color: Color(0xFF1DB954),
      accent: Color(0xFFFF7A59),
      font: BrandFont.plusJakartaSans,
      radius: 10,
      darkBackground: Color(0xFF0B0F0D),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Artist>('/artists', artistFromJson, artistToJson),
      _collection<Album>('/albums', albumFromJson, albumToJson),
      _collection<Track>('/tracks', trackFromJson, trackToJson),
      _collection<Playlist>('/playlists', playlistFromJson, playlistToJson),
      _collection<Play>('/plays', playFromJson, playToJson),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<PlayerCubit>(
        create: (context) => PlayerCubit(
          services,
          tracks: context.read<CollectionCubit<Track>>(),
          plays: context.read<CollectionCubit<Play>>(),
          preferences: context.read<PreferencesCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.album_rounded,
        artwork: RecordArtwork(),
        title: 'Music that knows its way around you',
        body:
            'Mixes built from what you play, by artists worth getting to know.',
      ),
      IntroSlide(
        icon: Icons.lyrics_outlined,
        artwork: LyricsArtwork(),
        title: 'Sing the right words',
        body: 'Lyrics follow the song. Tap a line to hear it again.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const RecordArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Search',
          icon: Icons.search_rounded,
          page: SearchPage(),
        ),
        ShellTab(
          label: 'Library',
          icon: Icons.library_music_outlined,
          selectedIcon: Icons.library_music_rounded,
          page: LibraryPage(),
        ),
        ShellTab(
          label: 'Replay',
          icon: Icons.insights_rounded,
          page: ReplayPage(),
        ),
      ],
    ),
  );
}
