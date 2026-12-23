import 'package:classmate/core/core.dart';

import 'seed_courses.dart';
import 'seed_records.dart';
import 'seed_tasks.dart';

final MockSeed mockSeed = {
  'terms': seedTerms,
  'breaks': seedBreaks,
  'courses': seedCourses,
  'assignments': seedAssignments,
  'grades': seedGrades,
  'attendance': seedAttendance(),
  'exams': seedExams,
  'sessions': seedSessions(),
};
