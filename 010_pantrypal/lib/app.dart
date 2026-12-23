import 'package:pantrypal/core/core.dart';

import 'data/mappers.dart';
import 'domain/pantry_event.dart';
import 'domain/pantry_item.dart';
import 'domain/shopping.dart';
import 'domain/storage_spot.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/more_page.dart';
import 'presentation/pages/shelves_page.dart';
import 'presentation/pages/shopping_page.dart';
import 'presentation/widgets/intro_art.dart';

class PantryPalApp extends StatelessWidget {
  const PantryPalApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'PantryPal',
    brand: const Brand(
      color: Color(0xFF3E9B6E),
      accent: Color(0xFFF2A541),
      font: BrandFont.manrope,
      radius: 18,
    ),
    providers: [
      BlocProvider<CollectionCubit<PantryItem>>(
        lazy: false,
        create: (_) => CollectionCubit(pantryRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<StorageSpot>>(
        lazy: false,
        create: (_) => CollectionCubit(spotRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PantryEvent>>(
        lazy: false,
        create: (_) => CollectionCubit(eventRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<ShoppingEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(shoppingRepository(services.api)),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.shelves,
        title: 'Your kitchen, at a glance',
        body:
            'See every shelf from the shop, the sofa or the office. No more '
            'third jar of paprika.',
        artwork: IntroShelves(),
      ),
      IntroSlide(
        icon: Icons.eco_rounded,
        title: 'Eat it before it goes',
        body:
            'PantryPal knows what to use first and suggests something to cook '
            'with it.',
        artwork: IntroExpiry(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const AuthBanner(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Shelves',
          icon: Icons.kitchen_outlined,
          selectedIcon: Icons.kitchen_rounded,
          page: ShelvesPage(),
        ),
        ShellTab(
          label: 'Shopping',
          icon: Icons.shopping_basket_outlined,
          selectedIcon: Icons.shopping_basket_rounded,
          page: const ShoppingPage(),
          badge: (context) => buildShoppingList(
            context.watch<CollectionCubit<PantryItem>>().items,
            context.watch<CollectionCubit<ShoppingEntry>>().items,
          ).where((l) => !l.entry.inCart).length,
        ),
        const ShellTab(
          label: 'Insights',
          icon: Icons.insights_outlined,
          selectedIcon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
        const ShellTab(
          label: 'Household',
          icon: Icons.people_outline_rounded,
          selectedIcon: Icons.people_rounded,
          page: MorePage(),
        ),
      ],
    ),
  );
}
