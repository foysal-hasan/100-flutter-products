import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../learn_context.dart';
import 'quiz_page.dart';

/// Write, check and hand in the course project.
class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.courseId});

  final String courseId;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  late final Enrolment? _initial = context
      .read<CollectionCubit<Enrolment>>()
      .byId(widget.courseId);
  late final _text = TextEditingController(text: _initial?.project.text);
  late Set<int> _checked = {...?_initial?.project.checked};

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  ProjectWork get _work => ProjectWork(text: _text.text, checked: _checked);

  void _saveDraft() {
    context
      ..changeEnrolment(
        widget.courseId,
        (e) => e.saveDraft(_text.text.trim(), _checked),
      )
      ..toast('Draft saved');
  }

  void _submit(Course course) {
    context
      ..changeEnrolment(
        widget.courseId,
        (e) => e
            .saveDraft(_text.text.trim(), _checked)
            .submitProject(course.project, DateTime.now()),
      )
      ..toast('Project handed in. The final quiz is open.');
  }

  @override
  Widget build(BuildContext context) {
    final course = context.course(widget.courseId);
    final enrolment = context.watchEnrolment(widget.courseId);
    if (course == null || enrolment == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.design_services_rounded,
          title: 'Enrol to work on this project',
        ),
      );
    }
    final brief = course.project;
    final isSubmitted = enrolment.project.isSubmitted;
    final problem = _work.problem(brief);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project'),
        actions: [
          if (isSubmitted && !enrolment.isCertified)
            TextButton(
              onPressed: () => context.changeEnrolment(
                widget.courseId,
                (e) => e.reopenProject(),
              ),
              child: const Text('Reopen'),
            )
          else if (!isSubmitted)
            TextButton(onPressed: _saveDraft, child: const Text('Save draft')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(brief.title, style: context.text.headlineSmall),
          const SizedBox(height: 8),
          Text(
            brief.brief,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          if (isSubmitted) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Pill(
                'Handed in ${Fmt.date(enrolment.project.submittedAt!)}',
                icon: Icons.check_rounded,
              ),
            ),
          ],
          const SectionHeader('Your work'),
          TextField(
            controller: _text,
            readOnly: isSubmitted,
            minLines: 7,
            maxLines: 14,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Describe what you made and what you learned.',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_work.words} words, at least $minProjectWords',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Check your work'),
          Card(
            child: Column(
              children: [
                for (final (i, point) in brief.rubric.indexed)
                  CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(point),
                    value: _checked.contains(i),
                    onChanged: isSubmitted
                        ? null
                        : (on) => setState(
                            () => _checked = on ?? false
                                ? {..._checked, i}
                                : _checked.difference({i}),
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: isSubmitted
            ? FilledButton(
                onPressed: enrolment.isCertified
                    ? null
                    : () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizPage(courseId: course.id),
                        ),
                      ),
                child: Text(
                  enrolment.isCertified
                      ? 'Course completed'
                      : 'Take the final quiz',
                ),
              )
            : FilledButton(
                onPressed: problem == null ? () => _submit(course) : null,
                child: Text(problem ?? 'Hand in project'),
              ),
      ),
    );
  }
}
