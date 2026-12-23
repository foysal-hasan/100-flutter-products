import 'package:parkspot/core/core.dart';

import 'data/repositories.dart';
import 'domain/booking.dart';
import 'domain/lot.dart';
import 'domain/session.dart';
import 'domain/vehicle.dart';
import 'domain/wallet.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/find_page.dart';
import 'presentation/pages/garage_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/parking_page.dart';
import 'presentation/pages/wallet_page.dart';
import 'presentation/widgets/intro_art.dart';

class ParkSpotApp extends StatelessWidget {
  const ParkSpotApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'ParkSpot',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFFFACC15),
      font: BrandFont.plusJakartaSans,
      radius: 18,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<ParkingLot>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.lots(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.reviews(services.api)),
      ),
      BlocProvider<CollectionCubit<ParkingSession>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.sessions(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.bookings(services.api)),
      ),
      BlocProvider<CollectionCubit<Vehicle>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.vehicles(services.api)),
      ),
      BlocProvider<CollectionCubit<WalletEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.wallet(services.api)),
      ),
      BlocProvider<CollectionCubit<PaymentCard>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.cards(services.api)),
      ),
      BlocProvider<CollectionCubit<ParkingPass>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.passes(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.local_parking_rounded,
        title: 'Pick the exact bay',
        body:
            'See every level of every car park, with free, charging and '
            'step-free bays marked.',
        artwork: BayArt(),
      ),
      IntroSlide(
        icon: Icons.event_available_rounded,
        title: 'Hold it before you leave',
        body: 'Book ahead and cancel for free up to an hour before you arrive.',
      ),
      IntroSlide(
        icon: Icons.timer_outlined,
        title: 'Pay for minutes, not guesses',
        body:
            'The meter runs by the quarter hour, stops when you leave and '
            'never passes the daily cap.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const BayArt(height: 150),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Find',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map_rounded,
          page: FindPage(),
        ),
        ShellTab(
          label: 'Parking',
          icon: Icons.local_parking_rounded,
          page: const ParkingPage(),
          badge: (context) => context
              .watch<CollectionCubit<ParkingSession>>()
              .items
              .where((s) => s.isActive)
              .length,
        ),
        const ShellTab(
          label: 'History',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          page: HistoryPage(),
        ),
        const ShellTab(
          label: 'Wallet',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
          page: WalletPage(),
        ),
        const ShellTab(
          label: 'Garage',
          icon: Icons.directions_car_outlined,
          selectedIcon: Icons.directions_car_rounded,
          page: GaragePage(),
        ),
      ],
    ),
  );
}
