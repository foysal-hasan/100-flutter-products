import 'dart:async';

import 'package:meetly/core/core.dart';

import '../../domain/live_session.dart';
import '../../domain/meeting.dart';
import '../cubits/live_cubit.dart';
import '../meeting_context.dart';
import '../widgets/capture_bar.dart';
import '../widgets/topic_clock.dart';
import 'minutes_page.dart';

/// Runs the agenda with a clock per topic and quick capture of results.
class LivePage extends StatefulWidget {
  const LivePage({super.key, required this.meetingId});

  final String meetingId;

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  Future<void> _end(Meeting meeting) async {
    final open = meeting.agenda.where((a) => !a.done).length;
    final ok = await context.confirm(
      title: 'End the meeting?',
      message: open == 0
          ? 'The minutes are ready to share.'
          : '${countLabel(open, 'topic')} not finished. Plan the next meeting '
                'to carry them over.',
      action: 'End',
    );
    if (!ok || !mounted) return;
    context.read<LiveCubit>().end(meeting);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MinutesPage(meetingId: meeting.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meeting = context.watchMeeting(widget.meetingId);
    final session = context.watch<LiveCubit>().state;
    if (meeting == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final topic = meeting.agenda
        .where((a) => a.id == session?.topicId)
        .firstOrNull;
    final elapsed = now.difference(meeting.startedAt ?? now);
    final prefs = context.prefs;
    final cost =
        elapsed.inSeconds * meeting.attendees.length * prefs.hourlyCost / 3600;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meeting.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium,
            ),
            Text(
              [
                '${Fmt.clock(elapsed)} of ${minutesLabel(meeting.minutes)}',
                if (prefs.showCost) Fmt.money(cost, decimals: 0),
              ].join(' · '),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _end(meeting),
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            child: const Text('End'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: CaptureBar(meeting: meeting),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (topic == null)
            AppCard(
              child: Column(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 44,
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    meeting.agenda.isEmpty
                        ? 'No agenda, just talking'
                        : 'Every topic is covered',
                    style: context.text.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const Text('End early and give the time back.'),
                ],
              ),
            )
          else
            TopicClock(
              key: ValueKey(topic.id),
              topic: topic,
              seconds: topicSeconds(topic, session, now),
              onNotes: (notes) => context.meetingsCubit.update(
                context.meetingsCubit
                    .byId(meeting.id)!
                    .withTopic(topic.copyWith(notes: notes)),
              ),
              onNext: context.read<LiveCubit>().next,
            ),
          const SectionHeader('Agenda'),
          Card(
            child: Column(
              children: [
                for (final a in meeting.agenda)
                  ListTile(
                    selected: a.id == topic?.id,
                    leading: Icon(
                      a.done
                          ? Icons.check_circle_rounded
                          : a.id == topic?.id
                          ? Icons.graphic_eq_rounded
                          : Icons.circle_outlined,
                    ),
                    title: Text(a.text),
                    trailing: Text(
                      '${Fmt.clock(Duration(seconds: topicSeconds(a, session, now)))}'
                      ' / ${a.minutes} min',
                    ),
                    onTap: a.id == topic?.id
                        ? null
                        : () => context.read<LiveCubit>().next(topicId: a.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
