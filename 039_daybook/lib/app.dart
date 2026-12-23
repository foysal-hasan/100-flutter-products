import 'package:daybook/core/core.dart';

import 'data/repositories.dart';
import 'domain/diary_entry.dart';
import 'domain/letter.dart';
import 'domain/prompts.dart';
import 'presentation/cubits/draft_cubit.dart';
import 'presentation/cubits/lock_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/calendar_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/journal_page.dart';
import 'presentation/pages/lock_page.dart';
import 'presentation/pages/look_back_page.dart';
import 'presentation/widgets/brand_artwork.dart';

class DaybookApp extends StatelessWidget {
  const DaybookApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Daybook',
    brand: const Brand(
      color: Color(0xFF92400E),
      accent: Color(0xFF4D7C0F),
      font: BrandFont.playfairDisplay,
      radius: 6,
      lightBackground: Color(0xFFFAF5EC),
      darkBackground: Color(0xFF1A1512),
    ),
    providers: [
      BlocProvider<CollectionCubit<DiaryEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(diaryRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Journal>>(
        lazy: false,
        create: (_) => CollectionCubit(journalRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Letter>>(
        lazy: false,
        create: (_) => CollectionCubit(letterRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CustomPrompt>>(
        lazy: false,
        create: (_) => CollectionCubit(promptRepository(services.api)),
      ),
      BlocProvider<DraftCubit>(create: (_) => DraftCubit(DraftStore(services))),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<LockCubit>(
        create: (_) => LockCubit(PasscodeStore(services)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.auto_stories_rounded,
        title: 'A quiet place to write',
        body:
            'One line or ten pages. Daybook keeps the date, the place and how '
            'it felt.',
        artwork: NotebookArtwork(),
      ),
      IntroSlide(
        icon: Icons.grid_on_rounded,
        title: 'See the colour of your year',
        body: 'Moods become a calendar, and patterns become visible.',
        artwork: MoodYearArtwork(),
      ),
      IntroSlide(
        icon: Icons.lock_clock_rounded,
        title: 'Write to the person you will be',
        body: 'Seal a letter today and open it on the day you choose.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const NotebookArtwork(compact: true),
    home: const LockGate(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Journal',
            icon: Icons.auto_stories_outlined,
            selectedIcon: Icons.auto_stories_rounded,
            page: JournalPage(),
          ),
          ShellTab(
            label: 'Calendar',
            icon: Icons.calendar_month_outlined,
            selectedIcon: Icons.calendar_month_rounded,
            page: CalendarPage(),
          ),
          ShellTab(
            label: 'Look back',
            icon: Icons.history_edu_rounded,
            page: LookBackPage(),
            badge: LookBackPage.newCount,
          ),
          ShellTab(
            label: 'Insights',
            icon: Icons.insights_rounded,
            page: InsightsPage(),
          ),
        ],
      ),
    ),
  );
}
