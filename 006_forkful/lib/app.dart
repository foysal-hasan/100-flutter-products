import 'package:forkful/core/core.dart';

import 'data/account_mappers.dart';
import 'data/mappers.dart';
import 'data/order_mapper.dart';
import 'domain/address.dart';
import 'domain/food_order.dart';
import 'domain/payment_card.dart';
import 'domain/restaurant.dart';
import 'domain/review.dart';
import 'domain/voucher.dart';
import 'presentation/cubits/cart_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/account_page.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/favourites_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/widgets/intro_art.dart';

class ForkfulApp extends StatelessWidget {
  const ForkfulApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Forkful',
    brand: const Brand(
      color: Color(0xFFE23E3E),
      accent: Color(0xFFFFB020),
      font: BrandFont.plusJakartaSans,
      radius: 20,
    ),
    providers: [
      BlocProvider<CollectionCubit<Restaurant>>(
        lazy: false,
        create: (_) => CollectionCubit(restaurantRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<FoodOrder>>(
        lazy: false,
        create: (_) => CollectionCubit(orderRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Address>>(
        lazy: false,
        create: (_) => CollectionCubit(addressRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PaymentCard>>(
        lazy: false,
        create: (_) => CollectionCubit(cardRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Voucher>>(
        lazy: false,
        create: (_) => CollectionCubit(voucherRepository(services.api)),
      ),
      BlocProvider<CartCubit>(create: (_) => CartCubit()),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.restaurant_rounded,
        title: 'Good food, close by',
        body:
            'Fourteen kitchens within five kilometres, from birria tacos to '
            'eighteen-hour ramen.',
        artwork: IntroCollage(),
      ),
      IntroSlide(
        icon: Icons.delivery_dining_rounded,
        title: 'Know where dinner is',
        body: 'Follow the kitchen and the rider, down to the last corner.',
        artwork: IntroTracking(),
      ),
      IntroSlide(
        icon: Icons.stars_rounded,
        title: 'Every dollar earns a point',
        body: 'Trade points for free delivery and money off your next order.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const AuthBanner(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Discover',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Saved',
          icon: Icons.favorite_outline_rounded,
          selectedIcon: Icons.favorite_rounded,
          page: FavouritesPage(),
        ),
        ShellTab(
          label: 'Cart',
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag_rounded,
          page: const CartPage(),
          badge: (context) => context.select((CartCubit c) => c.state.count),
        ),
        const ShellTab(
          label: 'Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          page: OrdersPage(),
        ),
        const ShellTab(
          label: 'Account',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: AccountPage(),
        ),
      ],
    ),
  );
}
