import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../../domain/moderation.dart';
import '../../domain/people.dart';
import '../forum_actions.dart';
import '../pages/compose_page.dart';
import 'report_sheet.dart';

enum _ThreadAction { edit, delete, pin, lock, report, mute, block }

/// Author, moderator and reader actions for one thread.
class ThreadMenu extends StatelessWidget {
  const ThreadMenu({super.key, required this.thread, required this.forum});

  final ForumThread thread;
  final ForumView forum;

  Future<void> _run(BuildContext context, _ThreadAction action) async {
    final author = forum.member(thread.authorId);
    switch (action) {
      case _ThreadAction.edit:
        await context.push<void>(ComposePage(editing: thread));
      case _ThreadAction.delete:
        final confirmed = await context.confirm(
          title: 'Delete this thread?',
          message: 'Its replies are no longer reachable.',
          action: 'Delete',
        );
        if (!confirmed || !context.mounted) return;
        context
          ..deleteThread(thread)
          ..pop<void>();
      case _ThreadAction.pin:
        context.togglePinned(thread);
      case _ThreadAction.lock:
        context.toggleLocked(thread);
      case _ThreadAction.report:
        await showReportSheet(
          context,
          target: ReportTarget.thread,
          targetId: thread.id,
          communityId: thread.communityId,
        );
      case _ThreadAction.mute:
        context.setBond(
          author!,
          BondKind.mute,
          on: !forum.isMuted(thread.authorId),
        );
      case _ThreadAction.block:
        await context.confirmBlock(author!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMine = thread.authorId == forum.meId;
    final author = forum.member(thread.authorId);
    PopupMenuItem<_ThreadAction> item(_ThreadAction value, String label) =>
        PopupMenuItem(value: value, child: Text(label));
    return PopupMenuButton<_ThreadAction>(
      tooltip: 'Thread options',
      onSelected: (action) => _run(context, action),
      itemBuilder: (_) => [
        if (isMine) ...[
          item(_ThreadAction.edit, 'Edit thread'),
          item(_ThreadAction.delete, 'Delete thread'),
        ],
        if (forum.moderates(thread.communityId)) ...[
          item(_ThreadAction.pin, thread.pinned ? 'Unpin' : 'Pin to top'),
          item(_ThreadAction.lock, thread.locked ? 'Unlock' : 'Lock replies'),
        ],
        if (!isMine) item(_ThreadAction.report, 'Report thread'),
        if (author != null) ...[
          item(
            _ThreadAction.mute,
            '${forum.isMuted(author.id) ? 'Unmute' : 'Mute'} ${author.name}',
          ),
          if (!forum.isBlocked(author.id))
            item(_ThreadAction.block, 'Block ${author.name}'),
        ],
      ],
    );
  }
}
