import 'package:classmate/core/core.dart';

import 'data/mappers.dart';
import 'data/record_mappers.dart';
import 'domain/assignment.dart';
import 'domain/attendance.dart';
import 'domain/course.dart';
import 'domain/exam.dart';
import 'domain/gradebook.dart';
import 'domain/study.dart';
import 'domain/term.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/assignments_page.dart';
import 'presentation/pages/grades_page.dart';
import 'presentation/pages/study_page.dart';
import 'presentation/pages/timetable_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class ClassmateApp extends StatelessWidget {
  const ClassmateApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'ClassMate',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFFF59E0B),
      radius: 14,
    ),
    requiresAccount: true,
    authArtwork: const TimetableArtwork(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.calendar_view_week_rounded,
        title: 'Your week at a glance',
        body: 'Lessons, rooms and free hours, with breaks taken out for you.',
        artwork: TimetableArtwork(),
      ),
      IntroSlide(
        icon: Icons.school_rounded,
        title: 'Know the mark you need',
        body:
            'Weighted gradebooks work out what the final has to be for your target.',
        artwork: GradeArtwork(),
      ),
      IntroSlide(
        icon: Icons.auto_awesome_motion_rounded,
        title: 'Revision that plans itself',
        body:
            'List the exam topics and ClassMate spreads them over the days left.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Term>>(
        lazy: false,
        create: (_) => CollectionCubit(termRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SchoolBreak>>(
        lazy: false,
        create: (_) => CollectionCubit(breakRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Course>>(
        lazy: false,
        create: (_) => CollectionCubit(courseRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Assignment>>(
        lazy: false,
        create: (_) => CollectionCubit(assignmentRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<GradeItem>>(
        lazy: false,
        create: (_) => CollectionCubit(gradeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<AttendanceMark>>(
        lazy: false,
        create: (_) => CollectionCubit(attendanceRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Exam>>(
        lazy: false,
        create: (_) => CollectionCubit(examRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<StudySession>>(
        lazy: false,
        create: (_) => CollectionCubit(sessionRepository(services.api)),
      ),
      BlocProvider<PlannerSettingsCubit>(
        create: (_) => PlannerSettingsCubit(services),
      ),
      BlocProvider<ReadNoticesCubit>(create: (_) => ReadNoticesCubit(services)),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Today',
          icon: Icons.wb_sunny_outlined,
          selectedIcon: Icons.wb_sunny_rounded,
          page: TodayPage(),
        ),
        const ShellTab(
          label: 'Timetable',
          icon: Icons.calendar_view_week_outlined,
          selectedIcon: Icons.calendar_view_week_rounded,
          page: TimetablePage(),
        ),
        ShellTab(
          label: 'Tasks',
          icon: Icons.checklist_rounded,
          page: const AssignmentsPage(),
          badge: (context) => context
              .watch<CollectionCubit<Assignment>>()
              .items
              .where((a) => a.isOverdue(DateTime.now()))
              .length,
        ),
        const ShellTab(
          label: 'Grades',
          icon: Icons.school_outlined,
          selectedIcon: Icons.school_rounded,
          page: GradesPage(),
        ),
        const ShellTab(
          label: 'Study',
          icon: Icons.timer_outlined,
          selectedIcon: Icons.timer_rounded,
          page: StudyPage(),
        ),
      ],
    ),
  );
}
