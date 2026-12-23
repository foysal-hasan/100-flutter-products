import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../cubits/quiz_cubit.dart';
import '../cubits/recorder.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';
import '../widgets/option_tile.dart';

/// Works through [katas] one at a time and explains every answer.
class QuizPage extends StatelessWidget {
  const QuizPage({super.key, required this.title, required this.katas});

  final String title;
  final List<Kata> katas;

  @override
  Widget build(BuildContext context) => BlocProvider<QuizCubit>(
    create: (context) => QuizCubit(katas, Recorder.of(context)),
    child: BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        final quiz = context.read<QuizCubit>();
        return Scaffold(
          appBar: AppBar(
            leading: CloseButton(onPressed: () => context.pop<void>()),
            title: Text(
              quiz.isFinished || katas.length == 1
                  ? title
                  : '$title, ${state.index + 1} of ${katas.length}',
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: state.index / katas.length,
                minHeight: 4,
                color: context.pass,
                backgroundColor: context.pass.withValues(alpha: 0.16),
              ),
            ),
          ),
          body: quiz.isFinished
              ? _Results(quiz: quiz, missed: state.missed, title: title)
              : _Question(
                  key: ValueKey(state.index),
                  kata: katas[state.index],
                  state: state,
                ),
        );
      },
    ),
  );
}

class _Question extends StatelessWidget {
  const _Question({super.key, required this.kata, required this.state});

  final Kata kata;
  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final quiz = context.read<QuizCubit>();
    final recall = context.watchDojo().recalls[kata.id];
    final choice = state.choice;
    final correct = choice == kata.answer;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              Row(
                children: [
                  Pill(kata.track, color: context.trackColor(kata.track)),
                  const SizedBox(width: 8),
                  Pill(kata.topic, color: context.colors.onSurfaceVariant),
                  const Spacer(),
                  IconButton(
                    tooltip: recall?.isStarred ?? false ? 'Unstar' : 'Star',
                    onPressed: () => Recorder.of(context).toggleStar(kata.id),
                    icon: Icon(
                      recall?.isStarred ?? false
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFF5A524),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(kata.prompt, style: context.text.headlineSmall),
              const SizedBox(height: 14),
              CodeBlock(kata.code, language: kata.track),
              const SizedBox(height: 16),
              for (final (i, option) in state.options.indexed)
                OptionTile(
                  key: ValueKey(option == kata.answer ? 'answer' : 'option_$i'),
                  label: option,
                  isAnswer: option == kata.answer,
                  isChosen: option == choice,
                  isRevealed: choice != null,
                  onTap: () => quiz.choose(option),
                ),
              if (choice != null) ...[
                const SizedBox(height: 8),
                Text(
                  correct ? 'Correct' : 'Not quite',
                  style: context.text.titleLarge?.copyWith(
                    color: correct ? context.pass : context.colors.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(kata.explanation, style: context.text.bodyLarge),
                const SizedBox(height: 14),
                _NoteRow(kataId: kata.id, note: recall?.note ?? ''),
              ],
            ],
          ),
        ),
        if (choice != null)
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: quiz.next,
                child: Text(
                  state.index + 1 == quiz.katas.length ? 'Finish' : 'Next',
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.kataId, required this.note});

  final String kataId;
  final String note;

  Future<void> _edit(BuildContext context) async {
    final recorder = Recorder.of(context);
    final text = await context.sheet<String>((_) => _NoteSheet(note: note));
    if (text != null) recorder.setNote(kataId, text);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _edit(context),
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.edit_note_rounded,
            size: 22,
            color: context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              note.isEmpty ? 'Add a note to yourself' : note,
              style: context.text.bodyMedium?.copyWith(
                color: note.isEmpty ? context.colors.onSurfaceVariant : null,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.note});

  final String note;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _text = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your note', style: context.text.titleLarge),
      const SizedBox(height: 14),
      TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'A rule or picture that helps you remember',
        ),
      ),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: () => context.pop(_text.text),
        child: const Text('Save note'),
      ),
    ],
  );
}

class _Results extends StatelessWidget {
  const _Results({
    required this.quiz,
    required this.missed,
    required this.title,
  });

  final QuizCubit quiz;
  final List<Kata> missed;
  final String title;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 28, 16, 32),
    children: [
      Text(
        '${quiz.score}/${quiz.katas.length}',
        style: context.text.displayLarge,
      ),
      Text(
        missed.isEmpty
            ? 'Everything right. +${quiz.score * Recorder.pointsPerAnswer} points'
            : '+${quiz.score * Recorder.pointsPerAnswer} points. The ones you missed are due again today.',
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 20),
      for (final k in missed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pill(
                  '${k.track}, ${k.topic}',
                  color: context.trackColor(k.track),
                ),
                const SizedBox(height: 10),
                CodeBlock(k.code, language: k.track),
                const SizedBox(height: 10),
                Text(k.explanation, style: context.text.bodyMedium),
              ],
            ),
          ),
        ),
      const SizedBox(height: 12),
      if (missed.isNotEmpty) ...[
        OutlinedButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => QuizPage(title: title, katas: missed),
            ),
          ),
          child: const Text('Repeat the missed ones'),
        ),
        const SizedBox(height: 12),
      ],
      FilledButton(onPressed: () => context.pop(), child: const Text('Done')),
    ],
  );
}
