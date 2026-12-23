import 'package:railmate/core/core.dart';

import 'data/mappers.dart';
import 'domain/network.dart';
import 'domain/pass.dart';
import 'domain/ticket.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/live_page.dart';
import 'presentation/pages/map_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/tickets_page.dart';
import 'presentation/widgets/intro_art.dart';

class RailmateApp extends StatelessWidget {
  const RailmateApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'RailMate',
    brand: const Brand(
      color: Color(0xFFB91C1C),
      radius: 8,
      lightBackground: Color(0xFFF6F4F1),
    ),
    requiresAccount: true,
    authArtwork: const InterchangeArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.route_rounded,
        title: 'Every change, planned',
        body:
            'RailMate connects four lines and leaves you enough time on the '
            'platform to change trains.',
        artwork: MapArtwork(),
      ),
      IntroSlide(
        icon: Icons.payments_outlined,
        title: 'Late? Get paid back',
        body:
            'Follow your train stop by stop. When it arrives late, the claim '
            'is two taps away.',
        artwork: DelayArtwork(),
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Station>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Station>(stationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RailLine>>(
        lazy: false,
        create: (_) => CollectionCubit<RailLine>(lineRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Train>>(
        lazy: false,
        create: (_) => CollectionCubit<Train>(trainRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RailTicket>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<RailTicket>(ticketRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RailPass>>(
        lazy: false,
        create: (_) => CollectionCubit<RailPass>(passRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedRoute>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<SavedRoute>(routeRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(label: 'Plan', icon: Icons.route_rounded, page: PlanPage()),
        ShellTab(
          label: 'Live',
          icon: Icons.departure_board_outlined,
          selectedIcon: Icons.departure_board,
          page: LivePage(),
        ),
        ShellTab(
          label: 'Map',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
          page: MapPage(),
        ),
        ShellTab(
          label: 'Wallet',
          icon: Icons.confirmation_number_outlined,
          selectedIcon: Icons.confirmation_number,
          page: TicketsPage(),
        ),
      ],
    ),
  );
}
