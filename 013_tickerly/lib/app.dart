import 'package:tickerly/core/core.dart';

import 'data/mappers.dart';
import 'domain/market.dart';
import 'domain/order.dart';
import 'domain/watchlist.dart';
import 'presentation/artwork/ticker_artwork.dart';
import 'presentation/cubits/market_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/trading_cubit.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/markets_page.dart';
import 'presentation/pages/news_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/pages/portfolio_page.dart';
import 'presentation/widgets/event_listener.dart';

class TickerlyApp extends StatelessWidget {
  const TickerlyApp({super.key, required this.services});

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
    title: 'Tickerly',
    brand: const Brand(
      color: Color(0xFF16A34A),
      font: BrandFont.spaceGrotesk,
      radius: 10,
      darkBackground: Color(0xFF0A0F0C),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      BlocProvider<CollectionCubit<Stock>>(
        lazy: false,
        create: (_) => _collection('/stocks', stockFromJson, stockToJson),
      ),
      BlocProvider<CollectionCubit<Order>>(
        lazy: false,
        create: (_) => _collection('/orders', orderFromJson, orderToJson),
      ),
      BlocProvider<CollectionCubit<Watchlist>>(
        lazy: false,
        create: (_) =>
            _collection('/watchlists', watchlistFromJson, watchlistToJson),
      ),
      BlocProvider<CollectionCubit<PriceAlert>>(
        lazy: false,
        create: (_) => _collection('/alerts', alertFromJson, alertToJson),
      ),
      BlocProvider<CollectionCubit<NewsStory>>(
        lazy: false,
        create: (_) => _collection('/news', storyFromJson, storyToJson),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<ActivitySeenCubit>(
        create: (_) => ActivitySeenCubit(services),
      ),
      BlocProvider<MarketCubit>(
        create: (context) => MarketCubit(
          stocks: context.read<CollectionCubit<Stock>>(),
          preferences: context.read<PreferencesCubit>(),
          services: services,
        ),
      ),
      BlocProvider<TradingCubit>(
        create: (context) => TradingCubit(
          orders: context.read<CollectionCubit<Order>>(),
          alerts: context.read<CollectionCubit<PriceAlert>>(),
          market: context.read<MarketCubit>(),
          preferences: context.read<PreferencesCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.candlestick_chart_outlined,
        title: 'Learn the market for free',
        body:
            r'Trade sixteen invented companies with $25,000 of virtual cash. '
            'Mistakes cost nothing.',
        artwork: CandleArtwork(),
      ),
      IntroSlide(
        icon: Icons.hourglass_top_rounded,
        title: 'Orders that wait for you',
        body:
            'Set a limit or a stop and let the order fill when the price is '
            'right.',
        artwork: OrderArtwork(),
      ),
      IntroSlide(
        icon: Icons.query_stats_rounded,
        title: 'See if you beat the market',
        body:
            'Compare your account with the index and review the reasons behind '
            'every trade.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CandleArtwork(count: 18),
    home: const MarketEventListener(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Markets',
            icon: Icons.candlestick_chart_outlined,
            selectedIcon: Icons.candlestick_chart_rounded,
            page: MarketsPage(),
          ),
          ShellTab(
            label: 'Discover',
            icon: Icons.travel_explore_rounded,
            page: DiscoverPage(),
          ),
          ShellTab(
            label: 'Portfolio',
            icon: Icons.pie_chart_outline_rounded,
            selectedIcon: Icons.pie_chart_rounded,
            page: PortfolioPage(),
          ),
          ShellTab(
            label: 'Orders',
            icon: Icons.list_alt_rounded,
            page: OrdersPage(),
          ),
          ShellTab(
            label: 'News',
            icon: Icons.newspaper_rounded,
            page: NewsPage(),
          ),
        ],
      ),
    ),
  );
}
