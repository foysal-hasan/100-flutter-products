import 'package:artfolio/core/core.dart';

import 'data/mappers.dart';
import 'domain/gallery.dart';
import 'presentation/cubits/gallery_prefs.dart';
import 'presentation/cubits/studio_cubit.dart';
import 'presentation/pages/folios_page.dart';
import 'presentation/pages/gallery_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/shows_page.dart';
import 'presentation/pages/studio_page.dart';
import 'presentation/widgets/intro_art.dart';

class ArtfolioApp extends StatelessWidget {
  const ArtfolioApp({super.key, required this.services});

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
    title: 'Artfolio',
    brand: const Brand(
      color: Color(0xFF18181B),
      accent: Color(0xFFE4572E),
      font: BrandFont.dmSans,
      radius: 2,
      lightBackground: Color(0xFFFAFAF8),
      darkBackground: Color(0xFF111113),
    ),
    providers: [
      _collection<Artwork>(
        '/artworks',
        ArtworkMapper.fromJson,
        ArtworkMapper.toJson,
      ),
      _collection<Artist>(
        '/artists',
        ArtistMapper.fromJson,
        ArtistMapper.toJson,
      ),
      _collection<Like>('/likes', LikeMapper.fromJson, LikeMapper.toJson),
      _collection<Follow>(
        '/follows',
        FollowMapper.fromJson,
        FollowMapper.toJson,
      ),
      _collection<Comment>(
        '/comments',
        CommentMapper.fromJson,
        CommentMapper.toJson,
      ),
      _collection<Folio>('/folios', FolioMapper.fromJson, FolioMapper.toJson),
      _collection<ArtPalette>(
        '/palettes',
        PaletteMapper.fromJson,
        PaletteMapper.toJson,
      ),
      _collection<Exhibition>(
        '/exhibitions',
        ExhibitionMapper.fromJson,
        ExhibitionMapper.toJson,
      ),
      _collection<Challenge>(
        '/challenges',
        ChallengeMapper.fromJson,
        ChallengeMapper.toJson,
      ),
      _collection<PrintOrder>(
        '/orders',
        OrderMapper.fromJson,
        OrderMapper.toJson,
      ),
      BlocProvider<GalleryPrefsCubit>(
        create: (_) => GalleryPrefsCubit(services),
      ),
      BlocProvider<StudioCubit>(create: (_) => StudioCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.grid_view_rounded,
        title: 'One seed, endless pictures',
        body:
            'Six drawing systems and a handful of sliders. Every image is made '
            'on your phone.',
        artwork: VariationArt(),
      ),
      IntroSlide(
        icon: Icons.museum_rounded,
        title: 'Hang your own show',
        body: 'Curate a wall, enter weekly challenges and remix each other.',
        artwork: WallArt(),
      ),
      IntroSlide(
        icon: Icons.chair_rounded,
        title: 'See it above the sofa',
        body: 'Preview any work at true size, then order it framed.',
        artwork: RoomArt(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const StyleStrip(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Gallery',
          icon: Icons.crop_portrait_rounded,
          page: GalleryPage(),
        ),
        ShellTab(
          label: 'Shows',
          icon: Icons.museum_outlined,
          selectedIcon: Icons.museum_rounded,
          page: ShowsPage(),
        ),
        ShellTab(label: 'Studio', icon: Icons.tune_rounded, page: StudioPage()),
        ShellTab(
          label: 'Collections',
          icon: Icons.collections_bookmark_outlined,
          selectedIcon: Icons.collections_bookmark_rounded,
          page: FoliosPage(),
        ),
        ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
