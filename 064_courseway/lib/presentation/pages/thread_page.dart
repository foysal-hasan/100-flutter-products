import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../learn_context.dart';
import '../widgets/reply_card.dart';
import 'lesson_page.dart';

/// A question with its answers and a reply field.
class ThreadPage extends StatefulWidget {
  const ThreadPage({super.key, required this.threadId});

  final String threadId;

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  final _reply = TextEditingController();

  CollectionCubit<Thread> get _threads =>
      context.read<CollectionCubit<Thread>>();

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _send(Thread thread) {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    _threads.update(
      thread.addReply(
        Reply(
          id: newId(),
          author: context.userName,
          text: text,
          at: DateTime.now(),
        ),
      ),
    );
    setState(_reply.clear);
    FocusScope.of(context).unfocus();
  }

  void _deleteThread(Thread thread) {
    final threads = _threads..remove(thread.id);
    showUndo(context, 'Question deleted', () => threads.add(thread));
    context.pop<void>();
  }

  void _deleteReply(Thread thread, Reply reply) {
    final threads = _threads..update(thread.removeReply(reply.id));
    showUndo(context, 'Answer deleted', () => threads.update(thread));
  }

  @override
  Widget build(BuildContext context) {
    final thread = context.watch<CollectionCubit<Thread>>().byId(
      widget.threadId,
    );
    if (thread == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.forum_outlined,
          title: 'This question was deleted',
        ),
      );
    }
    final me = context.userName;
    final isMine = thread.author == me;
    final course = context.course(thread.courseId);
    final lesson = course?.lesson(thread.lessonId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Question'),
        actions: [
          if (isMine)
            IconButton(
              tooltip: 'Delete question',
              onPressed: () => _deleteThread(thread),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(thread.title, style: context.text.headlineSmall),
          const SizedBox(height: 10),
          Row(
            spacing: 10,
            children: [
              Avatar(thread.author, size: 32),
              Expanded(
                child: Text(
                  '${thread.author}, ${Fmt.ago(thread.at)}',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            thread.body,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: Icon(
                  thread.hasVoted
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_alt_outlined,
                  size: 18,
                  color: context.colors.primary,
                ),
                label: Text('Useful ${thread.votes}'),
                onPressed: () => _threads.update(thread.toggleVote()),
              ),
              if (lesson != null)
                ActionChip(
                  avatar: const Icon(Icons.article_outlined, size: 18),
                  label: Text(lesson.title),
                  onPressed: () => context.push<void>(
                    LessonPage(courseId: course!.id, lessonId: lesson.id),
                  ),
                ),
            ],
          ),
          SectionHeader(
            thread.replies.isEmpty
                ? 'No answers yet'
                : '${thread.replies.length} '
                      '${thread.replies.length == 1 ? 'answer' : 'answers'}',
          ),
          for (final reply in thread.replies)
            ReplyCard(
              reply: reply,
              isSolution: thread.solvedBy == reply.id,
              onSolve: isMine
                  ? () => _threads.update(
                      thread.markSolved(
                        thread.solvedBy == reply.id ? null : reply.id,
                      ),
                    )
                  : null,
              onDelete: reply.author == me
                  ? () => _deleteReply(thread, reply)
                  : null,
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 10, 12, 16),
          child: Row(
            spacing: 6,
            children: [
              Expanded(
                child: TextField(
                  controller: _reply,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(hintText: 'Your answer'),
                ),
              ),
              IconButton.filled(
                tooltip: 'Send answer',
                onPressed: _reply.text.trim().isEmpty
                    ? null
                    : () => _send(thread),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
