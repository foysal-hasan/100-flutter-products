import 'package:bookclub/core/core.dart';

import 'data/mappers.dart';
import 'data/people_mappers.dart';
import 'domain/book.dart';
import 'domain/club.dart';
import 'domain/meeting.dart';
import 'domain/people.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/clubs_page.dart';
import 'presentation/pages/meetings_page.dart';
import 'presentation/pages/news_page.dart';
import 'presentation/pages/shelf_page.dart';
import 'presentation/pages/stats_page.dart';
import 'presentation/room_scope.dart';
import 'presentation/widgets/intro_artwork.dart';

class BookClubApp extends StatelessWidget {
  const BookClubApp({super.key, required this.services});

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
    title: 'BookClub',
    brand: const Brand(
      color: Color(0xFF78350F),
      accent: Color(0xFFB45309),
      font: BrandFont.playfairDisplay,
      radius: 8,
      lightBackground: Color(0xFFFAF5EC),
      darkBackground: Color(0xFF191411),
    ),
    providers: [
      _collection<Book>('/books', bookFromJson, bookToJson),
      _collection<ShelfEntry>('/shelf', shelfFromJson, shelfToJson),
      _collection<ReadingSession>('/sessions', sessionFromJson, sessionToJson),
      _collection<Note>('/notes', noteFromJson, noteToJson),
      _collection<Club>('/clubs', clubFromJson, clubToJson),
      _collection<ClubPost>('/posts', postFromJson, postToJson),
      _collection<Nomination>(
        '/nominations',
        nominationFromJson,
        nominationToJson,
      ),
      _collection<Meeting>('/meetings', meetingFromJson, meetingToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<Bond>('/bonds', bondFromJson, bondToJson),
      _collection<Report>('/reports', reportFromJson, reportToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.auto_stories_rounded,
        title: 'Read together, at your pace',
        body: 'Join a club, follow its plan and see what to read today.',
        artwork: ShelfArtwork(),
      ),
      IntroSlide(
        icon: Icons.lock_rounded,
        title: 'Talk without spoilers',
        body: 'Posts from later pages stay closed until you get there.',
        artwork: SpoilerArtwork(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const ShelfArtwork(rows: 1),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Shelf',
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories_rounded,
          page: ShelfPage(),
        ),
        const ShellTab(
          label: 'Clubs',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          page: ClubsPage(),
        ),
        const ShellTab(
          label: 'Meetings',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event_rounded,
          page: MeetingsPage(),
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
          icon: Icons.insights_outlined,
          selectedIcon: Icons.insights_rounded,
          page: StatsPage(),
        ),
      ],
    ),
  );
}
