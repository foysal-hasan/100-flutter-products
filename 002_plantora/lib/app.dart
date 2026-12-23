import 'package:plantora/core/core.dart';

import 'data/garden_mappers.dart';
import 'data/shop_mappers.dart';
import 'domain/address.dart';
import 'domain/garden.dart';
import 'domain/order.dart';
import 'domain/plant.dart';
import 'domain/product.dart';
import 'domain/space.dart';
import 'presentation/cubits/cart_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/garden_page.dart';
import 'presentation/pages/shop_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class PlantoraApp extends StatelessWidget {
  const PlantoraApp({super.key, required this.services});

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
    title: 'Plantora',
    brand: const Brand(
      color: Color(0xFF2F7D4F),
      accent: Color(0xFFD98E4A),
      font: BrandFont.outfit,
      radius: 28,
      lightBackground: Color(0xFFF6F4EA),
    ),
    providers: [
      _collection<Plant>('/plants', plantFromJson, plantToJson),
      _collection<Supply>('/supplies', supplyFromJson, supplyToJson),
      _collection<Space>('/spaces', spaceFromJson, spaceToJson),
      _collection<GardenPlant>(
        '/garden',
        gardenPlantFromJson,
        gardenPlantToJson,
      ),
      _collection<CareEvent>(
        '/care_events',
        careEventFromJson,
        careEventToJson,
      ),
      _collection<JournalEntry>(
        '/journal',
        journalEntryFromJson,
        journalEntryToJson,
      ),
      _collection<Order>('/orders', orderFromJson, orderToJson),
      _collection<Address>('/addresses', addressFromJson, addressToJson),
      _collection<SavedItem>(
        '/saved',
        (json) => SavedItem(json['id'] as String),
        (item) => {'id': item.id},
      ),
      BlocProvider<CartCubit>(
        create: (_) => CartCubit(
          RestRepository(
            api: services.api,
            path: '/cart',
            fromJson: cartLineFromJson,
            toJson: cartLineToJson,
          ),
        ),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.local_florist_outlined,
        title: 'Plants that suit your home',
        body: 'Tell us about your windows. We match every plant to a spot.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.water_drop_outlined,
        title: 'Never guess when to water',
        body:
            'Dates adjust to the season, the light and the pot, plant by plant.',
      ),
      IntroSlide(
        icon: Icons.verified_outlined,
        title: 'Healthy on arrival',
        body: 'Shipped overnight and guaranteed for 14 days.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(rows: 1),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Today',
          icon: Icons.water_drop_outlined,
          selectedIcon: Icons.water_drop_rounded,
          page: TodayPage(),
        ),
        const ShellTab(
          label: 'Garden',
          icon: Icons.yard_outlined,
          selectedIcon: Icons.yard_rounded,
          page: GardenPage(),
        ),
        const ShellTab(
          label: 'Shop',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          page: ShopPage(),
        ),
        ShellTab(
          label: 'Basket',
          icon: Icons.shopping_basket_outlined,
          selectedIcon: Icons.shopping_basket_rounded,
          page: const CartPage(),
          badge: (context) => context.watch<CartCubit>().count,
        ),
      ],
    ),
  );
}
