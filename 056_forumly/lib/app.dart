import 'package:forumly/core/core.dart';

import 'data/forum_mappers.dart';
import 'domain/forum.dart';
import 'domain/moderation.dart';
import 'domain/people.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/forum_scope.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/feed_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/saved_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class ForumlyApp extends StatelessWidget {
  const ForumlyApp({super.key, required this.services});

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
    title: 'Forumly',
    brand: const Brand(
      color: Color(0xFF7C3AED),
      accent: Color(0xFFF97316),
      font: BrandFont.manrope,
      radius: 14,
    ),
    providers: [
      _collection<Community>(
        '/communities',
        communityFromJson,
        communityToJson,
      ),
      _collection<ForumThread>('/threads', threadFromJson, threadToJson),
      _collection<Reply>('/replies', replyFromJson, replyToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<Bond>('/bonds', bondFromJson, bondToJson),
      _collection<Report>('/reports', reportFromJson, reportToJson),
      _collection<Draft>('/drafts', draftFromJson, draftToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.forum_rounded,
        title: 'Good answers rise',
        body:
            'Threads branch, votes sort them, and the asker marks the reply that worked.',
        artwork: ConversationArtwork(),
      ),
      IntroSlide(
        icon: Icons.groups_rounded,
        title: 'Find your corner',
        body: 'Join communities with their own rules, or start one yourself.',
        artwork: CommunitiesArtwork(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const ConversationArtwork(showScore: false),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Feed',
          icon: Icons.forum_outlined,
          selectedIcon: Icons.forum_rounded,
          page: FeedPage(),
        ),
        const ShellTab(
          label: 'Explore',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Inbox',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          badge: (context) => context.watchUnread(),
          page: const InboxPage(),
        ),
        const ShellTab(
          label: 'Saved',
          icon: Icons.bookmark_border_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: SavedPage(),
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
