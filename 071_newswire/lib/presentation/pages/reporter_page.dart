import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/follow.dart';
import '../../domain/reporter.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/follow_button.dart';
import 'topic_page.dart';

class ReporterPage extends StatelessWidget {
  const ReporterPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final reporter = context.watch<CollectionCubit<Reporter>>().byId(name);
    final stories = edition(
      context.all<Article>(),
    ).where((a) => a.author == name).toList();
    final beats = {for (final a in stories) ...a.topics};
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              Avatar(name, size: 72),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.headlineSmall),
                    if (reporter != null)
                      Text(
                        '${reporter.role} · ${reporter.base}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          if (reporter != null)
            Text(reporter.bio, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          FollowButton(kind: FollowKind.reporter, topic: name),
          if (beats.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final beat in beats)
                  ActionChip(
                    label: Text(beat),
                    onPressed: () => context.push<void>(
                      TopicPage(kind: FollowKind.topic, topic: beat),
                    ),
                  ),
              ],
            ),
          ],
          RuledHeader(
            stories.length == 1 ? '1 story' : '${stories.length} stories',
          ),
          for (final story in stories) ArticleRow(story),
        ],
      ),
    );
  }
}
