import 'package:tuneloft/core/core.dart';

import '../../domain/listening.dart';
import '../music_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/track_widgets.dart';

/// Every counted play, grouped by day.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  Future<void> _clear(BuildContext context) async {
    final cubit = context.store<Play>();
    final confirmed = await context.confirm(
      title: 'Clear listening history?',
      message: 'Your mixes and replay start again from zero.',
      action: 'Clear',
    );
    if (!confirmed) return;
    for (final play in [...cubit.items]) {
      await cubit.remove(play.id);
    }
  }

  static String _label(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(day);
  }

  @override
  Widget build(BuildContext context) {
    final replay = context.replay();
    final plays = replay.plays.take(100).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Clear history',
            onPressed: plays.isEmpty ? null : () => _clear(context),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: plays.isEmpty
          ? const EmptyState(
              icon: Icons.history_rounded,
              title: 'Nothing played yet',
              message: 'A song counts after 30 seconds.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: plays.length,
              itemBuilder: (context, i) {
                final play = plays[i];
                final track = replay.trackOf(play);
                final startsDay = i == 0 || !plays[i - 1].at.isSameDay(play.at);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (startsDay) SectionHeader(_label(play.at)),
                    TrackTile(
                      tracks: [track],
                      index: 0,
                      source: 'History',
                      subtitle: '${track.artist} · ${Fmt.time(play.at)}',
                    ),
                  ],
                );
              },
            ),
    );
  }
}
