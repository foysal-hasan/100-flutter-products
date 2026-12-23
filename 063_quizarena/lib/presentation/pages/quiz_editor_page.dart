import 'package:quizarena/core/core.dart';

import '../../domain/question.dart';
import '../../domain/quiz.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import 'question_editor_page.dart';

/// Creates or edits a quiz with reorderable questions.
class QuizEditorPage extends StatefulWidget {
  const QuizEditorPage({super.key, this.quiz});

  final Quiz? quiz;

  @override
  State<QuizEditorPage> createState() => _QuizEditorPageState();
}

class _QuizEditorPageState extends State<QuizEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.quiz?.title);
  late final _about = TextEditingController(text: widget.quiz?.description);
  late QuizCategory _category = widget.quiz?.category ?? QuizCategory.science;
  late List<Question> _questions = [...?widget.quiz?.questions];
  bool _isDirty = false;

  @override
  void dispose() {
    _title.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _edit([Question? question]) async {
    final saved = await context.push<Question>(
      QuestionEditorPage(category: _category, question: question),
    );
    if (saved == null || !mounted) return;
    setState(() {
      _isDirty = true;
      _questions = question == null
          ? [..._questions, saved]
          : [for (final q in _questions) q.id == saved.id ? saved : q];
    });
  }

  void _reorder(int from, int to) => setState(() {
    _isDirty = true;
    _questions.insert(to, _questions.removeAt(from));
  });

  void _save() {
    if (!_form.currentState!.validate()) return;
    final quizzes = context.read<CollectionCubit<Quiz>>();
    final base =
        widget.quiz ??
        Quiz(
          id: newId(),
          title: '',
          category: _category,
          author: context.userName,
          createdAt: DateTime.now(),
        );
    final quiz = base.copyWith(
      title: _title.text.trim(),
      description: _about.text.trim(),
      category: _category,
      questions: _questions,
    );
    widget.quiz == null ? quizzes.add(quiz) : quizzes.update(quiz);
    context
      ..pop<void>()
      ..toast(quiz.isPlayable ? 'Quiz saved' : 'Saved as draft');
  }

  Future<void> _leave() async {
    if (await context.confirm(
          title: 'Discard changes?',
          message: 'This quiz has unsaved changes.',
          action: 'Discard',
        ) &&
        mounted) {
      context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isDirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz == null ? 'New quiz' : 'Edit quiz'),
      ),
      body: Form(
        key: _form,
        onChanged: () {
          if (!_isDirty) setState(() => _isDirty = true);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _about,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<QuizCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in QuizCategory.values)
                  DropdownMenuItem(
                    value: c,
                    child: Row(
                      spacing: 10,
                      children: [CategoryBadge(c, size: 26), Text(c.label)],
                    ),
                  ),
              ],
              onChanged: (c) => setState(() => _category = c ?? _category),
            ),
            SectionHeader(
              'Questions (${_questions.length})',
              actionLabel: _questions.length < maxQuizQuestions ? 'Add' : null,
              onAction: _edit,
            ),
            if (_questions.isEmpty)
              EmptyState(
                icon: Icons.quiz_rounded,
                title: 'Add the first question',
                message: 'A quiz needs at least $minQuizQuestions.',
                actionLabel: 'Add question',
                onAction: _edit,
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: _questions.length,
                onReorderItem: _reorder,
                itemBuilder: (context, i) => _QuestionRow(
                  key: ValueKey(_questions[i].id),
                  index: i,
                  question: _questions[i],
                  onTap: () => _edit(_questions[i]),
                  onRemove: () => setState(() {
                    _isDirty = true;
                    _questions = [..._questions]..removeAt(i);
                  }),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: _save,
          child: Text(
            _questions.length < minQuizQuestions ? 'Save draft' : 'Save quiz',
          ),
        ),
      ),
    ),
  );
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    super.key,
    required this.index,
    required this.question,
    required this.onTap,
    required this.onRemove,
  });

  final int index;
  final Question question;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      onTap: onTap,
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.drag_indicator_rounded),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(question.text, style: context.text.titleSmall),
                Text(
                  '${question.difficulty.label}, ${question.answerText}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove question ${index + 1}',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    ),
  );
}
