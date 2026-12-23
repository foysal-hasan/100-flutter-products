import 'package:nestling/core/core.dart';

import 'data/mappers.dart';
import 'data/room_plan_mapper.dart';
import 'domain/address.dart';
import 'domain/assembly.dart';
import 'domain/delivery.dart';
import 'domain/floor_plan.dart';
import 'domain/furniture.dart';
import 'domain/home_access.dart';
import 'domain/order.dart';
import 'domain/samples.dart';
import 'presentation/cubits/cart_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/room_plans_page.dart';
import 'presentation/widgets/intro_art.dart';

class NestlingApp extends StatelessWidget {
  const NestlingApp({super.key, required this.services});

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
    title: 'Nestling',
    brand: const Brand(
      color: Color(0xFFA9744F),
      accent: Color(0xFF6B7F5E),
      font: BrandFont.dmSans,
      radius: 20,
      lightBackground: Color(0xFFFAF6F1),
    ),
    providers: [
      _collection<Furniture>('/furniture', furnitureFromJson, furnitureToJson),
      _collection<RoomPlan>('/room_plans', roomPlanFromJson, roomPlanToJson),
      _collection<HomeAccess>(
        '/home_access',
        homeAccessFromJson,
        homeAccessToJson,
      ),
      _collection<SavedItem>(
        '/saved',
        (json) => SavedItem(json['id'] as String),
        (item) => {'id': item.id},
      ),
      _collection<DeliveryDay>(
        '/delivery_calendar',
        deliveryDayFromJson,
        deliveryDayToJson,
      ),
      _collection<Order>('/orders', orderFromJson, orderToJson),
      _collection<SampleBox>(
        '/sample_boxes',
        sampleBoxFromJson,
        sampleBoxToJson,
      ),
      _collection<AssemblyProgress>(
        '/assembly_progress',
        assemblyProgressFromJson,
        assemblyProgressToJson,
      ),
      _collection<PartRequest>(
        '/part_requests',
        partRequestFromJson,
        partRequestToJson,
      ),
      _collection<Address>('/addresses', addressFromJson, addressToJson),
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
        icon: Icons.space_dashboard_outlined,
        title: 'Move it before you buy it',
        body:
            'Draw your room, drag furniture in at real size and see what is '
            'too close.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.door_front_door_outlined,
        title: 'It will get through the door',
        body: 'We check every box against your door and stairs.',
      ),
      IntroSlide(
        icon: Icons.handyman_outlined,
        title: 'Built by us, or with us',
        body:
            'Choose a time slot, add assembly, or follow a guide that remembers '
            'where you stopped.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Discover',
          icon: Icons.chair_outlined,
          selectedIcon: Icons.chair_rounded,
          page: DiscoverPage(),
        ),
        const ShellTab(
          label: 'My rooms',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard_rounded,
          page: RoomPlansPage(),
        ),
        ShellTab(
          label: 'Cart',
          icon: Icons.shopping_basket_outlined,
          selectedIcon: Icons.shopping_basket_rounded,
          page: const CartPage(),
          badge: (context) => context.watch<CartCubit>().count,
        ),
        const ShellTab(
          label: 'Home',
          icon: Icons.cottage_outlined,
          selectedIcon: Icons.cottage_rounded,
          page: HomePage(),
        ),
      ],
    ),
  );
}
