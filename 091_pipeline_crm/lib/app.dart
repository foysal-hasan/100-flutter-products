import 'package:pipeline_crm/core/core.dart';

import 'data/quote_repositories.dart';
import 'data/repositories.dart';
import 'domain/activity.dart';
import 'domain/audit.dart';
import 'domain/company.dart';
import 'domain/contact.dart';
import 'domain/deal.dart';
import 'domain/quote.dart';
import 'domain/team.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/activities_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/people_page.dart';
import 'presentation/pages/pipeline_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class PipelineCrmApp extends StatelessWidget {
  const PipelineCrmApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Pipeline CRM',
    brand: const Brand(
      color: Color(0xFF4F46E5),
      accent: Color(0xFFF59E0B),
      font: BrandFont.inter,
      radius: 12,
    ),
    requiresAccount: true,
    authArtwork: const BoardArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.view_kanban_outlined,
        title: 'Every deal in one view',
        body: 'Move deals from lead to won and see what each stage is worth.',
        artwork: BoardArt(),
      ),
      IntroSlide(
        icon: Icons.notifications_active_outlined,
        title: 'Never lose a deal to silence',
        body:
            'Pipeline flags deals without a next step, a recent call or a valid close date.',
      ),
      IntroSlide(
        icon: Icons.request_quote_outlined,
        title: 'Quote while you talk',
        body:
            'Build a quote from the price list. Large discounts go to a manager first.',
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Deal>>(
        lazy: false,
        create: (_) => CollectionCubit<Deal>(dealRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Company>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Company>(companyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Contact>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Contact>(contactRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Activity>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Activity>(activityRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Quote>>(
        lazy: false,
        create: (_) => CollectionCubit<Quote>(quoteRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CatalogItem>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<CatalogItem>(catalogRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Member>>(
        lazy: false,
        create: (_) => CollectionCubit<Member>(memberRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Note>>(
        lazy: false,
        create: (_) => CollectionCubit<Note>(noteRepository(services.api)),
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
          label: 'Today',
          icon: Icons.today_outlined,
          selectedIcon: Icons.today,
          page: TodayPage(),
        ),
        const ShellTab(
          label: 'Pipeline',
          icon: Icons.view_kanban_outlined,
          selectedIcon: Icons.view_kanban,
          page: PipelinePage(),
        ),
        const ShellTab(
          label: 'People',
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          page: PeoplePage(),
        ),
        ShellTab(
          label: 'Activities',
          icon: Icons.task_alt_outlined,
          selectedIcon: Icons.task_alt,
          page: const ActivitiesPage(),
          badge: (context) => context
              .watch<CollectionCubit<Activity>>()
              .items
              .where(
                (a) =>
                    a.ownerId == currentMemberId && a.isOverdue(DateTime.now()),
              )
              .length,
        ),
        const ShellTab(
          label: 'Insights',
          icon: Icons.insights_outlined,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
