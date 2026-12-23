import 'package:pollster/core/core.dart';

import '../../domain/discover.dart';
import '../../domain/poll.dart';
import '../poll_scope.dart';
import '../widgets/poll_row.dart';
import 'compose_poll_page.dart';

enum _Shelf {
  asked('Asked'),
  answered('Answered'),
  saved('Saved');

  const _Shelf(this.label);

  final String label;
}

class MyPollsPage extends StatefulWidget {
  const MyPollsPage({super.key});

  @override
  State<MyPollsPage> createState() => _MyPollsPageState();
}

class _MyPollsPageState extends State<MyPollsPage> {
  _Shelf _shelf = _Shelf.asked;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My polls')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'create_poll',
      onPressed: () => context.push<void>(const ComposePollPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New poll'),
    ),
    body: CollectionView<Poll>(
      builder: (context, _) {
        final view = context.watchPolls();
        final now = DateTime.now();
        final polls = sortPolls(
          switch (_shelf) {
            _Shelf.asked => view.myPolls,
            _Shelf.answered => view.polls.where((p) => p.hasVoted),
            _Shelf.saved => view.visiblePolls.where((p) => p.saved),
          },
          _shelf == _Shelf.saved ? PollSort.endingSoon : PollSort.newest,
          now,
        );
        final open = polls.where((p) => p.isOpen(now)).toList();
        final closed = polls.where((p) => !p.isOpen(now)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SegmentedButton<_Shelf>(
              showSelectedIcon: false,
              segments: [
                for (final s in _Shelf.values)
                  ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {_shelf},
              onSelectionChanged: (s) => setState(() => _shelf = s.first),
            ),
            if (polls.isEmpty)
              EmptyState(
                icon: Icons.how_to_vote_rounded,
                title: switch (_shelf) {
                  _Shelf.asked => 'You have not asked anything',
                  _Shelf.answered => 'No votes yet',
                  _Shelf.saved => 'Nothing saved',
                },
                message: switch (_shelf) {
                  _Shelf.asked => 'Two answers and a question are enough.',
                  _Shelf.answered => 'Pick a side in the spotlight.',
                  _Shelf.saved =>
                    'Save a poll to be reminded before it closes.',
                },
                actionLabel: _shelf == _Shelf.asked ? null : 'Go to spotlight',
                onAction: () => AppShell.goTo(context, 0),
              ),
            if (open.isNotEmpty) SectionHeader('Open (${open.length})'),
            for (final p in open) PollRow(key: ValueKey(p.id), poll: p),
            if (closed.isNotEmpty) SectionHeader('Closed (${closed.length})'),
            for (final p in closed) PollRow(key: ValueKey(p.id), poll: p),
          ],
        );
      },
    ),
  );
}
