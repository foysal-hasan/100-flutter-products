import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../pages/member_page.dart';
import '../safety/report_page.dart';
import '../safety/safety_cubit.dart';
import 'lookups.dart';

/// Host announcements and questions, with an input at the end.
class EventTalk extends StatefulWidget {
  const EventTalk(this.event, {super.key});

  final Meetup event;

  @override
  State<EventTalk> createState() => _EventTalkState();
}

class _EventTalkState extends State<EventTalk> {
  final _input = TextEditingController();
  bool _isAnnouncement = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    context.read<EventsCubit>().post(
      widget.event.id,
      _input.text,
      isAnnouncement: _isAnnouncement,
    );
    _input.clear();
    setState(() => _isAnnouncement = false);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final safety = context.watch<SafetyCubit>();
    final posts =
        event.posts.where((p) => !safety.isBlocked(p.authorId)).toList()
          ..sort((a, b) {
            if (a.isAnnouncement != b.isAnnouncement) {
              return a.isAnnouncement ? -1 : 1;
            }
            return a.at.compareTo(b.at);
          });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Questions and updates'),
        if (posts.isEmpty)
          Text(
            'Nothing here yet. Ask the host anything.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        for (final post in posts) _PostTile(event: event, post: post),
        if (!event.isCancelled) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _input,
            maxLength: 300,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: _isAnnouncement
                  ? 'Tell everyone who is coming'
                  : event.isHosting
                  ? 'Write a reply'
                  : 'Ask a question',
              counterText: '',
              suffixIcon: IconButton(
                tooltip: 'Send',
                onPressed: _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ),
          ),
          if (event.isHosting)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send as announcement'),
              value: _isAnnouncement,
              onChanged: (on) => setState(() => _isAnnouncement = on),
            ),
        ],
      ],
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.event, required this.post});

  final Meetup event;
  final EventPost post;

  @override
  Widget build(BuildContext context) {
    final isMine = post.authorId == me;
    final name = context.nameOf(post.authorId);
    final canDelete = isMine || event.isHosting;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: EdgeInsets.all(post.isAnnouncement ? 14 : 0),
      decoration: post.isAnnouncement
          ? BoxDecoration(
              color: context.colors.tertiary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: GestureDetector(
              onTap: isMine
                  ? null
                  : () => context.push<void>(MemberPage(id: post.authorId)),
              child: Avatar(name, size: 34),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: isMine ? 'You' : name,
                      style: context.text.titleSmall,
                      children: [
                        TextSpan(
                          text:
                              '  ${post.authorId == event.hostId ? 'Host  ·  ' : ''}'
                              '${Fmt.ago(post.at)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(post.text, style: context.text.bodyMedium),
                ],
              ),
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Message options',
            iconSize: 19,
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (canDelete)
                PopupMenuItem(
                  value: () =>
                      context.read<EventsCubit>().deletePost(event.id, post.id),
                  child: const Text('Delete'),
                ),
              if (!isMine)
                PopupMenuItem(
                  value: () => context.push<void>(
                    ReportPage(
                      targetId: post.id,
                      targetName: 'Message by $name',
                      quote: post.text,
                      blockId: post.authorId,
                      blockName: name,
                    ),
                  ),
                  child: const Text('Report'),
                ),
            ],
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
    );
  }
}
