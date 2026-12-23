import 'package:ridewave/core/core.dart';

import 'data/account_repositories.dart';
import 'data/repositories.dart';
import 'domain/place.dart';
import 'domain/pricing.dart';
import 'domain/reservation.dart';
import 'domain/ride.dart';
import 'domain/support.dart';
import 'domain/wallet.dart';
import 'presentation/actions/ride_actions.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/cubits/trip_cubit.dart';
import 'presentation/pages/account_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/ride_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/pages/wallet_page.dart';
import 'presentation/widgets/intro_art.dart';

const _brand = Brand(
  color: Color(0xFF111827),
  accent: Color(0xFF22C55E),
  font: BrandFont.spaceGrotesk,
  radius: 16,
  lightBackground: Color(0xFFF7F7F5),
);

class RideWaveApp extends StatelessWidget {
  const RideWaveApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'RideWave',
    brand: _brand,
    providers: [
      BlocProvider<CollectionCubit<Landmark>>(
        lazy: false,
        create: (_) => CollectionCubit(landmarkRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Driver>>(
        lazy: false,
        create: (_) => CollectionCubit(driverRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Ride>>(
        lazy: false,
        create: (_) => CollectionCubit(rideRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Place>>(
        lazy: false,
        create: (_) => CollectionCubit(placeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Reservation>>(
        lazy: false,
        create: (_) => CollectionCubit(reservationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Promo>>(
        lazy: false,
        create: (_) => CollectionCubit(promoRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PaymentMethod>>(
        lazy: false,
        create: (_) => CollectionCubit(paymentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WalletEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(walletRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Ticket>>(
        lazy: false,
        create: (_) => CollectionCubit(ticketRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TrustedContact>>(
        lazy: false,
        create: (_) => CollectionCubit(contactRepository(services.api)),
      ),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<TripCubit>(create: (_) => TripCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.route_rounded,
        artwork: RouteArtwork(),
        title: 'Know the price before you ride',
        body: 'Every trip shows an itemised fare up front, stops included.',
      ),
      IntroSlide(
        icon: Icons.event_available_rounded,
        artwork: ReservationArtwork(),
        title: 'Book the 5:45 airport run tonight',
        body:
            'Reserve up to 30 days ahead. Cancelling is free until an hour '
            'before pickup.',
      ),
      IntroSlide(
        icon: Icons.verified_user_rounded,
        artwork: DriverArtwork(),
        title: 'Ride with drivers you trust',
        body:
            'Favourite the good ones, share trips with family, and separate '
            'work rides from your own.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const RouteArtwork(),
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Ride',
          icon: Icons.local_taxi_outlined,
          selectedIcon: Icons.local_taxi,
          page: RidePage(key: rideTabKey),
        ),
        const ShellTab(
          label: 'Trips',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          page: TripsPage(),
        ),
        const ShellTab(
          label: 'Wallet',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
          page: WalletPage(),
        ),
        const ShellTab(
          label: 'Account',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: AccountPage(),
          badge: unreadCount,
        ),
      ],
    ),
  );
}
