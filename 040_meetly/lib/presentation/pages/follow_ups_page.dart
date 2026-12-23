import 'package:meetly/core/core.dart';

import '../../domain/follow_ups.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';

class FollowUpsPage extends StatefulWidget {
  const FollowUpsPage({super.key});

  @override
  State<FollowUpsPage> createState() => _FollowUpsPageState();
}

class _FollowUpsPageState extends State<FollowUpsPage> {
  /// Null shows everyone.
  String? _ownerId = myId;
  bool _showDone = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Follow-ups'),
      actions: [
        IconButton(
          tooltip: _showDone ? 'Hide done' : 'Show done',
          onPressed: () => setState(() => _showDone = !_showDone),
          icon: Icon(
            _showDone
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
          ),
        ),
      ],
    ),
    body: CollectionView<Meeting>(
      builder: (context, meetings) {
        final all = followUps(meetings);
        final owners = {myId, for (final f in all) f.action.ownerId}.toList();
        final mine = all
            .where((f) => _ownerId == null || f.action.ownerId == _ownerId)
            .toList();
        final groups = groupFollowUps(mine, DateTime.now());
        final shown = [
          for (final g in FollowUpGroup.values)
            if (groups[g]!.isNotEmpty && (_showDone || g != FollowUpGroup.done))
              g,
        ];
        final rate = punctuality(mine);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceChips<String?>(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              values: [myId, null, ...owners.skip(1)],
              selected: _ownerId,
              labelOf: (id) => switch (id) {
                null => 'Everyone',
                myId => 'Mine',
                _ => context.shortName(id),
              },
              onSelected: (id) => setState(() => _ownerId = id),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  _Progress(
                    open: mine.where((f) => !f.action.done).length,
                    done: groups[FollowUpGroup.done]!.length,
                    punctuality: rate,
                  ),
                  if (shown.isEmpty)
                    const EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'Nothing left to follow up',
                      message: 'Actions from your meetings appear here.',
                    ),
                  for (final group in shown) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 10),
                      child: Text(
                        '${group.label}  ${groups[group]!.length}',
                        style: context.text.titleMedium?.copyWith(
                          color: group == FollowUpGroup.overdue
                              ? context.colors.error
                              : null,
                        ),
                      ),
                    ),
                    ListCard(
                      children: [
                        for (final f in groups[group]!)
                          ActionTile(
                            meeting: f.meeting,
                            action: f.action,
                            showMeeting: true,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.open,
    required this.done,
    required this.punctuality,
  });

  final int open;
  final int done;
  final double? punctuality;

  @override
  Widget build(BuildContext context) {
    final total = open + done;
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: total == 0 ? 0 : done / total,
            size: 62,
            thickness: 7,
            child: Text('$done/$total', style: context.text.labelLarge),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${countLabel(open, 'action')} open',
                  style: context.text.titleMedium,
                ),
                Text(
                  punctuality == null
                      ? 'None finished yet'
                      : '${Fmt.percent(punctuality!)} finished on time',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
