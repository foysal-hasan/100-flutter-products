import 'package:timesheet_pro/core/core.dart';

import 'data/repositories.dart';
import 'data/running_timer_store.dart';
import 'domain/expense.dart';
import 'domain/invoice.dart';
import 'domain/project.dart';
import 'domain/time_entry.dart';
import 'domain/week.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/cubits/timer_cubit.dart';
import 'presentation/pages/invoices_page.dart';
import 'presentation/pages/projects_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/timer_page.dart';
import 'presentation/pages/timesheet_page.dart';
import 'presentation/widgets/brand_artwork.dart';

class TimesheetProApp extends StatelessWidget {
  const TimesheetProApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Timesheet Pro',
    brand: const Brand(
      color: Color(0xFF0F766E),
      accent: Color(0xFFEAB308),
      radius: 8,
    ),
    providers: [
      BlocProvider<CollectionCubit<Client>>(
        lazy: false,
        create: (_) => CollectionCubit(clientRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Project>>(
        lazy: false,
        create: (_) => CollectionCubit(projectRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TimeEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(entryRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Expense>>(
        lazy: false,
        create: (_) => CollectionCubit(expenseRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Invoice>>(
        lazy: false,
        create: (_) => CollectionCubit(invoiceRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WeekSubmission>>(
        lazy: false,
        create: (_) => CollectionCubit(submissionRepository(services.api)),
      ),
      BlocProvider<TimerCubit>(
        create: (_) => TimerCubit(RunningTimerStore(services)),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'Every hour, accounted for',
        body:
            'One tap starts the clock. Switch projects and the last one is '
            'logged for you.',
        artwork: ClockArtwork(),
      ),
      IntroSlide(
        icon: Icons.receipt_long_rounded,
        title: 'From hours to invoice',
        body:
            'Unbilled time and expenses become an invoice in three taps, and '
            'nothing is charged twice.',
      ),
      IntroSlide(
        icon: Icons.donut_large_rounded,
        title: 'No surprise overruns',
        body: 'Budgets warn you at 80 percent, while there is time to talk.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ClockArtwork(compact: true),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Timer',
          icon: Icons.timer_outlined,
          selectedIcon: Icons.timer_rounded,
          page: TimerPage(),
        ),
        ShellTab(
          label: 'Timesheet',
          icon: Icons.calendar_view_week_outlined,
          selectedIcon: Icons.calendar_view_week_rounded,
          page: TimesheetPage(),
        ),
        ShellTab(
          label: 'Reports',
          icon: Icons.bar_chart_rounded,
          page: ReportsPage(),
        ),
        ShellTab(
          label: 'Invoices',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          page: InvoicesPage(),
        ),
        ShellTab(
          label: 'Projects',
          icon: Icons.work_outline_rounded,
          selectedIcon: Icons.work_rounded,
          page: ProjectsPage(),
        ),
      ],
    ),
  );
}
