import 'package:inkpad/core/core.dart';

import 'data/mappers.dart';
import 'domain/note.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/journal_page.dart';
import 'presentation/pages/library_page.dart';
import 'presentation/pages/notes_page.dart';
import 'presentation/pages/reminders_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'presentation/widgets/trash_sweeper.dart';

class InkpadApp extends StatelessWidget {
  const InkpadApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFFA16207),
    font: BrandFont.dmSans,
    radius: 20,
    lightBackground: Color(0xFFFFFCF5),
    darkBackground: Color(0xFF171512),
  );

  CollectionCubit<T> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => CollectionCubit<T>(
    RestRepository<T>(
      api: services.api,
      path: path,
      fromJson: fromJson,
      toJson: toJson,
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Inkpad',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const NotesArt(),
    intro: const [
      IntroSlide(
        icon: Icons.sticky_note_2_rounded,
        title: 'Room for every thought',
        body: 'Lists, recipes, plans and half ideas, on paper you can colour.',
        artwork: NotesArt(),
      ),
      IntroSlide(
        icon: Icons.hub_rounded,
        title: 'Notes that know each other',
        body: 'Link one note to another and see everything that points back.',
      ),
      IntroSlide(
        icon: Icons.auto_stories_rounded,
        title: 'A line a day',
        body: 'The journal asks one question each day and keeps your streak.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Note>>(
        lazy: false,
        create: (_) => _collection<Note>('/notes', noteFromJson, noteToJson),
      ),
      BlocProvider<CollectionCubit<Notebook>>(
        lazy: false,
        create: (_) => _collection<Notebook>(
          '/notebooks',
          notebookFromJson,
          notebookToJson,
        ),
      ),
      BlocProvider<CollectionCubit<NoteTemplate>>(
        lazy: false,
        create: (_) => _collection<NoteTemplate>(
          '/templates',
          templateFromJson,
          templateToJson,
        ),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    home: const TrashSweeper(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Notes',
            icon: Icons.sticky_note_2_outlined,
            selectedIcon: Icons.sticky_note_2_rounded,
            page: NotesPage(),
          ),
          ShellTab(
            label: 'Library',
            icon: Icons.collections_bookmark_outlined,
            selectedIcon: Icons.collections_bookmark_rounded,
            page: LibraryPage(),
          ),
          ShellTab(
            label: 'Reminders',
            icon: Icons.alarm_rounded,
            page: RemindersPage(),
            badge: dueReminders,
          ),
          ShellTab(
            label: 'Journal',
            icon: Icons.auto_stories_outlined,
            selectedIcon: Icons.auto_stories_rounded,
            page: JournalPage(),
          ),
        ],
      ),
    ),
  );
}
