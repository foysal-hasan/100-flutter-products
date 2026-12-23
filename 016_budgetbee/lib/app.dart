import 'package:budgetbee/core/core.dart';

import 'data/repositories.dart';
import 'domain/bill.dart';
import 'domain/envelope.dart';
import 'domain/spend.dart';
import 'presentation/cubits/month_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/bills_page.dart';
import 'presentation/pages/budget_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/spending_page.dart';
import 'presentation/widgets/intro_art.dart';

class BudgetBeeApp extends StatelessWidget {
  const BudgetBeeApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'BudgetBee',
    brand: const Brand(
      color: Color(0xFF8F5B00),
      accent: Color(0xFFF5B700),
      font: BrandFont.outfit,
      radius: 24,
      lightBackground: Color(0xFFFFFBEF),
      darkBackground: Color(0xFF16130C),
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<MonthCubit>(create: (_) => MonthCubit()),
      BlocProvider<CollectionCubit<Envelope>>(
        lazy: false,
        create: (_) => CollectionCubit(envelopeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Assignment>>(
        lazy: false,
        create: (_) => CollectionCubit(assignmentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Move>>(
        lazy: false,
        create: (_) => CollectionCubit(moveRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Income>>(
        lazy: false,
        create: (_) => CollectionCubit(incomeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Spend>>(
        lazy: false,
        create: (_) => CollectionCubit(spendRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Bill>>(
        lazy: false,
        create: (_) => CollectionCubit(billRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.mail_rounded,
        title: 'A pot for every plan',
        body:
            'Put money into envelopes before you spend it. When one is empty, you know.',
        artwork: EnvelopeArt(),
      ),
      IntroSlide(
        icon: Icons.savings_rounded,
        title: 'Give every coin a job',
        body: 'Payday money waits in one pool until you decide what it is for.',
        artwork: AssignArt(),
      ),
      IntroSlide(
        icon: Icons.event_available_rounded,
        title: 'Bills see it coming',
        body:
            'BudgetBee checks each envelope against the bills still due this month.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const EnvelopeArt(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Budget',
          icon: Icons.mail_outline_rounded,
          selectedIcon: Icons.mail_rounded,
          page: BudgetPage(),
        ),
        ShellTab(
          label: 'Spending',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          page: SpendingPage(),
        ),
        ShellTab(
          label: 'Bills',
          icon: Icons.event_repeat_outlined,
          selectedIcon: Icons.event_repeat_rounded,
          page: BillsPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.donut_large_outlined,
          selectedIcon: Icons.donut_large,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
