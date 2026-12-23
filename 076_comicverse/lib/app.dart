import 'package:comicverse/core/core.dart';

import 'data/mappers.dart';
import 'domain/library.dart';
import 'presentation/cubits/reader_prefs.dart';
import 'presentation/pages/browse_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/lists_page.dart';
import 'presentation/pages/longbox_page.dart';
import 'presentation/pages/pulls_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'presentation/widgets/library_view.dart';

class ComicverseApp extends StatelessWidget {
  const ComicverseApp({super.key, required this.services});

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
    title: 'ComicVerse',
    brand: const Brand(
      color: Color(0xFFD11440),
      accent: Color(0xFFFACC15),
      font: BrandFont.spaceGrotesk,
      radius: 6,
      lightBackground: Color(0xFFFFFBEA),
    ),
    providers: [
      _collection<Series>(
        '/series',
        SeriesMapper.fromJson,
        SeriesMapper.toJson,
      ),
      _collection<Copy>('/copies', CopyMapper.fromJson, CopyMapper.toJson),
      _collection<ReadingRecord>(
        '/progress',
        RecordMapper.fromJson,
        RecordMapper.toJson,
      ),
      _collection<StorageBox>('/boxes', BoxMapper.fromJson, BoxMapper.toJson),
      _collection<ReadingList>(
        '/lists',
        ListMapper.fromJson,
        ListMapper.toJson,
      ),
      _collection<PullOrder>(
        '/orders',
        OrderMapper.fromJson,
        OrderMapper.toJson,
      ),
      BlocProvider<ReaderPrefsCubit>(create: (_) => ReaderPrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.auto_stories_rounded,
        title: 'Every issue, one shelf',
        body:
            'Read page by page, pick up where you stopped and rate what you '
            'finish.',
        artwork: IntroArt(scene: 0),
      ),
      IntroSlide(
        icon: Icons.inventory_2_rounded,
        title: 'Know what your longbox is worth',
        body:
            'Log grade, variant and price paid. See gaps in a run before you '
            'buy a double.',
        artwork: IntroArt(scene: 1),
      ),
      IntroSlide(
        icon: Icons.storefront_rounded,
        title: 'Never miss a Wednesday',
        body: 'Your pull list tracks releases, pickups and the monthly budget.',
        artwork: IntroArt(scene: 2),
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(scene: 3),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Home',
          icon: Icons.bolt_outlined,
          selectedIcon: Icons.bolt_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Browse',
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories_rounded,
          page: BrowsePage(),
        ),
        const ShellTab(
          label: 'Longbox',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          page: LongboxPage(),
        ),
        ShellTab(
          label: 'Pulls',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          page: const PullsPage(),
          badge: (context) =>
              context.watchLibrary().waitingAtShop(DateTime.now()).length,
        ),
        const ShellTab(
          label: 'Lists',
          icon: Icons.format_list_numbered_rounded,
          page: ListsPage(),
        ),
      ],
    ),
  );
}
