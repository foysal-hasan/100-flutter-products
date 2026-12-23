import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'discover_page.dart';

class TopicPage extends StatelessWidget {
  const TopicPage({super.key, required this.topic});

  final String topic;

  @override
  Widget build(BuildContext context) {
    final shows = context.all<Show>().where((s) => s.topic == topic).toList();
    final ids = {for (final s in shows) s.id};
    final episodes = EpisodeSort.newest.apply(
      context.all<Episode>().where((e) => ids.contains(e.showId)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(topic)),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final show in shows) ShowRow(show),
          const SectionHeader('Latest episodes'),
          for (final episode in episodes) EpisodeTile(episode),
        ],
      ),
    );
  }
}
