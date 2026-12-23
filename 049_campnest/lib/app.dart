import 'package:campnest/core/core.dart';

import 'data/repositories.dart';
import 'domain/booking.dart';
import 'domain/packing.dart';
import 'domain/site.dart';
import 'domain/stay.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/gear_page.dart';
import 'presentation/pages/saved_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/widgets/intro_art.dart';

const _brand = Brand(
  color: Color(0xFF854D0E),
  accent: Color(0xFF3F6212),
  font: BrandFont.dmSans,
  radius: 18,
  lightBackground: Color(0xFFFBF6EC),
  darkBackground: Color(0xFF17130D),
);

class CampNestApp extends StatelessWidget {
  const CampNestApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'CampNest',
    brand: _brand,
    providers: [
      BlocProvider<CollectionCubit<Campsite>>(
        lazy: false,
        create: (_) => CollectionCubit(siteRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Occupancy>>(
        lazy: false,
        create: (_) => CollectionCubit(occupancyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) => CollectionCubit(bookingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedSite>>(
        lazy: false,
        create: (_) => CollectionCubit(savedRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SiteReview>>(
        lazy: false,
        create: (_) => CollectionCubit(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<GearItem>>(
        lazy: false,
        create: (_) => CollectionCubit(gearRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Meal>>(
        lazy: false,
        create: (_) => CollectionCubit(mealRepository(services.api)),
      ),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.holiday_village_rounded,
        artwork: CampfireArtwork(),
        title: 'Your spot by the water is waiting',
        body:
            'Pick the exact plot, not only the campsite, and see it free '
            'for your dates.',
      ),
      IntroSlide(
        icon: Icons.map_rounded,
        artwork: PlanArtwork(),
        title: 'No surprises at the gate',
        body:
            'Every night, guest and extra is priced before you book, with '
            'a clear refund policy.',
      ),
      IntroSlide(
        icon: Icons.backpack_rounded,
        artwork: PackArtwork(),
        title: 'A packing list that knows the site',
        body: 'No showers? Cold nights? Bringing the dog? It is on the list.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CampfireArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Explore',
          icon: Icons.holiday_village_outlined,
          selectedIcon: Icons.holiday_village_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Trips',
          icon: Icons.event_available_outlined,
          selectedIcon: Icons.event_available_rounded,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Packing',
          icon: Icons.backpack_outlined,
          selectedIcon: Icons.backpack_rounded,
          page: GearPage(),
        ),
        ShellTab(
          label: 'Saved',
          icon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
          page: SavedPage(),
        ),
      ],
    ),
  );
}
