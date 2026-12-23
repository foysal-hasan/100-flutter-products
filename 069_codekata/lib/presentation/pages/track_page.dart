import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';
import 'quiz_page.dart';

/// All questions of a language with what is known about each.
class TrackPage extends StatefulWidget {
  const TrackPage({super.key, required this.track});

  final String track;

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  String? _topic;

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final all = dojo.inTrack(widget.track);
    final shown = all
        .where((k) => _topic == null || k.topic == _topic)
        .toList();
    final tone = context.trackColor(widget.track);
    return Scaffold(
      appBar: AppBar(title: Text(widget.track)),
      bottomNavigationBar: shown.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                onPressed: () => context.push<void>(
                  QuizPage(
                    title: _topic ?? widget.track,
                    katas: dojo.round(shown),
                  ),
                ),
                child: Text(
                  'Practise ${shown.length < 5 ? shown.length : 5} questions',
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<String?>(
            values: [
              null,
              ...{for (final k in all) k.topic},
            ],
            selected: _topic,
            labelOf: (t) => t ?? 'All topics',
            onSelected: (t) => setState(() => _topic = t),
          ),
          const SizedBox(height: 14),
          for (final k in shown)
            _QuestionTile(kata: k, recall: dojo.recalls[k.id], tone: tone),
        ],
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({
    required this.kata,
    required this.recall,
    required this.tone,
  });

  final Kata kata;
  final Recall? recall;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final r = recall;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () =>
            context.push<void>(QuizPage(title: kata.topic, katas: [kata])),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    kata.topic,
                    style: context.text.labelLarge?.copyWith(color: tone),
                  ),
                ),
                if (r?.isStarred ?? false)
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Color(0xFFF5A524),
                  ),
                const SizedBox(width: 8),
                for (var i = 1; i < Recall.waits.length; i++)
                  Container(
                    width: 6,
                    height: 12,
                    margin: const EdgeInsets.only(left: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: (r?.box ?? 0) >= i
                          ? tone
                          : context.colors.onSurface.withValues(alpha: 0.14),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              kata.code.split('\n').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CodeTheme.style(
                13,
              ).copyWith(color: context.colors.onSurface),
            ),
            const SizedBox(height: 6),
            Text(
              r == null || r.seen == 0
                  ? 'New'
                  : '${r.correct} of ${r.seen} right${r.note.isEmpty ? '' : ', with note'}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
