import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../../domain/course.dart';
import '../learn_context.dart';
import 'thread_page.dart';

/// Posts a question about a course or one of its lessons.
class AskPage extends StatefulWidget {
  const AskPage({super.key, required this.course, this.lessonId = ''});

  final Course course;
  final String lessonId;

  @override
  State<AskPage> createState() => _AskPageState();
}

class _AskPageState extends State<AskPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  late String _lessonId = widget.lessonId;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  /// Questions sharing a longer word with the title.
  List<Thread> _similar() {
    final words = _title.text
        .toLowerCase()
        .split(RegExp(r'\W+'))
        .where((w) => w.length > 3)
        .toSet();
    if (words.isEmpty) return const [];
    return context
        .readAll<Thread>()
        .where((t) => t.courseId == widget.course.id)
        .where((t) => words.any('${t.title} ${t.body}'.toLowerCase().contains))
        .take(2)
        .toList();
  }

  void _post() {
    if (!_form.currentState!.validate()) return;
    final thread = Thread(
      id: newId(),
      courseId: widget.course.id,
      lessonId: _lessonId,
      author: context.userName,
      title: _title.text.trim(),
      body: _body.text.trim(),
      at: DateTime.now(),
    );
    context.read<CollectionCubit<Thread>>().add(thread);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ThreadPage(threadId: thread.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final similar = _similar();
    return Scaffold(
      appBar: AppBar(title: const Text('Ask a question')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _lessonId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'About'),
              items: [
                DropdownMenuItem(value: '', child: Text(widget.course.title)),
                for (final (i, l) in widget.course.lessons.indexed)
                  DropdownMenuItem(
                    value: l.id,
                    child: Text('Lesson ${i + 1}: ${l.title}'),
                  ),
              ],
              onChanged: (id) => setState(() => _lessonId = id ?? ''),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _title,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Question in one line',
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _body,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(
                labelText: 'Details',
                hintText: 'What did you try? What happened?',
              ),
            ),
            if (similar.isNotEmpty) ...[
              const SectionHeader('Is it one of these?'),
              for (final thread in similar)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () =>
                        context.push<void>(ThreadPage(threadId: thread.id)),
                    title: Text(thread.title),
                    trailing: Icon(
                      thread.isSolved
                          ? Icons.check_circle_rounded
                          : Icons.chevron_right_rounded,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: _post,
          child: const Text('Post question'),
        ),
      ),
    );
  }
}
