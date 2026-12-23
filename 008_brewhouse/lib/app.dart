import 'package:brewhouse/core/core.dart';

import 'data/account_mappers.dart';
import 'data/menu_mappers.dart';
import 'domain/coffee_pass.dart';
import 'domain/drink_config.dart';
import 'domain/gift.dart';
import 'domain/menu_item.dart';
import 'domain/pickup_order.dart';
import 'domain/store.dart';
import 'domain/usual.dart';
import 'domain/wallet.dart';
import 'presentation/cubits/bag_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/bag_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/menu_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/pages/wallet_page.dart';
import 'presentation/widgets/intro_art.dart';

class BrewhouseApp extends StatelessWidget {
  const BrewhouseApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Brewhouse',
    brand: const Brand(
      color: Color(0xFF6F4E37),
      accent: Color(0xFFD9A05B),
      font: BrandFont.outfit,
      radius: 22,
      lightBackground: Color(0xFFF7F1EA),
      darkBackground: Color(0xFF17110E),
    ),
    providers: [
      BlocProvider<CollectionCubit<MenuItem>>(
        lazy: false,
        create: (_) => CollectionCubit(menuRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Store>>(
        lazy: false,
        create: (_) => CollectionCubit(storeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PickupOrder>>(
        lazy: false,
        create: (_) => CollectionCubit(orderRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WalletEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(walletRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Gift>>(
        lazy: false,
        create: (_) => CollectionCubit(giftRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CoffeePass>>(
        lazy: false,
        create: (_) => CollectionCubit(passRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Usual>>(
        lazy: false,
        create: (_) => CollectionCubit(usualRepository(services.api)),
      ),
      BlocProvider<BagCubit>(create: (_) => BagCubit()),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.coffee_rounded,
        title: 'Made your way, ready when you are',
        body: 'Choose the milk, the shots and the minute. Walk past the queue.',
        artwork: IntroShelf(),
      ),
      IntroSlide(
        icon: Icons.stars_rounded,
        title: 'The ninth cup is on us',
        body: 'Eight stamps buy any drink on the board, at any size.',
        artwork: IntroStamps(),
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
          label: 'Menu',
          icon: Icons.coffee_outlined,
          selectedIcon: Icons.coffee_rounded,
          page: MenuPage(),
        ),
        ShellTab(
          label: 'Bag',
          icon: Icons.local_mall_outlined,
          selectedIcon: Icons.local_mall_rounded,
          page: const BagPage(),
          badge: (context) => context.select((BagCubit c) => c.state.count),
        ),
        const ShellTab(
          label: 'Wallet',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
          page: WalletPage(),
        ),
        const ShellTab(
          label: 'Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          page: OrdersPage(),
        ),
      ],
    ),
  );
}
