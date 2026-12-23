import 'package:lingoleap/core/core.dart';

import '../../domain/answer_check.dart';
import '../../domain/exercise.dart';
import '../cubits/session_cubit.dart';
import 'chunky.dart';
import 'mascot.dart';
import 'match_board.dart';

/// The exercise at the front of the session queue.
class ExerciseView extends StatelessWidget {
  const ExerciseView({super.key, required this.state, required this.onSubmit});

  final SessionState state;

  /// Called when the keyboard's done key is pressed.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final exercise = state.queue.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Text(
          exercise.kind.instruction,
          style: context.text.headlineSmall?.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 16),
        if (exercise.kind == ExerciseKind.match)
          MatchBoard(
            exercise: exercise,
            onDone: context.read<SessionCubit>().completeMatch,
          )
        else ...[
          MascotSays(
            exercise.prompt,
            mood: Mood.thinking,
            child: exercise.hint.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      exercise.hint,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          switch (exercise.kind) {
            ExerciseKind.wordBank => _WordBank(state: state),
            ExerciseKind.typed => _TypedAnswer(
              isLocked: state.isChecked,
              onSubmit: onSubmit,
            ),
            _ => _Options(state: state),
          },
        ],
      ],
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.state});

  final SessionState state;

  OptionTone _tone(int index, Exercise exercise) {
    final isPicked = state.picked.contains(index);
    if (!state.isChecked) {
      return isPicked ? OptionTone.selected : OptionTone.idle;
    }
    if (exercise.options[index] == exercise.answer) return OptionTone.right;
    return isPicked ? OptionTone.wrong : OptionTone.faded;
  }

  @override
  Widget build(BuildContext context) {
    final exercise = state.queue.first;
    return Column(
      spacing: 10,
      children: [
        for (final (i, option) in exercise.options.indexed)
          OptionTile(
            label: option,
            tone: _tone(i, exercise),
            onTap: state.isChecked
                ? null
                : () => context.read<SessionCubit>().toggle(i),
          ),
      ],
    );
  }
}

class _WordBank extends StatelessWidget {
  const _WordBank({required this.state});

  final SessionState state;

  @override
  Widget build(BuildContext context) {
    final exercise = state.queue.first;
    final toggle = context.read<SessionCubit>().toggle;
    final tone = switch (state.grade) {
      null => OptionTone.idle,
      Grade.wrong => OptionTone.wrong,
      _ => OptionTone.right,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(
                color: context.colors.outlineVariant,
                width: 2,
              ),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in state.picked)
                OptionTile(
                  dense: true,
                  label: exercise.options[i],
                  tone: tone,
                  onTap: state.isChecked ? null : () => toggle(i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final (i, word) in exercise.options.indexed)
              OptionTile(
                dense: true,
                label: word,
                tone: state.picked.contains(i)
                    ? OptionTone.faded
                    : OptionTone.idle,
                onTap: state.isChecked || state.picked.contains(i)
                    ? null
                    : () => toggle(i),
              ),
          ],
        ),
      ],
    );
  }
}

/// Text answer with keys for Spanish letters.
class _TypedAnswer extends StatefulWidget {
  const _TypedAnswer({required this.isLocked, required this.onSubmit});

  final bool isLocked;
  final VoidCallback onSubmit;

  @override
  State<_TypedAnswer> createState() => _TypedAnswerState();
}

class _TypedAnswerState extends State<_TypedAnswer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insert(String letter) {
    final text = _controller.text;
    final selection = _controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, letter),
      selection: TextSelection.collapsed(offset: start + letter.length),
    );
    context.read<SessionCubit>().type(_controller.text);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _controller,
        readOnly: widget.isLocked,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        style: context.text.titleLarge,
        decoration: const InputDecoration(hintText: 'Your answer'),
        onChanged: context.read<SessionCubit>().type,
        onSubmitted: (value) {
          if (!widget.isLocked && value.trim().isNotEmpty) widget.onSubmit();
        },
      ),
      const SizedBox(height: 14),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final letter in const ['á', 'é', 'í', 'ó', 'ú', 'ñ', 'ü'])
            OptionTile(
              dense: true,
              label: letter,
              tone: OptionTone.idle,
              onTap: widget.isLocked ? null : () => _insert(letter),
            ),
        ],
      ),
    ],
  );
}
