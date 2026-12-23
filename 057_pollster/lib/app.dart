import 'package:pollster/core/core.dart';

import 'data/poll_mappers.dart';
import 'domain/people.dart';
import 'domain/poll.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/browse_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/my_polls_page.dart';
import 'presentation/pages/news_page.dart';
import 'presentation/pages/spotlight_page.dart';
import 'presentation/poll_scope.dart';
import 'presentation/widgets/intro_artwork.dart';

class PollsterApp extends StatelessWidget {
  const PollsterApp({super.key, required this.services});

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
    title: 'Pollster',
    brand: const Brand(
      color: Color(0xFF0E7490),
      accent: Color(0xFFFACC15),
      font: BrandFont.spaceGrotesk,
      radius: 24,
    ),
    providers: [
      _collection<Poll>('/polls', pollFromJson, pollToJson),
      _collection<PollComment>('/comments', commentFromJson, commentToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<Bond>('/bonds', bondFromJson, bondToJson),
      _collection<Report>('/reports', reportFromJson, reportToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.how_to_vote_rounded,
        title: 'Take a side in seconds',
        body: 'One question at a time. Vote first, then see where you stand.',
        artwork: PollArtwork(),
      ),
      IntroSlide(
        icon: Icons.format_list_numbered_rounded,
        title: 'Fair ways to decide',
        body:
            'Rank your favourites and an instant runoff finds the choice most people can live with.',
        artwork: RankingArtwork(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const PollArtwork(compact: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Spotlight',
          icon: Icons.bolt_outlined,
          selectedIcon: Icons.bolt_rounded,
          page: SpotlightPage(),
        ),
        const ShellTab(
          label: 'Browse',
          icon: Icons.grid_view_outlined,
          selectedIcon: Icons.grid_view_rounded,
          page: BrowsePage(),
        ),
        const ShellTab(
          label: 'My polls',
          icon: Icons.how_to_vote_outlined,
          selectedIcon: Icons.how_to_vote_rounded,
          page: MyPollsPage(),
        ),
        ShellTab(
          label: 'Activity',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          badge: (context) => context.watchUnread(),
          page: const NewsPage(),
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
