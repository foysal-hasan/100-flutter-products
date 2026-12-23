import 'package:chatterbox/core/core.dart';

import '../../domain/safety.dart';
import 'safety_actions.dart';
import 'safety_cubit.dart';
import 'undo_toast.dart';

/// Everyone blocked or muted, and every report sent.
class SafetyPage extends StatefulWidget {
  const SafetyPage({super.key});

  @override
  State<SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<SafetyPage> {
  var _kind = SafetyKind.block;

  Future<void> _remove(SafetyRecord record) async {
    final cubit = context.read<SafetyCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await cubit.remove(record.id);
    showUndo(messenger, switch (record.kind) {
      SafetyKind.block => '${record.targetName} unblocked',
      SafetyKind.mute => '${record.targetName} unmuted',
      SafetyKind.report => 'Report withdrawn',
    }, () => cubit.add(record));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final records = context
        .watch<SafetyCubit>()
        .items
        .where((r) => r.kind == _kind && r.isActive(now))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Safety')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SegmentedButton<SafetyKind>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: SafetyKind.block, label: Text('Blocked')),
              ButtonSegment(value: SafetyKind.mute, label: Text('Muted')),
              ButtonSegment(value: SafetyKind.report, label: Text('Reports')),
            ],
            selected: {_kind},
            onSelectionChanged: (kinds) => setState(() => _kind = kinds.first),
          ),
          const SizedBox(height: 16),
          Text(
            switch (_kind) {
              SafetyKind.block => blockConsequences,
              SafetyKind.mute =>
                'Muted people and places stay visible to you, without alerts '
                    'or badges.',
              SafetyKind.report =>
                'Reports you sent. Withdraw one if it was a mistake.',
            },
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            EmptyState(
              icon: Icons.shield_outlined,
              title: switch (_kind) {
                SafetyKind.block => 'Nobody is blocked',
                SafetyKind.mute => 'Nothing is muted',
                SafetyKind.report => 'No reports sent',
              },
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, record) in records.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    _RecordTile(
                      record: record,
                      onRemove: () => _remove(record),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record, required this.onRemove});

  final SafetyRecord record;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: record.kind == SafetyKind.report
        ? CircleAvatar(
            backgroundColor: context.colors.primary.withValues(alpha: 0.12),
            child: Icon(Icons.flag_outlined, color: context.colors.primary),
          )
        : Avatar(record.targetName, size: 40),
    title: Text(
      record.targetName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: Text(switch (record.kind) {
      SafetyKind.block => 'Blocked ${Fmt.date(record.createdAt)}',
      SafetyKind.mute =>
        record.until == null
            ? 'Until you unmute'
            : 'Until ${Fmt.pattern('EEE d MMM, HH:mm', record.until!)}',
      SafetyKind.report => '${record.reason!.label}\n${record.reference}',
    }),
    isThreeLine: record.kind == SafetyKind.report,
    trailing: TextButton(
      onPressed: onRemove,
      child: Text(switch (record.kind) {
        SafetyKind.block => 'Unblock',
        SafetyKind.mute => 'Unmute',
        SafetyKind.report => 'Withdraw',
      }),
    ),
  );
}
