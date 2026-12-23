import 'package:skybound/core/core.dart';

import 'data/mappers.dart';
import 'domain/booking.dart';
import 'domain/fares.dart';
import 'domain/flight.dart';
import 'domain/traveller.dart';
import 'presentation/cubits/draft_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/miles_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/status_search_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/pages/watches_page.dart';
import 'presentation/widgets/intro_art.dart';

class SkyboundApp extends StatelessWidget {
  const SkyboundApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Skybound',
    brand: const Brand(
      color: Color(0xFF1E40AF),
      accent: Color(0xFFF59E0B),
      font: BrandFont.sora,
      radius: 14,
    ),
    requiresAccount: true,
    authArtwork: const GlobeArtwork(from: 'SIN', to: 'IST'),
    intro: const [
      IntroSlide(
        icon: Icons.public_rounded,
        title: 'The whole trip in view',
        body:
            'From search to boarding pass in one flow, with live gates and '
            'delays on the day you fly.',
        artwork: GlobeArtwork(),
      ),
      IntroSlide(
        icon: Icons.trending_down_rounded,
        title: 'Know the cheap days',
        body:
            'Every date shows its fare. Watch a route and hear about it when '
            'the price drops.',
        artwork: FaresArtwork(),
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<DraftCubit>(create: (_) => DraftCubit()),
      BlocProvider<CollectionCubit<Flight>>(
        lazy: false,
        create: (_) => CollectionCubit<Flight>(flightRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Booking>(bookingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Traveller>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Traveller>(travellerRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<FareWatch>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<FareWatch>(watchRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Book',
          icon: Icons.flight_takeoff_rounded,
          page: SearchPage(),
        ),
        ShellTab(
          label: 'Trips',
          icon: Icons.airplane_ticket_outlined,
          selectedIcon: Icons.airplane_ticket,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Fares',
          icon: Icons.sell_outlined,
          selectedIcon: Icons.sell,
          page: WatchesPage(),
        ),
        ShellTab(
          label: 'Status',
          icon: Icons.connecting_airports_rounded,
          page: StatusSearchPage(),
        ),
        ShellTab(
          label: 'Miles',
          icon: Icons.stars_outlined,
          selectedIcon: Icons.stars_rounded,
          page: MilesPage(),
        ),
      ],
    ),
  );
}
