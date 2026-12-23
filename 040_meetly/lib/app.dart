import 'package:meetly/core/core.dart';

import 'data/live_session_store.dart';
import 'data/repositories.dart';
import 'domain/agenda_template.dart';
import 'domain/follow_ups.dart';
import 'domain/meeting.dart';
import 'domain/person.dart';
import 'presentation/cubits/live_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/decisions_page.dart';
import 'presentation/pages/follow_ups_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/meetings_page.dart';
import 'presentation/pages/people_page.dart';
import 'presentation/widgets/brand_artwork.dart';

class MeetlyApp extends StatelessWidget {
  const MeetlyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Meetly',
    brand: const Brand(
      color: Color(0xFF1D4ED8),
      accent: Color(0xFFE11D48),
      font: BrandFont.plusJakartaSans,
      radius: 18,
    ),
    providers: [
      BlocProvider<CollectionCubit<Meeting>>(
        lazy: false,
        create: (_) => CollectionCubit(meetingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Person>>(
        lazy: false,
        create: (_) => CollectionCubit(personRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AgendaTemplate>>(
        lazy: false,
        create: (_) => CollectionCubit(templateRepository(services.api)),
      ),
      BlocProvider<LiveCubit>(
        create: (context) => LiveCubit(
          LiveSessionStore(services),
          context.read<CollectionCubit<Meeting>>(),
        ),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'Meetings that end on time',
        body:
            'A clock for every topic, and one tap to catch decisions and '
            'actions while people talk.',
        artwork: LiveArtwork(),
      ),
      IntroSlide(
        icon: Icons.task_alt_rounded,
        title: 'Nothing falls through',
        body:
            'Every action has an owner and a date. Open ones come along to the '
            'next agenda.',
      ),
      IntroSlide(
        icon: Icons.gavel_rounded,
        title: 'Remember why',
        body: 'A decision log with reasons, so old debates stay settled.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const LiveArtwork(compact: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Meetings',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          page: MeetingsPage(),
        ),
        ShellTab(
          label: 'Follow-ups',
          icon: Icons.task_alt_rounded,
          page: const FollowUpsPage(),
          badge: (context) => overdueCount(
            context.watch<CollectionCubit<Meeting>>().state.items,
            DateTime.now(),
            ownerId: myId,
          ),
        ),
        const ShellTab(
          label: 'Decisions',
          icon: Icons.gavel_rounded,
          page: DecisionsPage(),
        ),
        const ShellTab(
          label: 'People',
          icon: Icons.group_outlined,
          selectedIcon: Icons.group_rounded,
          page: PeoplePage(),
        ),
        const ShellTab(
          label: 'Insights',
          icon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
