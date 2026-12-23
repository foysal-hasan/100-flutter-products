import 'package:snapgrid/core/core.dart';

import 'data/mappers.dart';
import 'data/safety_mapper.dart';
import 'domain/creator.dart';
import 'presentation/cubits/albums_cubit.dart';
import 'presentation/cubits/posts_cubit.dart';
import 'presentation/cubits/snap_settings_cubit.dart';
import 'presentation/cubits/stories_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/feed_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/safety/safety_cubit.dart';
import 'presentation/widgets/grid_artwork.dart';

class SnapgridApp extends StatelessWidget {
  const SnapgridApp({super.key, required this.services});

  final AppServices services;

  RestRepository<T> _repository<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => RestRepository<T>(
    api: services.api,
    path: path,
    fromJson: fromJson,
    toJson: toJson,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'SnapGrid',
    brand: const Brand(
      color: Color(0xFFC026D3),
      accent: Color(0xFFF97316),
      font: BrandFont.outfit,
      radius: 26,
    ),
    providers: [
      BlocProvider<SnapSettingsCubit>(
        create: (_) => SnapSettingsCubit(services),
      ),
      BlocProvider<SafetyCubit>(
        create: (_) =>
            SafetyCubit(_repository('/safety', safetyFromJson, safetyToJson)),
      ),
      BlocProvider<CollectionCubit<Creator>>(
        lazy: false,
        create: (_) => CollectionCubit<Creator>(
          _repository('/creators', creatorFromJson, creatorToJson),
        ),
      ),
      BlocProvider<PostsCubit>(
        create: (_) =>
            PostsCubit(_repository('/posts', postFromJson, postToJson)),
      ),
      BlocProvider<DraftsCubit>(
        create: (_) =>
            DraftsCubit(_repository('/drafts', postFromJson, postToJson)),
      ),
      BlocProvider<StoriesCubit>(
        create: (_) =>
            StoriesCubit(_repository('/stories', storyFromJson, storyToJson)),
      ),
      BlocProvider<AlbumsCubit>(
        create: (_) =>
            AlbumsCubit(_repository('/albums', albumFromJson, albumToJson)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.grid_view_rounded,
        title: 'Photos first, always',
        body:
            'A feed of people and tags you picked, newest first. When you have '
            'seen it all, it tells you so.',
        artwork: GridArtwork(),
      ),
      IntroSlide(
        icon: Icons.tune_rounded,
        title: 'Edit without leaving',
        body:
            'Seven looks and five sliders, up to five photos in a post, and '
            'drafts for the ones that need a second opinion.',
      ),
      IntroSlide(
        icon: Icons.stars_rounded,
        title: 'Close friends stay close',
        body:
            'Share with everyone or only a few. Mute, block and word filters '
            'keep comments kind.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const GridArtwork(isWide: true),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Feed',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: FeedPage(),
        ),
        ShellTab(
          label: 'Explore',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Activity',
          icon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
          page: ActivityPage(),
          badge: unseenActivity,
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
