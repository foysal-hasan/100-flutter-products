import '../domain/course.dart';
import 'mappers.dart';
import 'mock_seed.dart';

/// Real covers for onboarding, shown before anything is loaded.
final List<Course> previewCourses = mockSeed['courses']!
    .map(courseFromJson)
    .take(6)
    .toList();
