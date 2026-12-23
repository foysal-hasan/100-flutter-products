import 'package:parcelo/core/core.dart';

import 'data/repositories.dart';
import 'domain/address.dart';
import 'domain/claim.dart';
import 'domain/shipment.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/calendar_page.dart';
import 'presentation/pages/more_page.dart';
import 'presentation/pages/parcels_page.dart';
import 'presentation/pages/send_page.dart';
import 'presentation/pages/stats_page.dart';
import 'presentation/widgets/intro_art.dart';

class ParceloApp extends StatelessWidget {
  const ParceloApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Parcelo',
    brand: const Brand(
      color: Color(0xFFD97706),
      accent: Color(0xFF0F766E),
      radius: 10,
      lightBackground: Color(0xFFFBF6EC),
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Shipment>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.shipments(services.api)),
      ),
      BlocProvider<CollectionCubit<Address>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.addresses(services.api)),
      ),
      BlocProvider<CollectionCubit<Claim>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.claims(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.inventory_2_outlined,
        title: 'Every parcel, one list',
        body:
            'Paste a code and Parcelo knows the carrier. What needs you comes '
            'first, what arrived tidies itself away.',
        artwork: JourneyArt(),
      ),
      IntroSlide(
        icon: Icons.where_to_vote_outlined,
        title: 'Not home? No problem',
        body:
            'Send it to a neighbour, a safe place or a pickup point before the '
            'driver sets off.',
      ),
      IntroSlide(
        icon: Icons.sticky_note_2_outlined,
        title: 'Send without the queue',
        body:
            'Measure once, compare three services and show the label at the '
            'counter.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CardArt(),
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Parcels',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          page: const ParcelsPage(),
          badge: (context) => context
              .watch<CollectionCubit<Shipment>>()
              .items
              .where((s) => !s.isOutgoing && s.status.needsAction)
              .length,
        ),
        const ShellTab(
          label: 'Calendar',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          page: CalendarPage(),
        ),
        const ShellTab(
          label: 'Send',
          icon: Icons.outbox_outlined,
          selectedIcon: Icons.outbox_rounded,
          page: SendPage(),
        ),
        const ShellTab(
          label: 'Stats',
          icon: Icons.insights_rounded,
          page: StatsPage(),
        ),
        const ShellTab(
          label: 'More',
          icon: Icons.menu_rounded,
          page: MorePage(),
        ),
      ],
    ),
  );
}
