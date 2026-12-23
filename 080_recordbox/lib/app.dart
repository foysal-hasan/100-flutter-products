import 'package:recordbox/core/core.dart';

import 'data/mappers.dart';
import 'domain/crate.dart';
import 'presentation/cubits/crate_actions.dart';
import 'presentation/cubits/crate_prefs.dart';
import 'presentation/cubits/turntable_cubit.dart';
import 'presentation/pages/crate_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/loans_page.dart';
import 'presentation/pages/turntable_page.dart';
import 'presentation/pages/wants_page.dart';
import 'presentation/widgets/intro_art.dart';

class RecordboxApp extends StatelessWidget {
  const RecordboxApp({super.key, required this.services});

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
    title: 'RecordBox',
    brand: const Brand(
      color: Color(0xFFC2410C),
      accent: Color(0xFF0F766E),
      font: BrandFont.outfit,
      radius: 12,
      lightBackground: Color(0xFFFBF5EC),
      darkBackground: Color(0xFF1A1310),
    ),
    providers: [
      _collection<VinylRecord>(
        '/records',
        RecordMapper.fromJson,
        RecordMapper.toJson,
      ),
      _collection<Shelf>('/shelves', ShelfMapper.fromJson, ShelfMapper.toJson),
      _collection<Spin>('/spins', SpinMapper.fromJson, SpinMapper.toJson),
      _collection<Stylus>('/styli', StylusMapper.fromJson, StylusMapper.toJson),
      _collection<Loan>('/loans', LoanMapper.fromJson, LoanMapper.toJson),
      _collection<Want>('/wants', WantMapper.fromJson, WantMapper.toJson),
      _collection<Listing>(
        '/listings',
        ListingMapper.fromJson,
        ListingMapper.toJson,
      ),
      _collection<Sale>('/sales', SaleMapper.fromJson, SaleMapper.toJson),
      BlocProvider<CratePrefsCubit>(create: (_) => CratePrefsCubit(services)),
      BlocProvider<TurntableCubit>(
        create: (context) =>
            TurntableCubit(onSpin: context.read<CollectionCubit<Spin>>().add),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.album_rounded,
        title: 'Every sleeve you own',
        body:
            'Pressing, grades, shelf and value. Check the crate before you buy '
            'a double.',
        artwork: CrateArt(),
      ),
      IntroSlide(
        icon: Icons.graphic_eq_rounded,
        title: 'Log what you play',
        body:
            'Drop the needle here too. We count spins, cleaning and stylus '
            'hours.',
        artwork: DeckArt(),
      ),
      IntroSlide(
        icon: Icons.sell_rounded,
        title: 'Hunt with a limit',
        body: 'Set your top price and grade. We point out copies that fit.',
        artwork: HuntArt(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const CrateArt(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Crate',
          icon: Icons.album_outlined,
          selectedIcon: Icons.album_rounded,
          page: CratePage(),
        ),
        const ShellTab(
          label: 'Turntable',
          icon: Icons.play_circle_outline_rounded,
          selectedIcon: Icons.play_circle_rounded,
          page: TurntablePage(),
        ),
        const ShellTab(
          label: 'Wantlist',
          icon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
          page: WantsPage(),
        ),
        ShellTab(
          label: 'Loans',
          icon: Icons.handshake_outlined,
          selectedIcon: Icons.handshake_rounded,
          page: const LoansPage(),
          badge: (context) => context
              .watchCrate()
              .loans
              .where((l) => l.isOverdue(DateTime.now()))
              .length,
        ),
        const ShellTab(
          label: 'Insights',
          icon: Icons.insights_outlined,
          selectedIcon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
