import 'package:satoshi_view/core/core.dart';

import 'data/mappers.dart';
import 'domain/coin.dart';
import 'domain/plan.dart';
import 'domain/price_alert.dart';
import 'domain/rebalance.dart';
import 'domain/transaction.dart';
import 'presentation/artwork/satoshi_artwork.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/price_feed_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/converter_page.dart';
import 'presentation/pages/market_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/portfolio_page.dart';
import 'presentation/satoshi_brand.dart';
import 'presentation/widgets/alert_listener.dart';

class SatoshiViewApp extends StatelessWidget {
  const SatoshiViewApp({super.key, required this.services});

  final AppServices services;

  CollectionCubit<T> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => CollectionCubit<T>(
    RestRepository<T>(
      api: services.api,
      path: path,
      fromJson: fromJson,
      toJson: toJson,
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Satoshi View',
    brand: const SatoshiBrand(),
    providers: [
      BlocProvider<CollectionCubit<Coin>>(
        lazy: false,
        create: (_) => _collection('/coins', coinFromJson, coinToJson),
      ),
      BlocProvider<CollectionCubit<CoinTx>>(
        lazy: false,
        create: (_) => _collection('/transactions', txFromJson, txToJson),
      ),
      BlocProvider<CollectionCubit<CoinWallet>>(
        lazy: false,
        create: (_) => _collection('/wallets', walletFromJson, walletToJson),
      ),
      BlocProvider<CollectionCubit<SavingsPlan>>(
        lazy: false,
        create: (_) => _collection('/plans', planFromJson, planToJson),
      ),
      BlocProvider<CollectionCubit<Target>>(
        lazy: false,
        create: (_) => _collection('/targets', targetFromJson, targetToJson),
      ),
      BlocProvider<CollectionCubit<PriceAlert>>(
        lazy: false,
        create: (_) => _collection('/alerts', alertFromJson, alertToJson),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<PriceFeedCubit>(
        create: (context) => PriceFeedCubit(
          coins: context.read<CollectionCubit<Coin>>(),
          alerts: context.read<CollectionCubit<PriceAlert>>(),
          preferences: context.read<PreferencesCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.wallet_outlined,
        title: 'All your coins in one orbit',
        body:
            'Exchange, phone and cold storage add up to one honest number. No '
            'keys needed.',
        artwork: OrbitArtwork(),
      ),
      IntroSlide(
        icon: Icons.stacked_bar_chart_rounded,
        title: 'Stack calmly',
        body:
            'Set up a savings plan, test it on last year and let reminders do '
            'the rest.',
        artwork: StackArtwork(),
      ),
      IntroSlide(
        icon: Icons.request_quote_outlined,
        title: 'Tax season without tears',
        body:
            'Every sale is matched to the coins you bought, with gains per '
            'year ready to copy.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const OrbitArtwork(),
    home: const AlertListener(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Portfolio',
            icon: Icons.wallet_outlined,
            selectedIcon: Icons.wallet_rounded,
            page: PortfolioPage(),
          ),
          ShellTab(
            label: 'Market',
            icon: Icons.show_chart_rounded,
            page: MarketPage(),
          ),
          ShellTab(
            label: 'Activity',
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long_rounded,
            page: ActivityPage(),
          ),
          ShellTab(
            label: 'Plan',
            icon: Icons.event_repeat_outlined,
            selectedIcon: Icons.event_repeat_rounded,
            page: PlanPage(),
          ),
          ShellTab(
            label: 'Convert',
            icon: Icons.currency_exchange_rounded,
            page: ConverterPage(),
          ),
        ],
      ),
    ),
  );
}
