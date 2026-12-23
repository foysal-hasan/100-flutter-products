import 'package:clinicly/core/core.dart';

import '../../domain/record.dart';
import '../widgets/care_context.dart';
import '../widgets/portrait.dart';
import 'doctor_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.doctorId});

  final String doctorId;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<CollectionCubit<CareMessage>>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final message
          in cubit.items
              .where((m) => m.doctorId == widget.doctorId && !m.isRead)
              .toList()) {
        await cubit.update(message.read());
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    await context.read<CollectionCubit<CareMessage>>().add(
      CareMessage(
        id: newId(),
        doctorId: widget.doctorId,
        text: text,
        at: DateTime.now(),
        isMine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(widget.doctorId);
    if (doctor == null) return const Scaffold();
    final messages =
        context.messages.where((m) => m.doctorId == doctor.id).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => context.push<void>(DoctorPage(doctorId: doctor.id)),
          child: Row(
            children: [
              Portrait(doctor: doctor, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(doctor.name, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? const EmptyState(
                      icon: Icons.forum_outlined,
                      title: 'Ask your doctor',
                      message: 'The practice answers within two working days.',
                    )
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: messages.length,
                      itemBuilder: (_, i) => _Bubble(
                        message: messages[i],
                        showDay:
                            i == messages.length - 1 ||
                            !messages[i].at.isSameDay(messages[i + 1].at),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Text(
                'Not for emergencies. Answers take up to two working days.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Write a message',
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _send,
                    icon: const Icon(Icons.arrow_upward_rounded),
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.showDay});

  final CareMessage message;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final color = isMine ? context.colors.onPrimary : context.colors.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDay)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              Fmt.weekday(message.at),
              textAlign: TextAlign.center,
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.74,
            ),
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: BoxDecoration(
              color: isMine
                  ? context.colors.primary
                  : context.colors.surfaceContainerLow,
              border: isMine
                  ? null
                  : Border.all(color: context.colors.outlineVariant),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMine ? 18 : 4),
                bottomRight: Radius.circular(isMine ? 4 : 18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message.text,
                  style: context.text.bodyLarge?.copyWith(color: color),
                ),
                Text(
                  Fmt.time(message.at),
                  style: context.text.labelSmall?.copyWith(
                    color: color.withValues(alpha: 0.75),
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
