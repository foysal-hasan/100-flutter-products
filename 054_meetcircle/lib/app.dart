import 'package:meetcircle/core/core.dart';

import 'data/mappers.dart';
import 'data/safety_mapper.dart';
import 'domain/circle.dart';
import 'domain/member.dart';
import 'presentation/cubits/events_cubit.dart';
import 'presentation/cubits/meet_settings_cubit.dart';
import 'presentation/pages/circles_page.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/me_page.dart';
import 'presentation/pages/plans_page.dart';
import 'presentation/safety/safety_cubit.dart';
import 'presentation/widgets/poster_artwork.dart';

class MeetcircleApp extends StatelessWidget {
  const MeetcircleApp({super.key, required this.services});

  final AppServices services;

  RestRepository<T> _repository<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => RestRepository<T>(
    api: services.api,
    path: path,
    fromJson: fromJson,
    toJson: toJson,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'MeetCircle',
    brand: const Brand(
      color: Color(0xFFC2410C),
      accent: Color(0xFF0F766E),
      font: BrandFont.sora,
      radius: 24,
      lightBackground: Color(0xFFFFF8F1),
    ),
    providers: [
      BlocProvider<MeetSettingsCubit>(
        create: (_) => MeetSettingsCubit(services),
      ),
      BlocProvider<SafetyCubit>(
        create: (_) =>
            SafetyCubit(_repository('/safety', safetyFromJson, safetyToJson)),
      ),
      BlocProvider<CollectionCubit<Member>>(
        lazy: false,
        create: (_) => CollectionCubit<Member>(
          _repository('/members', memberFromJson, memberToJson),
        ),
      ),
      BlocProvider<CollectionCubit<Circle>>(
        lazy: false,
        create: (_) => CollectionCubit<Circle>(
          _repository('/circles', circleFromJson, circleToJson),
        ),
      ),
      BlocProvider<EventsCubit>(
        create: (_) =>
            EventsCubit(_repository('/events', meetupFromJson, meetupToJson)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.celebration_rounded,
        title: 'Your city, this week',
        body:
            'Vinyl nights, dumplings, cold swims. Find something close, bring '
            'a guest, and get a seat.',
        artwork: PosterArtwork(),
      ),
      IntroSlide(
        icon: Icons.groups_rounded,
        title: 'Strangers once, then a circle',
        body:
            'Join circles that keep meeting, or start one and choose who gets '
            'in.',
      ),
      IntroSlide(
        icon: Icons.campaign_rounded,
        title: 'Hosting without the spreadsheet',
        body:
            'Seats, waitlist, who brings what, and check-in at the door are '
            'taken care of.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const PosterArtwork(isWide: true),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Discover',
          icon: Icons.travel_explore_rounded,
          page: DiscoverPage(),
        ),
        ShellTab(
          label: 'Plans',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          page: PlansPage(),
        ),
        ShellTab(
          label: 'Circles',
          icon: Icons.groups_2_outlined,
          selectedIcon: Icons.groups_2_rounded,
          page: CirclesPage(),
        ),
        ShellTab(
          label: 'Inbox',
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox_rounded,
          page: InboxPage(),
          badge: unseenNotices,
        ),
        ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: MePage(),
        ),
      ],
    ),
  );
}
