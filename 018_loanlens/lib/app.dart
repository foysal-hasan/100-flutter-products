import 'package:loanlens/core/core.dart';

import 'data/repositories.dart';
import 'domain/debt.dart';
import 'domain/loan.dart';
import 'presentation/cubits/calculator_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/calculator_page.dart';
import 'presentation/pages/compare_page.dart';
import 'presentation/pages/debts_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/widgets/intro_art.dart';

class LoanLensApp extends StatelessWidget {
  const LoanLensApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'LoanLens',
    brand: const Brand(
      color: Color(0xFF0E7490),
      accent: Color(0xFFF2994A),
      font: BrandFont.manrope,
      radius: 14,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CalculatorCubit>(create: (_) => CalculatorCubit(services)),
      BlocProvider<CollectionCubit<Loan>>(
        lazy: false,
        create: (_) => CollectionCubit(loanRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Debt>>(
        lazy: false,
        create: (_) => CollectionCubit(debtRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<DebtPayment>>(
        lazy: false,
        create: (_) => CollectionCubit(paymentRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.search_rounded,
        title: 'See through any loan',
        body:
            'Know the instalment, the interest and the real yearly cost before you sign.',
        artwork: LensArt(),
      ),
      IntroSlide(
        icon: Icons.flag_rounded,
        title: 'A date for being debt-free',
        body: 'Track what you owe and find the order that clears it soonest.',
        artwork: PayoffArt(),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Calculate',
          icon: Icons.tune_rounded,
          page: CalculatorPage(),
        ),
        ShellTab(
          label: 'My loans',
          icon: Icons.account_balance_outlined,
          selectedIcon: Icons.account_balance_rounded,
          page: DebtsPage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.flag_outlined,
          selectedIcon: Icons.flag_rounded,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Compare',
          icon: Icons.balance_rounded,
          page: ComparePage(),
        ),
      ],
    ),
  );
}
