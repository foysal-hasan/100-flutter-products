import 'package:invoicely/core/core.dart';

import 'data/repositories.dart';
import 'domain/client.dart';
import 'domain/document.dart';
import 'domain/estimate.dart';
import 'domain/invoice.dart';
import 'domain/recurring.dart';
import 'domain/work.dart';
import 'presentation/cubits/business_cubit.dart';
import 'presentation/cubits/timer_cubit.dart';
import 'presentation/pages/billing_page.dart';
import 'presentation/pages/clients_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/work_page.dart';
import 'presentation/widgets/intro_art.dart';

class InvoicelyApp extends StatelessWidget {
  const InvoicelyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Invoicely',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFF0B8A5E),
      radius: 10,
      lightBackground: Color(0xFFF6F8FC),
    ),
    providers: [
      BlocProvider<BusinessCubit>(create: (_) => BusinessCubit(services)),
      BlocProvider<TimerCubit>(create: (_) => TimerCubit(services)),
      BlocProvider<CollectionCubit<Client>>(
        lazy: false,
        create: (_) => CollectionCubit(clientRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Invoice>>(
        lazy: false,
        create: (_) => CollectionCubit(invoiceRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Payment>>(
        lazy: false,
        create: (_) => CollectionCubit(paymentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Estimate>>(
        lazy: false,
        create: (_) => CollectionCubit(estimateRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<RecurringInvoice>>(
        lazy: false,
        create: (_) => CollectionCubit(recurringRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TimeEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(timeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Expense>>(
        lazy: false,
        create: (_) => CollectionCubit(expenseRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CatalogueItem>>(
        lazy: false,
        create: (_) => CollectionCubit(catalogueRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.description_rounded,
        title: 'From done to paid',
        body:
            'Write an invoice in a minute, follow what is owed and see who pays late.',
        artwork: PaidInvoiceArt(),
      ),
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'Hours become lines',
        body:
            'Time and client costs wait in one place and drop onto the next invoice.',
        artwork: TimerArt(),
      ),
      IntroSlide(
        icon: Icons.request_quote_rounded,
        title: 'Agree first, bill later',
        body:
            'Send an estimate, mark it accepted and turn it into an invoice as it is.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const PaidInvoiceArt(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Billing',
          icon: Icons.description_outlined,
          selectedIcon: Icons.description,
          page: BillingPage(),
        ),
        ShellTab(
          label: 'Work',
          icon: Icons.timer_outlined,
          selectedIcon: Icons.timer,
          page: WorkPage(),
        ),
        ShellTab(
          label: 'Clients',
          icon: Icons.people_outline_rounded,
          selectedIcon: Icons.people_rounded,
          page: ClientsPage(),
        ),
        ShellTab(
          label: 'Reports',
          icon: Icons.bar_chart_rounded,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
