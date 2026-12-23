import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../../domain/course.dart';
import '../learn_context.dart';
import '../widgets/thread_tile.dart';
import 'ask_page.dart';

/// Questions and answers of one course.
class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key, required this.course});

  final Course course;

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  ThreadSort _sort = ThreadSort.recent;

  @override
  Widget build(BuildContext context) {
    final all = context.watchAll<Thread>().where(
      (t) => t.courseId == widget.course.id,
    );
    final threads = sortThreads(all, _sort);
    return Scaffold(
      appBar: AppBar(title: const Text('Questions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push<void>(AskPage(course: widget.course)),
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Ask'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          Text(
            widget.course.title,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ChoiceChips<ThreadSort>(
            values: ThreadSort.values,
            selected: _sort,
            labelOf: (s) => s.label,
            onSelected: (s) => setState(() => _sort = s),
          ),
          const SizedBox(height: 14),
          if (threads.isEmpty)
            EmptyState(
              icon: Icons.forum_outlined,
              title: all.isEmpty ? 'No questions yet' : 'Everything is solved',
              message: all.isEmpty
                  ? 'Ask the first one. Teachers read along.'
                  : null,
            ),
          for (final thread in threads) ThreadTile(thread: thread),
        ],
      ),
    );
  }
}
