import 'package:helpdesk/core/core.dart';

import 'data/mappers.dart';
import 'domain/library.dart';
import 'domain/people.dart';
import 'domain/sla.dart';
import 'domain/ticket.dart';
import 'domain/ticket_view.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/customers_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/queue_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/team_page.dart';
import 'presentation/widgets/intro_art.dart';

class HelpDeskApp extends StatelessWidget {
  const HelpDeskApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'HelpDesk',
    brand: const Brand(color: Color(0xFF0284C7), radius: 10),
    providers: [
      _collection<Ticket>('/tickets', ticketFromJson, ticketToJson),
      _collection<Customer>('/customers', customerFromJson, customerToJson),
      _collection<Agent>('/agents', agentFromJson, agentToJson),
      _collection<Macro>('/macros', macroFromJson, macroToJson),
      _collection<Article>('/articles', articleFromJson, articleToJson),
      _collection<SlaPolicy>('/policies', policyFromJson, policyToJson),
      _collection<TicketView>('/views', viewFromJson, viewToJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.inbox_rounded,
        artwork: QueueArt(),
        title: 'The next deadline is always on top',
        body:
            'Every ticket counts down to its target. Waiting on the customer '
            'stops the clock.',
      ),
      IntroSlide(
        icon: Icons.forum_rounded,
        artwork: ReplyArt(),
        title: 'Answer once, reuse it forever',
        body:
            'Macros and articles fill in the reply. Private notes keep the '
            'team in step.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const QueueArt(count: 2),
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Queue',
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox_rounded,
          page: const QueuePage(),
          badge: (context) => context
              .watch<CollectionCubit<Ticket>>()
              .items
              .where((t) => !t.isSolved && t.isUnassigned)
              .length,
        ),
        const ShellTab(
          label: 'Customers',
          icon: Icons.contacts_outlined,
          selectedIcon: Icons.contacts_rounded,
          page: CustomersPage(),
        ),
        const ShellTab(
          label: 'Library',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          page: LibraryPage(),
        ),
        const ShellTab(
          label: 'Team',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          page: TeamPage(),
        ),
        const ShellTab(
          label: 'Reports',
          icon: Icons.insights_rounded,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
