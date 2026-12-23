import 'package:codekata/core/core.dart';

import '../../domain/dojo.dart';
import '../../domain/kata.dart';
import '../dojo_context.dart';
import 'quiz_page.dart';
import 'sprint_page.dart';
import 'track_page.dart';

class QuizzesPage extends StatelessWidget {
  const QuizzesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final starred = dojo.katas
        .where((k) => dojo.recalls[k.id]?.isStarred ?? false)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Quizzes')),
      body: CollectionView<Kata>(
        empty: const EmptyState(
          icon: Icons.quiz_outlined,
          title: 'No questions',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Text(
              'Read real code and predict what it does.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final t in dojo.tracks) _TrackCard(track: t, dojo: dojo),
            if (starred.isNotEmpty)
              AppCard(
                onTap: () => context.push<void>(
                  QuizPage(title: 'Starred', katas: starred),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFF5A524)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        '${starred.length} starred',
                        style: context.text.titleMedium,
                      ),
                    ),
                    const Icon(Icons.play_arrow_rounded),
                  ],
                ),
              ),
            const SectionHeader('Sprint results'),
            if (dojo.sprints.isEmpty)
              const Text('Run a sprint from the start page or a track.'),
            if (dojo.sprints.isNotEmpty)
              Card(
                child: Column(
                  children: [
                    for (final s in dojo.sprints.take(6))
                      ListTile(
                        title: Text(s.track),
                        subtitle: Text('${s.total} answered, ${Fmt.ago(s.at)}'),
                        trailing: Text(
                          '${s.correct}',
                          style: context.text.headlineSmall?.copyWith(
                            color: context.pass,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({required this.track, required this.dojo});

  final String track;
  final Dojo dojo;

  @override
  Widget build(BuildContext context) {
    final tone = context.trackColor(track);
    final katas = dojo.inTrack(track);
    final known = dojo.knownIn(track);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push<void>(TrackPage(track: track)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    track,
                    style: context.text.headlineSmall?.copyWith(color: tone),
                  ),
                ),
                IconButton(
                  tooltip: '$track sprint',
                  onPressed: () => context.push<void>(
                    SprintPage(katas: katas, track: track),
                  ),
                  icon: const Icon(Icons.bolt_rounded),
                ),
              ],
            ),
            Text(
              {for (final k in katas) k.topic}.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: katas.isEmpty ? 0 : known / katas.length,
              color: tone,
              backgroundColor: tone.withValues(alpha: 0.16),
              minHeight: 6,
            ),
            const SizedBox(height: 6),
            Text(
              '$known of ${katas.length} known',
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
