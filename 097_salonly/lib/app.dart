import 'package:salonly/core/core.dart';

import 'data/mappers.dart';
import 'domain/catalogue.dart';
import 'domain/rewards.dart';
import 'domain/visit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/artists_page.dart';
import 'presentation/pages/clients_page.dart';
import 'presentation/pages/day_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/menu_admin_page.dart';
import 'presentation/pages/rewards_page.dart';
import 'presentation/pages/visits_page.dart';
import 'presentation/widgets/petal_art.dart';

class SalonlyApp extends StatelessWidget {
  const SalonlyApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json) fromJson,
    Json Function(T) toJson,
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
    title: 'Salonly',
    brand: const Brand(
      color: Color(0xFFBE185D),
      accent: Color(0xFFB08D57),
      font: BrandFont.playfairDisplay,
      radius: 24,
      lightBackground: Color(0xFFFFF8F6),
    ),
    providers: [
      _collection<SalonService>('/services', serviceFromJson, serviceToJson),
      _collection<Artist>('/artists', artistFromJson, artistToJson),
      _collection<Client>('/clients', clientFromJson, clientToJson),
      _collection<Visit>('/visits', visitFromJson, visitToJson),
      _collection<Review>('/reviews', reviewFromJson, reviewToJson),
      _collection<TimeBlock>('/blocks', blockFromJson, blockToJson),
      _collection<WaitlistEntry>('/waitlist', waitlistFromJson, waitlistToJson),
      _collection<GiftCard>('/giftcards', giftCardFromJson, giftCardToJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.event_available_rounded,
        artwork: BookingArt(),
        title: 'Your chair, your time',
        body:
            'See real free times for every artist and book in under a minute.',
      ),
      IntroSlide(
        icon: Icons.local_florist_rounded,
        title: 'Every visit gives back',
        body:
            'Collect points, climb from Petal to Gold and send gift cards to '
            'people you like.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const BookingArt(),
    home: const _RoleHome(),
  );
}

/// Guest tabs, or the front desk tabs when that role is active.
class _RoleHome extends StatelessWidget {
  const _RoleHome();

  @override
  Widget build(BuildContext context) =>
      context.select((PrefsCubit c) => c.state.isStaff)
      ? const AppShell(
          key: ValueKey('desk'),
          tabs: [
            ShellTab(
              label: 'Day',
              icon: Icons.calendar_view_day_outlined,
              selectedIcon: Icons.calendar_view_day_rounded,
              page: DayPage(),
            ),
            ShellTab(
              label: 'Guests',
              icon: Icons.people_outline_rounded,
              selectedIcon: Icons.people_rounded,
              page: ClientsPage(),
            ),
            ShellTab(
              label: 'Menu',
              icon: Icons.menu_book_outlined,
              selectedIcon: Icons.menu_book_rounded,
              page: MenuAdminPage(),
            ),
            ShellTab(
              label: 'Insights',
              icon: Icons.insights_rounded,
              page: InsightsPage(),
            ),
          ],
        )
      : const AppShell(
          key: ValueKey('guest'),
          tabs: [
            ShellTab(
              label: 'Home',
              icon: Icons.spa_outlined,
              selectedIcon: Icons.spa_rounded,
              page: HomePage(),
            ),
            ShellTab(
              label: 'Artists',
              icon: Icons.content_cut_rounded,
              page: ArtistsPage(),
            ),
            ShellTab(
              label: 'Visits',
              icon: Icons.event_outlined,
              selectedIcon: Icons.event_rounded,
              page: VisitsPage(),
            ),
            ShellTab(
              label: 'Rewards',
              icon: Icons.diamond_outlined,
              selectedIcon: Icons.diamond_rounded,
              page: RewardsPage(),
            ),
          ],
        );
}
