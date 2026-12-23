import 'package:volunteerly/core/core.dart';

import 'data/mappers.dart';
import 'data/people_mappers.dart';
import 'domain/commitment.dart';
import 'domain/matching.dart';
import 'domain/opportunity.dart';
import 'domain/people.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/field_scope.dart';
import 'presentation/pages/crew_page.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/impact_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/shifts_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class VolunteerlyApp extends StatelessWidget {
  const VolunteerlyApp({super.key, required this.services});

  final AppServices services;

  /// Provides one REST collection to the whole app.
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
    title: 'Volunteerly',
    brand: const Brand(
      color: Color(0xFF15803D),
      accent: Color(0xFFF59E0B),
      font: BrandFont.dmSans,
      radius: 20,
    ),
    providers: [
      _collection<Organisation>(
        '/organisations',
        organisationFromJson,
        organisationToJson,
      ),
      _collection<Opportunity>(
        '/opportunities',
        opportunityFromJson,
        opportunityToJson,
      ),
      _collection<Commitment>(
        '/commitments',
        commitmentFromJson,
        commitmentToJson,
      ),
      _collection<VolunteerProfile>('/profile', profileFromJson, profileToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<Crew>('/crews', crewFromJson, crewToJson),
      _collection<CrewUpdate>('/updates', updateFromJson, updateToJson),
      _collection<Signup>('/signups', signupFromJson, signupToJson),
      _collection<Bond>('/bonds', bondFromJson, bondToJson),
      _collection<Report>('/reports', reportFromJson, reportToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.eco_rounded,
        title: 'Watch your time grow',
        body:
            'Every hour you give becomes a leaf, and you see what it achieved.',
        artwork: TreeArtwork(),
      ),
      IntroSlide(
        icon: Icons.event_available_rounded,
        title: 'Shifts that fit your week',
        body:
            'Tell us what you like and when you are free. We do the matching.',
        artwork: WeekArtwork(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const TreeArtwork(compact: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Impact',
          icon: Icons.eco_outlined,
          selectedIcon: Icons.eco_rounded,
          page: ImpactPage(),
        ),
        const ShellTab(
          label: 'Discover',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: DiscoverPage(),
        ),
        const ShellTab(
          label: 'Shifts',
          icon: Icons.event_available_outlined,
          selectedIcon: Icons.event_available_rounded,
          page: ShiftsPage(),
        ),
        const ShellTab(
          label: 'Crew',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          page: CrewPage(),
        ),
        ShellTab(
          label: 'Inbox',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          badge: (context) => context.watchPending(),
          page: const InboxPage(),
        ),
      ],
    ),
  );
}
