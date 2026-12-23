import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';

/// Countdown and notes of the topic under discussion.
class TopicClock extends StatefulWidget {
  const TopicClock({
    super.key,
    required this.topic,
    required this.seconds,
    required this.onNotes,
    required this.onNext,
  });

  final AgendaItem topic;
  final int seconds;
  final ValueChanged<String> onNotes;
  final VoidCallback onNext;

  @override
  State<TopicClock> createState() => _TopicClockState();
}

class _TopicClockState extends State<TopicClock> {
  late final _notes = TextEditingController(text: widget.topic.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final left = topic.minutes * 60 - widget.seconds;
    final over = left < 0;
    final color = over
        ? context.alert
        : left < 60
        ? const Color(0xFFD97706)
        : context.colors.primary;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProgressRing(
                value: widget.seconds / (topic.minutes * 60),
                size: 104,
                thickness: 9,
                color: color,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Fmt.clock(Duration(seconds: left.abs())),
                      style: context.text.titleLarge?.copyWith(
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(over ? 'over' : 'left', style: context.text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(topic.text, style: context.text.titleLarge),
                    if (topic.ownerId.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Led by ${context.shortName(topic.ownerId)}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            key: const ValueKey('topic_notes'),
            controller: _notes,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            onChanged: widget.onNotes,
            decoration: const InputDecoration(hintText: 'Notes on this topic'),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: widget.onNext,
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('Done, next topic'),
          ),
        ],
      ),
    );
  }
}
