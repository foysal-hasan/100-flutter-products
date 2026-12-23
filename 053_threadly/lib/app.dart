import 'package:threadly/core/core.dart';

import 'data/mappers.dart';
import 'data/safety_mapper.dart';
import 'domain/library.dart';
import 'domain/writer.dart';
import 'presentation/cubits/notes_cubit.dart';
import 'presentation/cubits/reading_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/safety/safety_cubit.dart';
import 'presentation/widgets/thread_artwork.dart';

class ThreadlyApp extends StatelessWidget {
  const ThreadlyApp({super.key, required this.services});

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
    title: 'Threadly',
    brand: const Brand(
      color: Color(0xFF0F172A),
      accent: Color(0xFFE11D48),
      radius: 12,
      lightBackground: Colors.white,
      darkBackground: Color(0xFF0B0D12),
    ),
    providers: [
      BlocProvider<ReadingCubit>(create: (_) => ReadingCubit(services)),
      BlocProvider<SafetyCubit>(
        create: (_) =>
            SafetyCubit(_repository('/safety', safetyFromJson, safetyToJson)),
      ),
      BlocProvider<CollectionCubit<Writer>>(
        lazy: false,
        create: (_) => CollectionCubit<Writer>(
          _repository('/writers', writerFromJson, writerToJson),
        ),
      ),
      BlocProvider<NotesCubit>(
        create: (_) =>
            NotesCubit(_repository('/notes', noteFromJson, noteToJson)),
      ),
      BlocProvider<CollectionCubit<Circle>>(
        lazy: false,
        create: (_) => CollectionCubit<Circle>(
          _repository('/circles', circleFromJson, circleToJson),
        ),
      ),
      BlocProvider<CollectionCubit<Draft>>(
        lazy: false,
        create: (_) => CollectionCubit<Draft>(
          _repository('/drafts', draftFromJson, draftToJson),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.notes_rounded,
        title: 'Words, joined up',
        body:
            'Post one note or a whole thread, then read any thread as a single '
            'quiet page.',
        artwork: ThreadArtwork(),
      ),
      IntroSlide(
        icon: Icons.workspaces_rounded,
        title: 'Your circles, your order',
        body:
            'Group writers into circles and pin them as tabs. The Following '
            'feed is strictly newest first.',
      ),
      IntroSlide(
        icon: Icons.mark_chat_read_rounded,
        title: 'You decide who replies',
        body:
            'Limit replies, hide the bad ones, and mute words you have read '
            'enough of.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const ThreadArtwork(isCompact: true),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Home',
          icon: Icons.view_agenda_outlined,
          selectedIcon: Icons.view_agenda_rounded,
          page: HomePage(),
        ),
        ShellTab(
          label: 'Search',
          icon: Icons.search_rounded,
          page: SearchPage(),
        ),
        ShellTab(
          label: 'Activity',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          page: ActivityPage(),
          badge: unseenActivity,
        ),
        ShellTab(
          label: 'Library',
          icon: Icons.bookmark_border_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: LibraryPage(),
        ),
        ShellTab(
          label: 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
