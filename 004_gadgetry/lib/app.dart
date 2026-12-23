import 'package:gadgetry/core/core.dart';

import 'data/mappers.dart';
import 'domain/address.dart';
import 'domain/claim.dart';
import 'domain/device.dart';
import 'domain/gadget.dart';
import 'domain/order.dart';
import 'domain/trade_in.dart';
import 'presentation/cubits/cart_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/account_page.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/compare_page.dart';
import 'presentation/pages/devices_page.dart';
import 'presentation/pages/store_page.dart';
import 'presentation/widgets/intro_art.dart';

class GadgetryApp extends StatelessWidget {
  const GadgetryApp({super.key, required this.services});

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
    title: 'Gadgetry',
    brand: const Brand(
      color: Color(0xFF2457F5),
      accent: Color(0xFF00B8A9),
      font: BrandFont.spaceGrotesk,
      radius: 10,
    ),
    providers: [
      _collection<Gadget>('/gadgets', gadgetFromJson, gadgetToJson),
      _collection<PriceAlert>(
        '/price_alerts',
        priceAlertFromJson,
        priceAlertToJson,
      ),
      _collection<TradeModel>(
        '/trade_models',
        tradeModelFromJson,
        tradeModelToJson,
      ),
      _collection<TradeIn>('/trade_ins', tradeInFromJson, tradeInToJson),
      _collection<Order>('/orders', orderFromJson, orderToJson),
      _collection<Device>('/devices', deviceFromJson, deviceToJson),
      _collection<Claim>('/claims', claimFromJson, claimToJson),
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
        icon: Icons.table_chart_outlined,
        title: 'The better one, marked',
        body:
            'Compare three devices at once and get a score for what you care '
            'about.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.trending_down_rounded,
        title: 'Never overpay',
        body:
            'See the price history. If it drops within 30 days of buying, we '
            'refund the difference.',
      ),
      IntroSlide(
        icon: Icons.build_outlined,
        title: 'We stay after the sale',
        body: 'Warranty dates, repairs and trade-in for every device you own.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const IntroArt(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Store',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          page: StorePage(),
        ),
        ShellTab(
          label: 'Compare',
          icon: Icons.table_chart_outlined,
          selectedIcon: Icons.table_chart_rounded,
          page: const ComparePage(),
          badge: (context) =>
              context.watch<PreferencesCubit>().state.compared.length,
        ),
        const ShellTab(
          label: 'Devices',
          icon: Icons.devices_other_outlined,
          selectedIcon: Icons.devices_other_rounded,
          page: DevicesPage(),
        ),
        ShellTab(
          label: 'Cart',
          icon: Icons.shopping_cart_outlined,
          selectedIcon: Icons.shopping_cart_rounded,
          page: const CartPage(),
          badge: (context) => context.watch<CartCubit>().count,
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
