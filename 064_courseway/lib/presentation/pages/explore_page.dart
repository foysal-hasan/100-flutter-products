import 'package:courseway/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/course.dart';
import '../learn_context.dart';
import '../widgets/course_cover.dart';
import '../widgets/course_tile.dart';
import '../widgets/inbox_button.dart';
import 'filter_sheet.dart';
import 'lesson_page.dart';
import 'path_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  CourseQuery _query = const CourseQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = CourseQuery(sort: _query.sort));
  }

  Future<void> _filter() async {
    final next = await context.sheet<CourseQuery>(
      (_) => FilterSheet(query: _query),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Courseway'),
      actions: const [ThemeToggleButton(), InboxButton()],
    ),
    body: CollectionView<Course>(
      builder: (context, courses) {
        final found = _query.apply(
          courses,
          teacherNames: {
            for (final t in context.watchAll<Teacher>()) t.id: t.name,
          },
          ratings: context.watchRatings,
          saved: context.watchProfile.saved,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Courses, lessons, teachers',
                    onChanged: (text) =>
                        setState(() => _query = _query.copyWith(text: text)),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Filter and sort',
                  onPressed: _filter,
                  icon: Badge.count(
                    count: _query.filterCount,
                    isLabelVisible: _query.filterCount > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ChoiceChips<String?>(
              values: [
                null,
                ...{for (final c in courses) c.category},
              ],
              selected: _query.category,
              labelOf: (c) => c ?? 'All',
              onSelected: (c) =>
                  setState(() => _query = _query.copyWith(category: () => c)),
            ),
            const SizedBox(height: 18),
            if (!_query.isActive) ...[
              const _ContinueCard(),
              const SectionHeader('Learning paths'),
              const _Paths(),
              const SectionHeader('All courses'),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  found.length == 1 ? '1 course' : '${found.length} courses',
                  style: context.text.titleMedium,
                ),
              ),
            if (found.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching courses',
                message: 'Try fewer filters or another word.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final course in found)
              CourseTile(
                course: course,
                trailing: SaveButton(course: course),
              ),
          ],
        );
      },
    ),
  );
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watchProfile.saved.contains(course.id);
    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save course',
      onPressed: () => context.toggleSaved(course.id),
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
        color: isSaved ? context.colors.tertiary : null,
      ),
    );
  }
}

/// The next open lesson of the focus or most advanced course.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard();

  @override
  Widget build(BuildContext context) {
    final next = context.watchPlan.days.firstOrNull?.lessons.firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final course = next.course;
    final progress = context.watchEnrolment(course.id)?.progress(course) ?? 0;
    final soft = Colors.white.withValues(alpha: 0.85);
    return Material(
      color: const Color(0xFF0B4F4A),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push<void>(
          LessonPage(courseId: course.id, lessonId: next.lesson.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              CourseCover(course: course, width: 78, height: 100),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue where you stopped',
                      style: context.text.bodySmall?.copyWith(color: soft),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next.lesson.title,
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${course.title}, ${next.lesson.minutes} min',
                      style: context.text.bodyMedium?.copyWith(color: soft),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(5),
                      color: const Color(0xFFF3B261),
                      backgroundColor: Colors.white24,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Paths extends StatelessWidget {
  const _Paths();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final path in context.watchAll<LearningPath>())
            SizedBox(
              width: 236,
              child: AppCard(
                onTap: () => context.push<void>(PathPage(path: path)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 74,
                      child: Stack(
                        children: [
                          for (final (i, id) in path.courseIds.indexed)
                            if (context.course(id) case final course?)
                              Positioned(
                                left: i * 42,
                                child: CourseCover(
                                  course: course,
                                  width: 58,
                                  height: 74,
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(path.title, style: context.text.titleMedium),
                    Text(
                      '${path.courseIds.length} courses',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
