import 'package:showtime/core/core.dart';

import 'data/mappers.dart';
import 'domain/box_office.dart';
import 'domain/payment_card.dart';
import 'presentation/cubits/viewer_prefs.dart';
import 'presentation/pages/cinemas_page.dart';
import 'presentation/pages/films_page.dart';
import 'presentation/pages/now_showing_page.dart';
import 'presentation/pages/rewards_page.dart';
import 'presentation/pages/tickets_page.dart';
import 'presentation/widgets/intro_art.dart';

class ShowtimeApp extends StatelessWidget {
  const ShowtimeApp({super.key, required this.services});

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
    title: 'ShowTime',
    brand: const Brand(
      color: Color(0xFF7C3AED),
      accent: Color(0xFFF59E0B),
      font: BrandFont.sora,
      radius: 20,
      darkBackground: Color(0xFF0F0A1A),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Movie>('/movies', MovieMapper.fromJson, MovieMapper.toJson),
      _collection<Cinema>(
        '/cinemas',
        CinemaMapper.fromJson,
        CinemaMapper.toJson,
      ),
      _collection<Screening>(
        '/screenings',
        ScreeningMapper.fromJson,
        ScreeningMapper.toJson,
      ),
      _collection<Snack>('/snacks', SnackMapper.fromJson, SnackMapper.toJson),
      _collection<Ticket>(
        '/tickets',
        TicketMapper.fromJson,
        TicketMapper.toJson,
      ),
      _collection<Review>(
        '/reviews',
        ReviewMapper.fromJson,
        ReviewMapper.toJson,
      ),
      _collection<WatchItem>(
        '/watchlist',
        WatchItemMapper.fromJson,
        WatchItemMapper.toJson,
      ),
      _collection<Reward>(
        '/rewards',
        RewardMapper.fromJson,
        RewardMapper.toJson,
      ),
      _collection<PromoCode>(
        '/promos',
        PromoMapper.fromJson,
        PromoMapper.toJson,
      ),
      _collection<PaymentCard>(
        '/cards',
        CardMapper.fromJson,
        CardMapper.toJson,
      ),
      BlocProvider<ViewerPrefsCubit>(create: (_) => ViewerPrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.local_movies_rounded,
        title: 'Tonight, sorted',
        body: 'Compare showtimes across five cinemas and book in a minute.',
        artwork: IntroArt(scenes: ['city', 'whale', 'rail']),
      ),
      IntroSlide(
        icon: Icons.event_seat_rounded,
        title: 'The good seats, together',
        body:
            'Tell us how many you are. We find the best row and never leave a '
            'stranger stranded.',
        artwork: SeatArt(),
      ),
      IntroSlide(
        icon: Icons.workspace_premium_rounded,
        title: 'Popcorn on us',
        body: 'Every booking earns points for snacks, tickets and waived fees.',
        artwork: IntroArt(scenes: ['moon', 'lantern', 'storm']),
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(scenes: ['island', 'city', 'house']),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Tonight',
          icon: Icons.local_movies_outlined,
          selectedIcon: Icons.local_movies_rounded,
          page: NowShowingPage(),
        ),
        const ShellTab(
          label: 'Films',
          icon: Icons.search_rounded,
          page: FilmsPage(),
        ),
        const ShellTab(
          label: 'Cinemas',
          icon: Icons.place_outlined,
          selectedIcon: Icons.place_rounded,
          page: CinemasPage(),
        ),
        ShellTab(
          label: 'Tickets',
          icon: Icons.confirmation_number_outlined,
          selectedIcon: Icons.confirmation_number_rounded,
          page: const TicketsPage(),
          badge: (context) => context
              .watch<CollectionCubit<Ticket>>()
              .items
              .where((t) => t.isUpcoming(DateTime.now()))
              .length,
        ),
        const ShellTab(
          label: 'Rewards',
          icon: Icons.workspace_premium_outlined,
          selectedIcon: Icons.workspace_premium_rounded,
          page: RewardsPage(),
        ),
      ],
    ),
  );
}
