import 'package:staffly/core/core.dart';

import 'data/audit_repository.dart';
import 'data/repositories.dart';
import 'domain/audit.dart';
import 'domain/employee.dart';
import 'domain/leave_request.dart';
import 'domain/onboarding.dart';
import 'domain/records.dart';
import 'domain/time_entry.dart';
import 'presentation/cubits/people_desk.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/leave_page.dart';
import 'presentation/pages/people_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/time_page.dart';
import 'presentation/widgets/intro_art.dart';

class StafflyApp extends StatelessWidget {
  const StafflyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Staffly',
    brand: const Brand(
      color: Color(0xFF7C3AED),
      accent: Color(0xFF14B8A6),
      font: BrandFont.inter,
      radius: 18,
    ),
    requiresAccount: true,
    authArtwork: const TeamArt(),
    intro: const [
      IntroSlide(
        icon: Icons.groups_outlined,
        title: 'Your team at a glance',
        body: 'See who is in, who is remote and who is on leave, right now.',
        artwork: TeamArt(),
      ),
      IntroSlide(
        icon: Icons.beach_access_outlined,
        title: 'Leave without email',
        body:
            'Request days in seconds. Balances, holidays and clashes are checked before you send.',
      ),
      IntroSlide(
        icon: Icons.schedule_rounded,
        title: 'Hours that add up',
        body: 'Clock in with one tap and see your week, breaks included.',
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Employee>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Employee>(employeeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<LeaveRequest>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<LeaveRequest>(leaveRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PublicHoliday>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<PublicHoliday>(holidayRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TimeEntry>>(
        lazy: false,
        create: (_) => CollectionCubit<TimeEntry>(timeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Onboarding>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Onboarding>(onboardingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<EmployeeDocument>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<EmployeeDocument>(documentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Announcement>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Announcement>(newsRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AuditEntry>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<AuditEntry>(auditRepository(services.api)),
      ),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'People',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          page: PeoplePage(),
        ),
        ShellTab(
          label: 'Leave',
          icon: Icons.beach_access_outlined,
          selectedIcon: Icons.beach_access,
          page: const LeavePage(),
          badge: (context) {
            final access = context.access;
            return context.leave
                .where(
                  (r) =>
                      r.status == LeaveStatus.pending &&
                      access.canDecide(r.employeeId),
                )
                .length;
          },
        ),
        const ShellTab(
          label: 'Time',
          icon: Icons.schedule_outlined,
          selectedIcon: Icons.schedule_rounded,
          page: TimePage(),
        ),
        const ShellTab(
          label: 'Reports',
          icon: Icons.insert_chart_outlined_rounded,
          selectedIcon: Icons.insert_chart_rounded,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
