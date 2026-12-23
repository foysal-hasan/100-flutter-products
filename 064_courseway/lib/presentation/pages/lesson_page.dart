import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/note.dart';
import '../cubits/prefs_cubit.dart';
import '../learn_context.dart';
import '../widgets/check_card.dart';
import '../widgets/lesson_block_view.dart';
import '../widgets/note_card.dart';
import 'ask_page.dart';
import 'note_sheet.dart';
import 'project_page.dart';

/// Reader for one lesson. Answering its question finishes the lesson.
class LessonPage extends StatefulWidget {
  const LessonPage({super.key, required this.courseId, required this.lessonId});

  final String courseId;
  final String lessonId;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final _scroll = ScrollController();
  final _read = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _read.dispose();
    super.dispose();
  }

  void _onScroll() {
    final max = _scroll.position.maxScrollExtent;
    final value = max <= 0 ? 1.0 : (_scroll.offset / max).clamp(0.0, 1.0);
    if (value > _read.value) _read.value = value;
  }

  void _addNote({String quote = ''}) => context.sheet<void>(
    (_) => NoteSheet(
      courseId: widget.courseId,
      lessonId: widget.lessonId,
      quote: quote,
    ),
  );

  void _go(Widget page) => Navigator.of(
    context,
  ).pushReplacement(MaterialPageRoute<void>(builder: (_) => page));

  void _cycleTextSize() {
    final prefs = context.read<PrefsCubit>();
    const scales = LearnPrefs.textScales;
    final next = (scales.indexOf(prefs.state.textScale) + 1) % scales.length;
    prefs.setTextScale(scales[next]);
  }

  @override
  Widget build(BuildContext context) {
    final course = context.course(widget.courseId);
    final lesson = course?.lesson(widget.lessonId);
    if (course == null || lesson == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.article_outlined,
          title: 'This lesson is no longer available',
        ),
      );
    }
    final index = course.lessons.indexOf(lesson);
    final enrolment = context.watchEnrolment(course.id);
    final isDone = enrolment?.completed.containsKey(lesson.id) ?? false;
    final notes = context
        .watchAll<Note>()
        .where((n) => n.lessonId == lesson.id)
        .toList();
    final scale = context.watch<PrefsCubit>().state.textScale;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Lesson ${index + 1} of ${course.lessons.length}',
          style: context.text.titleMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Text size',
            onPressed: _cycleTextSize,
            icon: const Icon(Icons.format_size_rounded),
          ),
          IconButton(
            tooltip: 'Ask about this lesson',
            onPressed: () => context.push<void>(
              AskPage(course: course, lessonId: lesson.id),
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: 'Add note',
            onPressed: _addNote,
            icon: const Icon(Icons.edit_note_rounded),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: ValueListenableBuilder<double>(
            valueListenable: _read,
            builder: (_, value, _) => LinearProgressIndicator(
              value: isDone ? 1 : value,
              minHeight: 4,
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 32),
        children: [
          Text(
            lesson.title,
            style: context.text.headlineMedium?.copyWith(height: 1.15),
          ),
          const SizedBox(height: 6),
          Text(
            '${course.title}, ${lesson.minutes} min',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 2,
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(context).scale(1) * scale,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final group in groupBlocks(lesson.blocks))
                      LessonBlockView(
                        blocks: group,
                        onQuote: (text) => _addNote(quote: text),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (notes.isNotEmpty) ...[
            const SectionHeader('Your notes'),
            for (final note in notes) NoteCard(note: note, showSource: false),
          ],
          const SectionHeader('Check yourself'),
          CheckCard(
            // Enrolling starts the question over so the answer counts.
            key: ValueKey(enrolment != null),
            item: lesson.check,
            isDone: isDone,
            onPassed: () => context.finishLesson(course, lesson),
          ),
          if (enrolment == null) ...[
            const SizedBox(height: 16),
            Text(
              'This is a free preview. Enrol to save your progress and open '
              'the other lessons.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: _BottomAction(
          course: course,
          index: index,
          isEnrolled: enrolment != null,
          isDone: isDone,
          onOpen: _go,
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.course,
    required this.index,
    required this.isEnrolled,
    required this.isDone,
    required this.onOpen,
  });

  final Course course;
  final int index;
  final bool isEnrolled;
  final bool isDone;
  final ValueChanged<Widget> onOpen;

  @override
  Widget build(BuildContext context) {
    if (!isEnrolled) {
      return FilledButton(
        onPressed: () => context.enrol(course),
        child: const Text('Enrol for free'),
      );
    }
    if (!isDone) {
      return const FilledButton(
        onPressed: null,
        child: Text('Answer the question to finish'),
      );
    }
    final next = course.lessons.elementAtOrNull(index + 1);
    return FilledButton(
      onPressed: () => onOpen(
        next == null
            ? ProjectPage(courseId: course.id)
            : LessonPage(courseId: course.id, lessonId: next.id),
      ),
      child: Text(
        next == null ? 'Go to the project' : 'Next: ${next.title}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
