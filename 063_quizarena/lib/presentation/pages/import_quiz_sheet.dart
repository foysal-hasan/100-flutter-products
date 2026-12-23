import 'package:flutter/services.dart';
import 'package:quizarena/core/core.dart';

import '../../domain/quiz.dart';
import 'quiz_page.dart';

/// Adds a quiz from a shared code.
class ImportQuizSheet extends StatefulWidget {
  const ImportQuizSheet({super.key, required this.opener});

  /// Context below the sheet, used to open the added quiz.
  final BuildContext opener;

  @override
  State<ImportQuizSheet> createState() => _ImportQuizSheetState();
}

class _ImportQuizSheetState extends State<ImportQuizSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted) setState(() => _code.text = data?.text ?? '');
  }

  void _add() {
    final quiz = QuizCode.decode(_code.text, now: DateTime.now());
    if (quiz == null) {
      setState(() => _error = 'This is not a complete quiz code');
      return;
    }
    context.read<CollectionCubit<Quiz>>().add(quiz);
    context.pop<void>();
    if (widget.opener.mounted) {
      widget.opener.push<void>(QuizPage(quizId: quiz.id));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Add a quiz', style: context.text.titleLarge),
      const SizedBox(height: 6),
      Text(
        'Codes start with QA1 and hold the whole quiz, so this works offline.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _code,
        minLines: 3,
        maxLines: 4,
        autocorrect: false,
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          hintText: 'QA1.',
          errorText: _error,
          suffixIcon: IconButton(
            tooltip: 'Paste',
            onPressed: _paste,
            icon: const Icon(Icons.content_paste_rounded),
          ),
        ),
      ),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: _code.text.trim().isEmpty ? null : _add,
        child: const Text('Add quiz'),
      ),
    ],
  );
}
