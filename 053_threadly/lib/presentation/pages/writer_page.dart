import 'package:threadly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/timeline.dart';
import '../../domain/writer.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_menu.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_view.dart';
import '../widgets/profile_top.dart';

/// Profile of somebody else.
class WriterPage extends StatefulWidget {
  const WriterPage({super.key, required this.id});

  final String id;

  @override
  State<WriterPage> createState() => _WriterPageState();
}

class _WriterPageState extends State<WriterPage> {
  bool _showsReplies = false;

  Future<void> _pickCircles(Writer writer) =>
      context.sheet<void>((_) => _CirclePicker(writer));

  Future<void> _menu(Writer writer) async {
    final safety = context.read<SafetyCubit>();
    final muted = safety.isMuted(writer.id);
    final run = await context.sheet<VoidCallback>(
      (sheet) => Column(
        children: [
          for (final (icon, label, action)
              in <(IconData, String, VoidCallback)>[
                (
                  Icons.volume_off_outlined,
                  muted ? 'Unmute' : 'Mute',
                  () => muted
                      ? safety.unmute(writer.id)
                      : showMuteSheet(context, writer.id, writer.name),
                ),
                (
                  Icons.flag_outlined,
                  'Report',
                  () => context.push<void>(
                    ReportPage(
                      targetId: writer.id,
                      targetName: writer.name,
                      blockId: writer.id,
                      blockName: writer.name,
                    ),
                  ),
                ),
                (
                  Icons.block_rounded,
                  'Block',
                  () => blockWriter(context, writer.id),
                ),
              ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(label),
              onTap: () => sheet.pop(action),
            ),
        ],
      ),
    );
    if (mounted) run?.call();
  }

  @override
  Widget build(BuildContext context) {
    final writer = context.select((WritersCubit c) => c.byId(widget.id));
    final safety = context.watch<SafetyCubit>();
    if (writer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This account is no longer available',
        ),
      );
    }
    final blocked = safety.isBlocked(writer.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Account options',
            onPressed: () => _menu(writer),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: NotesView(
        builder: (context, all) {
          final notes =
              all
                  .where(
                    (n) =>
                        n.authorId == writer.id &&
                        (n.parentId != null) == _showsReplies,
                  )
                  .toList()
                ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
          final counts = replyCounts(all);
          return ListView(
            children: [
              ProfileTop(
                writer: writer,
                name: writer.name,
                stats: [
                  ('${Fmt.compact(writer.followerCount)} followers', null),
                  if (writer.followsMeSince != null) ('Follows you', null),
                  if (writer.joinedAt case final at?)
                    ('Here since ${Fmt.pattern('MMM y', at)}', null),
                ],
                actions: blocked
                    ? [
                        OutlinedButton(
                          onPressed: () => safety.unblock(writer.id),
                          child: const Text('Unblock'),
                        ),
                      ]
                    : [
                        writer.isFollowed
                            ? OutlinedButton(
                                onPressed: () => context
                                    .read<WritersCubit>()
                                    .update(writer.toggleFollow()),
                                child: const Text('Following'),
                              )
                            : FilledButton(
                                onPressed: () => context
                                    .read<WritersCubit>()
                                    .update(writer.toggleFollow()),
                                child: Text(
                                  writer.followsMeSince == null
                                      ? 'Follow'
                                      : 'Follow back',
                                ),
                              ),
                        OutlinedButton(
                          onPressed: () => _pickCircles(writer),
                          child: const Text('Add to circle'),
                        ),
                      ],
              ),
              if (blocked)
                const EmptyState(
                  icon: Icons.block_rounded,
                  title: 'You blocked this account',
                )
              else ...[
                ChoiceChips<bool>(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  values: const [false, true],
                  selected: _showsReplies,
                  labelOf: (replies) => replies ? 'Replies' : 'Notes',
                  onSelected: (v) => setState(() => _showsReplies = v),
                ),
                const Divider(),
                if (notes.isEmpty)
                  EmptyState(
                    icon: Icons.notes_rounded,
                    title: _showsReplies ? 'No replies yet' : 'No notes yet',
                  ),
                for (final note in notes)
                  NoteTile(note: note, replyCount: counts[note.id] ?? 0),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CirclePicker extends StatelessWidget {
  const _CirclePicker(this.writer);

  final Writer writer;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Circle>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Circles', style: context.text.titleLarge),
        Text(
          '${writer.name} is not told.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (cubit.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Create a circle from the home screen first.'),
          ),
        for (final circle in cubit.items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(circle.name),
            value: circle.memberIds.contains(writer.id),
            onChanged: (_) => cubit.update(circle.toggleMember(writer.id)),
          ),
      ],
    );
  }
}
