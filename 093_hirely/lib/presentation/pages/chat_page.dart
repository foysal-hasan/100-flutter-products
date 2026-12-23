import 'package:hirely/core/core.dart';

import '../../domain/conversation.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import 'job_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const _quick = [
    'Thank you, that works for me.',
    'Could we find another time?',
    'I will get back to you tomorrow.',
  ];

  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final conversation = context.read<CollectionCubit<Conversation>>().byId(
        widget.conversationId,
      );
      if (conversation != null) CareerDesk.of(context).markRead(conversation);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(Conversation conversation, String text) {
    if (text.trim().isEmpty) return;
    CareerDesk.of(context).send(conversation, text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final conversation = context.watch<CollectionCubit<Conversation>>().byId(
      widget.conversationId,
    );
    if (conversation == null) return Scaffold(appBar: AppBar());
    final job = context.job(conversation.jobId);
    final messages = conversation.messages.reversed.toList();
    final waiting = !(conversation.last?.mine ?? true);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          spacing: 12,
          children: [
            Avatar(conversation.person, size: 38),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.person,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (job != null)
            ColoredBox(
              color: context.colors.primary.withValues(alpha: 0.08),
              child: InfoTile(
                title: job.title,
                subtitle: 'About this job',
                leading: const Icon(Icons.work_outline_rounded),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(JobPage(jobId: job.id)),
              ),
            ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(20),
              itemCount: messages.length,
              itemBuilder: (context, i) => _Bubble(
                messages[i],
                showDay:
                    i == messages.length - 1 ||
                    !messages[i + 1].at.isSameDay(messages[i].at),
              ),
            ),
          ),
          if (waiting)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _quick.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(_quick[i]),
                  onPressed: () => _send(conversation, _quick[i]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          BottomBar(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Write a message',
                suffixIcon: IconButton(
                  tooltip: 'Send',
                  onPressed: () => _send(conversation, _text.text),
                  icon: Icon(Icons.send_rounded, color: context.colors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message, {required this.showDay});

  final ChatMessage message;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;
    final color = mine
        ? context.colors.primary
        : context.colors.surfaceContainerLow;
    final onColor = mine ? context.colors.onPrimary : context.colors.onSurface;
    return Column(
      children: [
        if (showDay)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Muted(Fmt.weekday(message.at)),
          ),
        Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.76,
            ),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: BoxDecoration(
              color: color,
              border: mine
                  ? null
                  : Border.all(color: context.colors.outlineVariant),
              borderRadius: BorderRadius.circular(18).copyWith(
                bottomRight: mine ? const Radius.circular(4) : null,
                bottomLeft: mine ? null : const Radius.circular(4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message.text,
                  style: context.text.bodyMedium?.copyWith(color: onColor),
                ),
                const SizedBox(height: 2),
                Text(
                  Fmt.time(message.at),
                  style: context.text.labelSmall?.copyWith(
                    color: onColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
