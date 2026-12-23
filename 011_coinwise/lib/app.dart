import 'package:coinwise/core/core.dart';

import 'data/mappers.dart';
import 'domain/budget.dart';
import 'domain/category.dart';
import 'domain/entry.dart';
import 'domain/recurring.dart';
import 'domain/wallet.dart';
import 'presentation/artwork/coinwise_artwork.dart';
import 'presentation/cubits/period_cubit.dart';
import 'presentation/cubits/posting_cubit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/overview_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/wallets_page.dart';

class CoinwiseApp extends StatelessWidget {
  const CoinwiseApp({super.key, required this.services});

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
    title: 'Coinwise',
    brand: const Brand(
      color: Color(0xFF0F9D77),
      accent: Color(0xFFF2994A),
      font: BrandFont.manrope,
      radius: 22,
    ),
    providers: [
      BlocProvider<CollectionCubit<Entry>>(
        lazy: false,
        create: (_) => _collection('/entries', entryFromJson, entryToJson),
      ),
      BlocProvider<CollectionCubit<Category>>(
        lazy: false,
        create: (_) =>
            _collection('/categories', categoryFromJson, categoryToJson),
      ),
      BlocProvider<CollectionCubit<Wallet>>(
        lazy: false,
        create: (_) => _collection('/wallets', walletFromJson, walletToJson),
      ),
      BlocProvider<CollectionCubit<Transfer>>(
        lazy: false,
        create: (_) =>
            _collection('/transfers', transferFromJson, transferToJson),
      ),
      BlocProvider<CollectionCubit<Budget>>(
        lazy: false,
        create: (_) => _collection('/budgets', budgetFromJson, budgetToJson),
      ),
      BlocProvider<CollectionCubit<RecurringRule>>(
        lazy: false,
        create: (_) => _collection('/recurring', ruleFromJson, ruleToJson),
      ),
      BlocProvider<PostingCubit>(
        lazy: false,
        create: (context) => PostingCubit(
          context.read<CollectionCubit<Entry>>(),
          context.read<CollectionCubit<RecurringRule>>(),
        ),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<ReadAlertsCubit>(create: (_) => ReadAlertsCubit(services)),
      BlocProvider<PeriodCubit>(create: (_) => PeriodCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.donut_large_rounded,
        title: 'See where it goes',
        body:
            'Every expense lands in a category, so one glance explains the '
            'month.',
        artwork: RingArtwork(),
      ),
      IntroSlide(
        icon: Icons.track_changes_rounded,
        title: 'Know before you overspend',
        body: 'Budgets warn you while there is still time to change something.',
        artwork: BudgetArtwork(),
      ),
      IntroSlide(
        icon: Icons.event_repeat_rounded,
        title: 'Bills handle themselves',
        body:
            'Rent, subscriptions and pay days repeat on schedule. You see what '
            'is safe to spend after all of them.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CoinwiseAuthArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Overview',
          icon: Icons.donut_large_outlined,
          selectedIcon: Icons.donut_large,
          page: OverviewPage(),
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
          label: 'Insights',
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          page: InsightsPage(),
        ),
        ShellTab(
          label: 'Accounts',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
          page: WalletsPage(),
        ),
      ],
    ),
  );
}
