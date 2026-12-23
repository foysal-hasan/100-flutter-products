import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/session.dart';
import '../../domain/story.dart';
import '../start_session.dart';
import '../widgets/mistake_list.dart';
import '../widgets/palette.dart';
import '../widgets/session_tile.dart';
import 'story_page.dart';

/// One past session with its mistakes and a way to do it again.
class SessionDetailPage extends StatelessWidget {
  const SessionDetailPage({super.key, required this.recordId});

  final String recordId;

  VoidCallback? _again(BuildContext context, SessionRecord record) {
    switch (record.kind) {
      case SessionKind.lesson:
        final lesson = context.read<CollectionCubit<Lesson>>().byId(
          record.refId,
        );
        return lesson == null ? null : () => context.startLesson(lesson);
      case SessionKind.checkpoint:
        final unit = context.read<CollectionCubit<CourseUnit>>().byId(
          record.refId,
        );
        return unit == null ? null : () => context.startCheckpoint(unit);
      case SessionKind.story:
        final story = context.read<CollectionCubit<Story>>().byId(record.refId);
        return story == null
            ? null
            : () => context.push<void>(StoryPage(story: story));
      case SessionKind.practice:
        final ids = {for (final m in record.mistakes) m.wordId}.toList();
        return ids.isEmpty
            ? null
            : () => context.startWordPractice('Mistakes', ids);
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = context.watch<CollectionCubit<SessionRecord>>().byId(
      recordId,
    );
    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.history_rounded,
          title: 'Session not found',
        ),
      );
    }
    final (icon, color) = sessionStyle(record.kind);
    final again = _again(context, record);
    return Scaffold(
      appBar: AppBar(title: Text(record.kind.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            spacing: 14,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.title, style: context.text.titleLarge),
                    Text(
                      '${Fmt.weekday(record.at)} at ${Fmt.time(record.at)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'XP',
                  value: '+${record.xp}',
                  icon: Icons.bolt_rounded,
                  color: context.colors.tertiary,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'First try',
                  value: '${record.correct}/${record.total}',
                  icon: Icons.track_changes_rounded,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Time',
                  value: Fmt.clock(Duration(seconds: record.seconds)),
                  icon: Icons.timer_outlined,
                  color: gemColor,
                ),
              ),
            ],
          ),
          const SectionHeader('Mistakes'),
          if (record.mistakes.isEmpty)
            const AppCard(
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.celebration_rounded),
                  Expanded(child: Text('None. Every answer was right.')),
                ],
              ),
            )
          else
            MistakeList(mistakes: record.mistakes),
        ],
      ),
      bottomNavigationBar: again == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: FilledButton(
                onPressed: again,
                child: Text(
                  record.kind == SessionKind.practice
                      ? 'Practise these mistakes'
                      : 'Do it again',
                ),
              ),
            ),
    );
  }
}
