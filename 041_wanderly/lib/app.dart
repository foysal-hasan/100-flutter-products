import 'package:wanderly/core/core.dart';

import 'data/mappers.dart';
import 'domain/booking.dart';
import 'domain/destination.dart';
import 'domain/expense.dart';
import 'domain/trip.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/bookings_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/spending_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/widgets/intro_art.dart';

class WanderlyApp extends StatelessWidget {
  const WanderlyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Wanderly',
    brand: const Brand(
      color: Color(0xFF0D9488),
      accent: Color(0xFFF97316),
      font: BrandFont.plusJakartaSans,
      radius: 22,
    ),
    requiresAccount: true,
    authArtwork: const WelcomeArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.map_rounded,
        title: 'Every day, in order',
        body:
            'Activities, trains and tables line up on one timeline. Wanderly '
            'spots the overlaps before you do.',
        artwork: PlanArtwork(),
      ),
      IntroSlide(
        icon: Icons.handshake_rounded,
        title: 'Split it, then forget it',
        body:
            'Log costs in any currency. At the end, everyone knows exactly '
            'who pays whom.',
        artwork: SplitArtwork(),
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Trip>>(
        lazy: false,
        create: (_) => CollectionCubit<Trip>(tripRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Destination>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Destination>(destinationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Booking>(bookingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Expense>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Expense>(expenseRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Trips',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Explore',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Bookings',
          icon: Icons.confirmation_number_outlined,
          selectedIcon: Icons.confirmation_number,
          page: BookingsPage(),
        ),
        ShellTab(
          label: 'Spending',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
          page: SpendingPage(),
        ),
      ],
    ),
  );
}
