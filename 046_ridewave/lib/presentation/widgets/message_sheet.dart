import 'package:ridewave/core/core.dart';

import '../../domain/support.dart';
import '../cubits/trip_cubit.dart';

/// Chat with the assigned driver.
class MessageSheet extends StatefulWidget {
  const MessageSheet({super.key});

  @override
  State<MessageSheet> createState() => _MessageSheetState();
}

class _MessageSheetState extends State<MessageSheet> {
  static const _quick = [
    "I'm outside",
    'Two minutes, please',
    'I have luggage',
    'Please call when here',
  ];

  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(String text) {
    final trip = context.read<TripCubit>();
    if (text.trim().isEmpty) return;
    if (trip.state.driver == null) return context.pop<void>();
    trip.message(text.trim());
    _text.clear();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TripCubit, TripState>(
    builder: (context, trip) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Message ${trip.driver?.firstName ?? 'driver'}',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.md),
        if (trip.messages.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'Your driver sees messages when it is safe to look.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        for (final m in trip.messages) MessageBubble(message: m),
        const SizedBox(height: Gap.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final text in _quick)
                ActionChip(label: Text(text), onPressed: () => _send(text)),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        MessageField(controller: _text, onSend: _send),
      ],
    ),
  );
}

class MessageField extends StatelessWidget {
  const MessageField({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textCapitalization: TextCapitalization.sentences,
    textInputAction: TextInputAction.send,
    onSubmitted: onSend,
    decoration: InputDecoration(
      hintText: 'Write a message',
      suffixIcon: IconButton(
        tooltip: 'Send',
        onPressed: () => onSend(controller.text),
        icon: const Icon(Icons.arrow_upward_rounded),
      ),
    ),
  );
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final TicketMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromRider;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine
              ? context.colors.primary
              : context.colors.surfaceContainerLowest,
          border: mine
              ? null
              : Border.all(color: context.colors.outlineVariant),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.text,
          style: context.text.bodyMedium?.copyWith(
            color: mine ? context.colors.onPrimary : null,
          ),
        ),
      ),
    );
  }
}
