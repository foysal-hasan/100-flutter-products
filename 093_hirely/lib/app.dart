import 'package:hirely/core/core.dart';

import 'data/candidate_repositories.dart';
import 'data/repositories.dart';
import 'domain/application.dart';
import 'domain/company.dart';
import 'domain/conversation.dart';
import 'domain/document.dart';
import 'domain/interview.dart';
import 'domain/job.dart';
import 'domain/job_filter.dart';
import 'domain/profile.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/applications_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/messages_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/widgets/intro_art.dart';

class HirelyApp extends StatelessWidget {
  const HirelyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Hirely',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFFFBBF24),
      font: BrandFont.plusJakartaSans,
      radius: 22,
    ),
    requiresAccount: true,
    authArtwork: const MatchArt(),
    intro: const [
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'See why a job fits',
        body:
            'Every match score shows the skills, pay, place and experience behind it.',
        artwork: MatchArt(),
      ),
      IntroSlide(
        icon: Icons.assignment_turned_in_outlined,
        title: 'Never lose track',
        body:
            'Applications, interviews, notes and follow-ups in one place, not in a spreadsheet.',
      ),
      IntroSlide(
        icon: Icons.balance_rounded,
        title: 'Choose with a clear head',
        body: 'Put offers side by side: pay, holidays, office days, deadlines.',
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Job>>(
        lazy: false,
        create: (_) => CollectionCubit<Job>(jobRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedJob>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<SavedJob>(savedJobRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedSearch>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<SavedSearch>(savedSearchRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Company>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Company>(companyRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit<Review>(reviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Follow>>(
        lazy: false,
        create: (_) => CollectionCubit<Follow>(followRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Profile>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Profile>(profileRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Application>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Application>(applicationRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Interview>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Interview>(interviewRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Document>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Document>(documentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Conversation>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Conversation>(conversationRepository(services.api)),
      ),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Jobs',
          icon: Icons.search_rounded,
          page: SearchPage(),
        ),
        const ShellTab(
          label: 'Applied',
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          page: ApplicationsPage(),
        ),
        ShellTab(
          label: 'Messages',
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          page: const MessagesPage(),
          badge: (context) => context
              .watch<CollectionCubit<Conversation>>()
              .items
              .fold(0, (sum, c) => sum + c.unread),
        ),
        const ShellTab(
          label: 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
