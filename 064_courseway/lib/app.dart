import 'package:courseway/core/core.dart';

import 'data/course_preview.dart';
import 'data/mappers.dart';
import 'domain/community.dart';
import 'domain/course.dart';
import 'domain/enrolment.dart';
import 'domain/note.dart';
import 'domain/profile.dart';
import 'domain/study_log.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/cubits/profile_cubit.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/learning_page.dart';
import 'presentation/pages/notebook_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/widgets/intro_artwork.dart';

const _brand = Brand(
  color: Color(0xFF0F766E),
  accent: Color(0xFFEA9A3E),
  font: BrandFont.manrope,
  radius: 12,
  lightBackground: Color(0xFFF7F5F0),
);

class CoursewayApp extends StatelessWidget {
  const CoursewayApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson, [
    Json Function(T item) toJson = readOnly,
  ]) => BlocProvider<CollectionCubit<T>>(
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
    title: 'Courseway',
    brand: _brand,
    requiresAccount: true,
    authArtwork: AuthArtwork(courses: previewCourses),
    intro: [
      IntroSlide(
        icon: Icons.menu_book_rounded,
        title: 'Learn something worth keeping',
        body:
            'Short written lessons from people who do the work, not videos '
            'you forget by Friday.',
        artwork: ShelfArtwork(courses: previewCourses),
      ),
      IntroSlide(
        icon: Icons.event_note_rounded,
        title: 'A plan that adapts',
        body:
            'Choose your days. Lessons are spread for you, and a missed day '
            'simply moves forward.',
        artwork: const PlanArtwork(),
      ),
      IntroSlide(
        icon: Icons.workspace_premium_rounded,
        title: 'Proof of what you can do',
        body:
            'Every certificate stands for finished lessons, a real project '
            'and a passed quiz.',
        artwork: CertificateArtwork(course: previewCourses.first),
      ),
    ],
    providers: [
      _collection<Course>('/courses', courseFromJson),
      _collection<Teacher>('/teachers', teacherFromJson),
      _collection<LearningPath>('/paths', pathFromJson),
      _collection<Enrolment>('/enrolments', enrolmentFromJson, enrolmentToJson),
      _collection<StudyEntry>('/studylog', studyFromJson, studyToJson),
      _collection<Note>('/notes', noteFromJson, noteToJson),
      _collection<Thread>('/threads', threadFromJson, threadToJson),
      _collection<Review>('/reviews', reviewFromJson, reviewToJson),
      BlocProvider<ProfileCubit>(
        lazy: false,
        create: (_) => ProfileCubit(
          RestRepository<LearnerProfile>(
            api: services.api,
            path: '/profiles',
            fromJson: profileFromJson,
            toJson: profileToJson,
          ),
        ),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Explore',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Learning',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          page: LearningPage(),
        ),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Notebook',
          icon: Icons.edit_note_rounded,
          page: NotebookPage(),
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
