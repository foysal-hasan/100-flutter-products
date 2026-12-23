import 'package:lingoleap/core/core.dart';

import '../../domain/session.dart';
import '../../domain/story.dart';
import '../cubits/study_recorder.dart';
import '../widgets/chunky.dart';
import 'summary_page.dart';

/// Reads a dialogue line by line, then asks about it.
class StoryPage extends StatefulWidget {
  const StoryPage({super.key, required this.story});

  final Story story;

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  final _scroll = ScrollController();
  final _startedAt = DateTime.now();
  final Set<int> _translated = {};
  final Map<int, int> _answers = {};
  int _shown = 1;

  Story get _story => widget.story;
  bool get _isRead => _shown == _story.lines.length;
  bool get _isDone => _answers.length == _story.questions.length;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  });

  void _finish() {
    final correct = [
      for (final (i, q) in _story.questions.indexed)
        if (_answers[i] == q.answer) i,
    ].length;
    final outcome = StudyRecorder.of(context).finishStory(
      plan: SessionPlan(
        kind: SessionKind.story,
        refId: _story.id,
        title: _story.title,
        exercises: const [],
      ),
      correct: correct,
      total: _story.questions.length,
      startedAt: _startedAt,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => SummaryPage(outcome: outcome)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_story.title),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(6),
        child: LinearProgressIndicator(
          value: _shown / _story.lines.length,
          minHeight: 6,
          backgroundColor: context.colors.outlineVariant,
        ),
      ),
    ),
    body: ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          'Tap a line to see its translation.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < _shown; i++)
          _LineView(
            line: _story.lines[i],
            showTranslation: _translated.contains(i),
            onTap: () => setState(
              () => _translated.contains(i)
                  ? _translated.remove(i)
                  : _translated.add(i),
            ),
          ),
        if (_isRead)
          for (final (i, question) in _story.questions.indexed)
            _QuestionView(
              question: question,
              picked: _answers[i],
              onPick: (option) => setState(() => _answers[i] = option),
            ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: FilledButton(
        onPressed: !_isRead
            ? () {
                setState(() => _shown++);
                _scrollDown();
              }
            : _isDone
            ? _finish
            : null,
        child: Text(
          !_isRead
              ? 'Next line'
              : _isDone
              ? 'Finish story'
              : 'Answer the questions',
        ),
      ),
    ),
  );
}

class _LineView extends StatelessWidget {
  const _LineView({
    required this.line,
    required this.showTranslation,
    required this.onTap,
  });

  final StoryLine line;
  final bool showTranslation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNarration = line.speaker.isEmpty;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isNarration)
          Text(
            line.speaker,
            style: context.text.labelMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        Text(
          line.spanish,
          style: context.text.titleMedium?.copyWith(
            fontStyle: isNarration ? FontStyle.italic : null,
            height: 1.35,
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.topLeft,
          child: showTranslation
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    line.english,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: isNarration
          ? InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(6), child: text),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Avatar(line.speaker, size: 40),
                Expanded(
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    onTap: onTap,
                    child: text,
                  ),
                ),
              ],
            ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.picked,
    required this.onPick,
  });

  final StoryQuestion question;
  final int? picked;
  final ValueChanged<int> onPick;

  OptionTone _tone(int index) => picked == null
      ? OptionTone.idle
      : index == question.answer
      ? OptionTone.right
      : index == picked
      ? OptionTone.wrong
      : OptionTone.faded;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      SectionHeader(
        question.prompt,
        padding: const EdgeInsets.only(top: Gap.lg),
      ),
      for (final (i, option) in question.options.indexed)
        OptionTile(
          label: option,
          tone: _tone(i),
          onTap: picked == null ? () => onPick(i) : null,
        ),
    ],
  );
}
