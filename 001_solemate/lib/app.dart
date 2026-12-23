import 'package:solemate/core/core.dart';

import 'data/commerce_mappers.dart';
import 'data/sneaker_mapper.dart';
import 'domain/address.dart';
import 'domain/bookmark.dart';
import 'domain/drop.dart';
import 'domain/fit_profile.dart';
import 'domain/order.dart';
import 'domain/review.dart';
import 'domain/size_alert.dart';
import 'domain/sneaker.dart';
import 'presentation/cubits/cart_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/drops_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/shop_page.dart';
import 'presentation/widgets/intro_art.dart';

class SolemateApp extends StatelessWidget {
  const SolemateApp({super.key, required this.services});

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
    title: 'Solemate',
    brand: const Brand(
      color: Color(0xFFE4572E),
      accent: Color(0xFF17BEBB),
      font: BrandFont.sora,
      radius: 22,
    ),
    providers: [
      _collection<Sneaker>('/sneakers', sneakerFromJson, sneakerToJson),
      _collection<Review>('/reviews', reviewFromJson, reviewToJson),
      _collection<Drop>('/drops', dropFromJson, dropToJson),
      _collection<DropEntry>(
        '/drop_entries',
        dropEntryFromJson,
        dropEntryToJson,
      ),
      _collection<DropReminder>(
        '/drop_reminders',
        (json) => DropReminder(json['id'] as String),
        (reminder) => {'id': reminder.id},
      ),
      _collection<SizeAlert>(
        '/size_alerts',
        sizeAlertFromJson,
        sizeAlertToJson,
      ),
      _collection<SavedItem>('/saved', savedItemFromJson, savedItemToJson),
      _collection<FitProfile>(
        '/fit_profiles',
        fitProfileFromJson,
        fitProfileToJson,
      ),
      _collection<Order>('/orders', orderFromJson, orderToJson),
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
        icon: Icons.local_fire_department_outlined,
        title: 'Fair drops, no bots',
        body:
            'One free ticket per person. Win, and your pair is held for 24 '
            'hours.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.straighten_rounded,
        title: 'Your size, every model',
        body:
            'Measure once. We adjust for pairs that run small or large and '
            'watch sold-out sizes for you.',
      ),
      IntroSlide(
        icon: Icons.assignment_return_outlined,
        title: 'Thirty days to decide',
        body: 'Try them at home. Returns are free and refunds exact.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(isCompact: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Shop',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          page: ShopPage(),
        ),
        const ShellTab(
          label: 'Drops',
          icon: Icons.local_fire_department_outlined,
          selectedIcon: Icons.local_fire_department_rounded,
          page: DropsPage(),
        ),
        ShellTab(
          label: 'Cart',
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag_rounded,
          page: const CartPage(),
          badge: (context) => context.watch<CartCubit>().count,
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
