import 'package:subtrack/core/core.dart';

import 'data/repositories.dart';
import 'domain/subscription.dart';
import 'domain/wallet.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/calendar_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/overview_page.dart';
import 'presentation/pages/subscriptions_page.dart';
import 'presentation/widgets/intro_art.dart';

class SubTrackApp extends StatelessWidget {
  const SubTrackApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'SubTrack',
    brand: const Brand(
      color: Color(0xFFDB2777),
      accent: Color(0xFF7C3AED),
      font: BrandFont.sora,
      radius: 20,
      darkBackground: Color(0xFF140B12),
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Subscription>>(
        lazy: false,
        create: (_) => CollectionCubit(subscriptionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PaymentCard>>(
        lazy: false,
        create: (_) => CollectionCubit(cardRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Person>>(
        lazy: false,
        create: (_) => CollectionCubit(personRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Settlement>>(
        lazy: false,
        create: (_) => CollectionCubit(settlementRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<UsageCheck>>(
        lazy: false,
        create: (_) => CollectionCubit(usageRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.layers_rounded,
        title: 'All of it, in one number',
        body: 'See what every service costs together, per month and per year.',
        artwork: OrbitArt(),
      ),
      IntroSlide(
        icon: Icons.notifications_active_rounded,
        title: 'Know before it is charged',
        body:
            'Ending trials, notice periods, price rises and expiring cards, in time to act.',
        artwork: TrialArt(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const OrbitArt(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Overview',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          page: OverviewPage(),
        ),
        ShellTab(
          label: 'Calendar',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: CalendarPage(),
        ),
        ShellTab(
          label: 'All',
          icon: Icons.layers_outlined,
          selectedIcon: Icons.layers,
          page: SubscriptionsPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.pie_chart_outline_rounded,
          selectedIcon: Icons.pie_chart_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
