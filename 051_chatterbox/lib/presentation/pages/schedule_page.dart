import 'package:chatterbox/core/core.dart';

import '../../domain/scheduled_message.dart';
import '../cubits/messenger_cubit.dart';
import '../cubits/scheduler_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';

String _when(DateTime at) => Fmt.pattern('EEE d MMM, HH:mm', at);

/// Messages waiting to be sent.
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  void _delete(BuildContext context, ScheduledMessage item) {
    final cubit = context.read<SchedulerCubit>();
    cubit.remove(item.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Scheduled message deleted',
      () => cubit.add(item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SchedulerCubit>();
    final chats = context.watch<MessengerCubit>();
    final items = cubit.upcoming;
    return Scaffold(
      appBar: AppBar(title: const Text('Scheduled')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.schedule_send_outlined,
              title: 'Nothing scheduled',
              message: 'In a chat, tap the plus button and choose Schedule.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final item = items[i];
                final chat = chats.byId(item.chatId);
                return AppCard(
                  onTap: () => context.push<void>(
                    ScheduleFormPage(
                      chatId: item.chatId,
                      text: item.text,
                      existing: item,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          if (chat != null) ChatAvatar(chat, size: 34),
                          Expanded(
                            child: Text(
                              chat == null
                                  ? 'Deleted chat'
                                  : context.titleOf(chat),
                              style: context.text.titleSmall,
                            ),
                          ),
                          Pill(
                            _when(item.sendAt),
                            icon: Icons.schedule_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(item.text, style: context.text.bodyLarge),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _delete(context, item),
                            child: const Text('Delete'),
                          ),
                          TextButton(
                            onPressed: chat != null && chats.canWrite(chat)
                                ? () => cubit.sendNow(item)
                                : null,
                            child: const Text('Send now'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// Schedules [text] for [chatId], or changes [existing]. Pops with true when
/// saved.
class ScheduleFormPage extends StatefulWidget {
  const ScheduleFormPage({
    super.key,
    required this.chatId,
    this.text = '',
    this.existing,
  });

  final String chatId;
  final String text;
  final ScheduledMessage? existing;

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  late final _text = TextEditingController(text: widget.text);
  late var _sendAt =
      widget.existing?.sendAt ?? schedulePresets(DateTime.now()).first.$2;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _sendAt.isBefore(now) ? now : _sendAt,
      firstDate: now.dateOnly,
      lastDate: now.add(ScheduledMessage.maximumLead),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_sendAt),
    );
    if (time == null) return;
    setState(() {
      _sendAt = DateTime(day.year, day.month, day.day, time.hour, time.minute);
      _error = null;
    });
  }

  void _save() {
    final error = _text.text.trim().isEmpty
        ? 'Write a message first'
        : validateSchedule(_sendAt, DateTime.now());
    setState(() => _error = error);
    if (error != null) return;
    final cubit = context.read<SchedulerCubit>();
    final item = ScheduledMessage(
      id: widget.existing?.id ?? newId(),
      chatId: widget.chatId,
      text: _text.text.trim(),
      sendAt: _sendAt,
    );
    widget.existing == null ? cubit.add(item) : cubit.update(item);
    context
      ..pop(true)
      ..toast('Sends ${_when(_sendAt)}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.existing == null ? 'Schedule message' : 'Edit schedule',
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Schedule')),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: 8,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Message',
            alignLabelWithHint: true,
          ),
        ),
        const SectionHeader(
          'When',
          padding: EdgeInsets.only(top: 12, bottom: 12),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, at) in schedulePresets(DateTime.now()))
              ActionChip(
                label: Text(label),
                onPressed: () => setState(() {
                  _sendAt = at;
                  _error = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          onTap: _pick,
          child: Row(
            spacing: 14,
            children: [
              Icon(Icons.event_rounded, color: context.colors.primary),
              Expanded(
                child: Text(_when(_sendAt), style: context.text.titleMedium),
              ),
              Text(
                'Change',
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _error ??
              'If the app is closed, it is sent the next time you open it.',
          style: context.text.bodySmall?.copyWith(
            color: _error == null
                ? context.colors.onSurfaceVariant
                : context.colors.error,
          ),
        ),
      ],
    ),
  );
}
