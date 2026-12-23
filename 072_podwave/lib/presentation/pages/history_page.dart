import 'package:podwave/core/core.dart';

import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';

enum _Tab { history, unfinished, starred }

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  _Tab _tab = _Tab.history;

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    final episodes = switch (_tab) {
      _Tab.history => library.history,
      _Tab.unfinished => library.inProgress,
      _Tab.starred => library.starred,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ChoiceChips<_Tab>(
            values: _Tab.values,
            selected: _tab,
            labelOf: (t) => switch (t) {
              _Tab.history => 'Everything',
              _Tab.unfinished => 'Unfinished',
              _Tab.starred => 'Starred',
            },
            onSelected: (t) => setState(() => _tab = t),
          ),
          if (episodes.isEmpty)
            EmptyState(
              icon: Icons.history_rounded,
              title: switch (_tab) {
                _Tab.history => 'Nothing played yet',
                _Tab.unfinished => 'No loose ends',
                _Tab.starred => 'No stars yet',
              },
            ),
          for (final (i, episode) in episodes.indexed) ...[
            if (_label(library.stateOf(episode.id).lastPlayedAt) case final day
                when i == 0 ||
                    day !=
                        _label(
                          library.stateOf(episodes[i - 1].id).lastPlayedAt,
                        ))
              SectionHeader(day),
            EpisodeTile(episode),
          ],
        ],
      ),
    );
  }

  static String _label(DateTime? at) {
    if (at == null) return 'Not played yet';
    final now = DateTime.now();
    if (at.isSameDay(now)) return 'Today';
    if (at.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(at);
  }
}
