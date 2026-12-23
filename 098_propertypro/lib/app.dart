import 'package:propertypro/core/core.dart';

import 'data/mappers.dart';
import 'domain/offer.dart';
import 'domain/property.dart';
import 'domain/search.dart';
import 'domain/viewing.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/agency_overview_page.dart';
import 'presentation/pages/budget_page.dart';
import 'presentation/pages/listings_admin_page.dart';
import 'presentation/pages/saved_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/widgets/intro_art.dart';

class PropertyProApp extends StatelessWidget {
  const PropertyProApp({super.key, required this.services});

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
    title: 'PropertyPro',
    brand: const Brand(
      color: Color(0xFF1E40AF),
      accent: Color(0xFFF59E0B),
      font: BrandFont.sora,
      radius: 18,
    ),
    providers: [
      _collection<Property>('/properties', propertyFromJson, propertyToJson),
      _collection<Agent>('/agents', agentFromJson, agentToJson),
      _collection<SavedHome>('/saved', savedHomeFromJson, savedHomeToJson),
      _collection<SavedSearch>('/searches', searchFromJson, searchToJson),
      _collection<Viewing>('/viewings', viewingFromJson, viewingToJson),
      _collection<Offer>('/offers', offerFromJson, offerToJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.house_rounded,
        artwork: StreetArt(),
        title: 'Know what a home is worth',
        body:
            'See price history, similar homes and the full monthly cost before '
            'you fall in love.',
      ),
      IntroSlide(
        icon: Icons.map_rounded,
        artwork: MapArt(),
        title: 'From first look to accepted offer',
        body:
            'Save searches, book viewings and negotiate with the seller in one '
            'place.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const StreetArt(),
    home: const _RoleHome(),
  );
}

/// Buyer tabs, or the agency tabs when that role is active.
class _RoleHome extends StatelessWidget {
  const _RoleHome();

  @override
  Widget build(BuildContext context) =>
      context.select((PrefsCubit c) => c.state.isAgency)
      ? AppShell(
          key: const ValueKey('agency'),
          tabs: [
            const ShellTab(
              label: 'Desk',
              icon: Icons.dashboard_outlined,
              selectedIcon: Icons.dashboard_rounded,
              page: AgencyOverviewPage(),
            ),
            const ShellTab(
              label: 'Listings',
              icon: Icons.home_work_outlined,
              selectedIcon: Icons.home_work_rounded,
              page: ListingsAdminPage(),
            ),
            ShellTab(
              label: 'Offers',
              icon: Icons.handshake_outlined,
              selectedIcon: Icons.handshake_rounded,
              page: const AgencyOffersPage(),
              badge: (context) => context
                  .watch<CollectionCubit<Offer>>()
                  .items
                  .where((o) => o.statusAt(DateTime.now()) == OfferStatus.sent)
                  .length,
            ),
            const ShellTab(
              label: 'Viewings',
              icon: Icons.event_outlined,
              selectedIcon: Icons.event_rounded,
              page: AgencyViewingsPage(),
            ),
          ],
        )
      : AppShell(
          key: const ValueKey('buyer'),
          tabs: [
            const ShellTab(
              label: 'Homes',
              icon: Icons.home_work_outlined,
              selectedIcon: Icons.home_work_rounded,
              page: SearchPage(),
            ),
            const ShellTab(
              label: 'Saved',
              icon: Icons.favorite_outline_rounded,
              selectedIcon: Icons.favorite_rounded,
              page: SavedPage(),
            ),
            ShellTab(
              label: 'Activity',
              icon: Icons.handshake_outlined,
              selectedIcon: Icons.handshake_rounded,
              page: const ActivityPage(),
              badge: (context) => context
                  .watch<CollectionCubit<Offer>>()
                  .items
                  .where(
                    (o) =>
                        o.isMine &&
                        o.statusAt(DateTime.now()) == OfferStatus.countered,
                  )
                  .length,
            ),
            const ShellTab(
              label: 'Budget',
              icon: Icons.calculate_outlined,
              selectedIcon: Icons.calculate_rounded,
              page: BudgetPage(),
            ),
          ],
        );
}
