import 'package:velour/core/core.dart';

import 'data/mappers.dart';
import 'domain/address.dart';
import 'domain/appointment.dart';
import 'domain/garment.dart';
import 'domain/look.dart';
import 'domain/measurements.dart';
import 'domain/order.dart';
import 'domain/wardrobe.dart';
import 'presentation/cubits/bag_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/bag_page.dart';
import 'presentation/pages/client_page.dart';
import 'presentation/pages/lookbook_page.dart';
import 'presentation/pages/shop_page.dart';
import 'presentation/pages/wardrobe_page.dart';
import 'presentation/widgets/intro_art.dart';

class VelourApp extends StatelessWidget {
  const VelourApp({super.key, required this.services});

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
    title: 'Velour',
    brand: const Brand(
      color: Color(0xFF1F1F1F),
      accent: Color(0xFFB08D57),
      font: BrandFont.playfairDisplay,
      radius: 2,
      lightBackground: Color(0xFFF7F4EF),
    ),
    providers: [
      _collection<Garment>('/garments', garmentFromJson, garmentToJson),
      _collection<SavedItem>(
        '/saved',
        (json) => SavedItem(json['id'] as String),
        (item) => {'id': item.id},
      ),
      _collection<Measurements>(
        '/measurements',
        measurementsFromJson,
        measurementsToJson,
      ),
      _collection<Order>('/orders', orderFromJson, orderToJson),
      _collection<Look>('/looks', lookFromJson, lookToJson),
      _collection<PlannedLook>(
        '/planned_looks',
        plannedLookFromJson,
        plannedLookToJson,
      ),
      _collection<Wear>('/wears', wearFromJson, wearToJson),
      _collection<Stylist>('/stylists', stylistFromJson, stylistToJson),
      _collection<Appointment>(
        '/appointments',
        appointmentFromJson,
        appointmentToJson,
      ),
      _collection<Address>('/addresses', addressFromJson, addressToJson),
      BlocProvider<BagCubit>(
        create: (_) => BagCubit(
          RestRepository(
            api: services.api,
            path: '/bag',
            fromJson: bagLineFromJson,
            toJson: bagLineToJson,
          ),
        ),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.checkroom_outlined,
        title: 'Buy less. Wear it more.',
        body:
            'Combine new pieces with what you own and see the cost of every '
            'wear.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.inventory_2_outlined,
        title: 'Your mirror decides',
        body: 'Try four pieces at home for a week. Pay for what you keep.',
      ),
      IntroSlide(
        icon: Icons.content_cut_rounded,
        title: 'A stylist who knows you',
        body: 'Book a fitting or a video call and bring your looks along.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Lookbook',
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories_rounded,
          page: LookbookPage(),
        ),
        const ShellTab(
          label: 'Shop',
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view_rounded,
          page: ShopPage(),
        ),
        const ShellTab(
          label: 'Wardrobe',
          icon: Icons.checkroom_outlined,
          selectedIcon: Icons.checkroom_rounded,
          page: WardrobePage(),
        ),
        ShellTab(
          label: 'Bag',
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag_rounded,
          page: const BagPage(),
          badge: (context) => context.watch<BagCubit>().items.length,
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ClientPage(),
        ),
      ],
    ),
  );
}
