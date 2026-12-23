import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../dojo_context.dart';
import '../widgets/challenge_tile.dart';

enum _Status {
  all('All'),
  open('Open'),
  started('In progress'),
  solved('Solved');

  const _Status(this.label);
  final String label;
}

class ChallengesPage extends StatefulWidget {
  const ChallengesPage({super.key, this.topic});

  /// Shows only this topic at first.
  final String? topic;

  @override
  State<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends State<ChallengesPage> {
  final _query = TextEditingController();
  _Status _status = _Status.all;
  late String? _topic = widget.topic;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _status = _Status.all;
    _topic = null;
  });

  bool _matches(Attempt? a) => switch (_status) {
    _Status.all => true,
    _Status.open => a == null,
    _Status.started => a != null && !a.isSolved,
    _Status.solved => a?.isSolved ?? false,
  };

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final query = _query.text.trim().toLowerCase();
    final shown = dojo.challenges
        .where(
          (c) =>
              _matches(dojo.attempts[c.id]) &&
              (_topic == null || c.topic == _topic) &&
              '${c.title} ${c.topic} ${c.description}'.toLowerCase().contains(
                query,
              ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenges'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              '${dojo.solvedCount}/${dojo.challenges.length} solved',
              style: context.text.labelLarge?.copyWith(color: context.pass),
            ),
          ),
        ],
      ),
      body: CollectionView<Challenge>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            SearchField(
              controller: _query,
              hint: 'Title, topic or task',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ChoiceChips<_Status>(
              values: _Status.values,
              selected: _status,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _status = s),
            ),
            const SizedBox(height: 8),
            ChoiceChips<String?>(
              values: [
                null,
                ...{for (final c in dojo.challenges) c.topic},
              ],
              selected: _topic,
              labelOf: (t) => t ?? 'All topics',
              onSelected: (t) => setState(() => _topic = t),
            ),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No challenges here',
                message: 'Nothing matches these filters.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final d in Difficulty.values)
              if (shown.any((c) => c.difficulty == d)) ...[
                SectionHeader(
                  d.label,
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                ),
                for (final c in shown.where((c) => c.difficulty == d))
                  ChallengeTile(challenge: c, attempt: dojo.attempts[c.id]),
              ],
          ],
        ),
      ),
    );
  }
}
